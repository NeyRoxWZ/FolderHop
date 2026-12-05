import AppKit
import Carbon.HIToolbox
import CoreServices
import Observation

/// Wires the modules together: detection -> overlays / hotkey / panel -> jump -> history.
@MainActor
@Observable
final class AppModel {
    var accessibilityGranted = PermissionsManager.isAccessibilityTrusted
    var dialogDescription = "none"
    var lastResult = ""

    let history = HistoryStore()
    let favorites = FavoritesStore()
    let habits = HabitEngine()
    let rules = AppRules()
    /// Last app in front other than FolderHop (target of the per-app menu items).
    var frontApp: NSRunningApplication?
    /// F7 setting (on by default): jump straight to the usual folder when a Save dialog opens.
    @ObservationIgnored var autoJumpEnabled = true

    @ObservationIgnored private let detector = DialogDetector()
    @ObservationIgnored private var hotKey: HotKey?
    @ObservationIgnored private let overlays = OverlayController()
    @ObservationIgnored private let sidePanel = SidePanelController()
    @ObservationIgnored private var numberKeys: [HotKey] = []
    /// F4 setting (step 8 makes it configurable): number of recents in the panel.
    @ObservationIgnored var panelRecentsCount = 5

    /// What we know about the dialog on screen, to learn from it once it closes (F7).
    private struct Tracked {
        let dialog: DialogDetector.Dialog
        let documentsBefore: Set<String>
        let eventID: FSEventStreamEventId
        var lastName: String?
    }
    @ObservationIgnored private var tracked: Tracked?
    @ObservationIgnored private var debugLogged = false
    @ObservationIgnored private var trackTimer: Timer?
    @ObservationIgnored private var lastFinderFolders: Set<String> = []

    init() {
        history.purgeMissing()
        // Asks at launch (spec §5); step 8's first-run assistant will explain it first.
        if !accessibilityGranted { PermissionsManager.requestAccessibility() }
        hotKey = HotKey(keyCode: kVK_ANSI_G, modifiers: controlKey) { [weak self] in self?.hop() }
        detector.onChange = { [weak self] dialog in self?.dialogChanged(dialog) }
        overlays.onPick = { [weak self] folder in self?.jump(to: folder) }
        sidePanel.onPick = { [weak self] folder in self?.jump(to: folder) }
        sidePanel.onPin = { [weak self] folder in self?.favorites.add(folder) }
        detector.onMove = { [weak self] frame in self?.sidePanel.follow(frame) }
        detector.isExcluded = { [weak self] bundleID in self?.rules.isExcluded(bundleID) ?? false }
        frontApp = NSWorkspace.shared.frontmostApplication
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let pid = (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.processIdentifier
            MainActor.assumeIsolated {
                guard let pid, pid != ProcessInfo.processInfo.processIdentifier else { return }
                self?.frontApp = NSRunningApplication(processIdentifier: pid)
                self?.updateHotKey()
            }
        }
        let digitKeys = [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
                         kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9]
        numberKeys = digitKeys.enumerated().map { i, key in
            HotKey(keyCode: key, modifiers: controlKey) { [weak self] in self?.sidePanel.pick(number: i + 1) }
        }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil,
                                               queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.history.flush()
                self?.favorites.flush()
                self?.habits.flush()
                self?.rules.flush()
            }
        }
        // Permission can be granted or removed while we run: check every 2 s, no relaunch needed.
        Task { [weak self] in
            var tick = 0
            while let self {
                self.refreshPermissions()
                if tick % 15 == 0 { self.sampleFinderFolders() } // every 30 s
                tick += 1
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func refreshPermissions() {
        #if DEBUG
        if accessibilityGranted != PermissionsManager.isAccessibilityTrusted || !debugLogged {
            debugLogged = true
            DebugLog.write("accessibility=\(PermissionsManager.isAccessibilityTrusted)")
        }
        #endif
        accessibilityGranted = PermissionsManager.isAccessibilityTrusted
        if accessibilityGranted { detector.start() }
    }

    /// F5 source: folders open in the Finder (only newly seen ones count as a visit).
    @discardableResult
    private func sampleFinderFolders() -> [URL] {
        guard PermissionsManager.finderAutomation == .granted else { return [] }
        let folders = FinderBridge.visibleWindows().map(\.folder)
        let paths = Set(folders.map(HistoryStore.normalized))
        for folder in folders where !lastFinderFolders.contains(HistoryStore.normalized(folder)) {
            history.record(folder, fromFinder: true)
        }
        lastFinderFolders = paths
        return folders
    }

    private func dialogChanged(_ dialog: DialogDetector.Dialog?) {
        // Ctrl+G is only taken while a dialog is shown, so other apps keep it otherwise.
        #if DEBUG
        DebugLog.write("dialog=\(dialog.map { "\($0.kind) \($0.bundleID ?? "?") frame=\(String(describing: $0.frame))" } ?? "none")")
        #endif
        if let dialog {
            dialogDescription = "\(dialog.kind.rawValue) in \(dialog.bundleID ?? "?")"
            updateHotKey()
            startTracking(dialog)
            let finderFolders = sampleFinderFolders()
            overlays.show()
            let name = dialog.fileName
            let ext = dialog.kind == .save ? HabitEngine.fileExtension(of: name ?? "") : nil
            let bundleID = dialog.bundleID ?? ""
            if let frame = dialog.frame {
                let suggestion = habits.suggestion(bundleID: bundleID, kind: dialog.kind, ext: ext)
                sidePanel.show(rows: panelRows(finderFolders: finderFolders, suggestion: suggestion), beside: frame)
                numberKeys.forEach { $0.register() }
            }
            if autoJumpEnabled, let target = habits.autoJumpTarget(bundleID: bundleID, kind: dialog.kind, ext: ext,
                                                                   startFolderName: dialog.folderName) {
                autoJump(to: target, dialog: dialog, initialName: name)
            }
        } else {
            dialogDescription = "none"
            finishTracking()
            updateHotKey()
            numberKeys.forEach { $0.unregister() }
            overlays.hide()
            sidePanel.hide()
        }
    }

    /// Cancelled if the user starts typing a name in the first 300 ms (the name field changes).
    private func autoJump(to folder: URL, dialog: DialogDetector.Dialog, initialName: String?) {
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            guard dialog.isSame(as: detector.current), dialog.fileName == initialName else { return }
            jump(to: folder)
        }
    }

    // MARK: - F7 learning

    private func startTracking(_ dialog: DialogDetector.Dialog) {
        tracked = Tracked(dialog: dialog, documentsBefore: DialogOutcome.documentPaths(pid: dialog.pid),
                          eventID: FSEventsGetCurrentEventId(), lastName: dialog.fileName)
        trackTimer?.invalidate()
        // The name can be edited until the very end: keep its latest value (read from the dialog, not keystrokes).
        trackTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, let t = self.tracked, let name = t.dialog.fileName else { return }
                self.tracked?.lastName = name
            }
        }
    }

    private func finishTracking() {
        trackTimer?.invalidate()
        trackTimer = nil
        guard let t = tracked, let bundleID = t.dialog.bundleID else { tracked = nil; return }
        tracked = nil
        Task {
            guard let folder = await DialogOutcome.resolve(pid: t.dialog.pid, documentsBefore: t.documentsBefore,
                                                           typedName: t.dialog.kind == .save ? t.lastName : nil,
                                                           since: t.eventID) else { return }
            let ext = t.dialog.kind == .save ? HabitEngine.fileExtension(of: t.lastName ?? "") : nil
            habits.learn(bundleID: bundleID, kind: t.dialog.kind, ext: ext, folder: folder)
            history.record(folder)
        }
    }

    /// Panel content, each folder listed once (first group wins).
    private func panelRows(finderFolders: [URL], suggestion: URL?) -> [SidePanelController.Row] {
        var seen = Set<String>()
        var rows: [SidePanelController.Row] = []
        func add(_ urls: [URL], _ group: SidePanelController.Row.Group) {
            for url in urls where seen.insert(HistoryStore.normalized(url)).inserted {
                rows.append(.init(group: group, url: url))
            }
        }
        add(finderFolders, .finder)
        add(suggestion.map { [$0] } ?? [], .suggested)
        add(Array(history.top().prefix(panelRecentsCount)), .recents)
        add(favorites.urls, .favorites)
        return rows
    }

    /// Ctrl+G is held only while a dialog is shown, or in apps set to use the fallback (F8),
    /// so other apps keep it otherwise.
    func updateHotKey() {
        let bundleID = frontApp?.bundleIdentifier
        if detector.current != nil || (rules.usesFallback(bundleID) && !rules.isExcluded(bundleID)) {
            hotKey?.register()
        } else {
            hotKey?.unregister()
        }
    }

    /// F3: Ctrl+G jumps to the front Finder window, else to the last folder seen in the Finder.
    /// Without a detected dialog: F8 fallback.
    private func hop() {
        guard let folder = FinderBridge.frontWindowFolder() ?? history.lastFinderFolder else {
            lastResult = "No Finder window"
            NSSound.beep()
            return
        }
        guard detector.current != nil else {
            if rules.typesPath(frontApp?.bundleIdentifier) {
                Task { await FallbackService.typePath(folder) }
            } else {
                FallbackService.copyPath(folder)
            }
            history.record(folder)
            return
        }
        jump(to: folder)
    }

    /// Jumps the open dialog to `folder`; without a dialog, shows the folder in the Finder.
    func jump(to folder: URL) {
        guard let dialog = detector.current else {
            NSWorkspace.shared.open(folder)
            return
        }
        let start = ContinuousClock.now
        Task {
            do {
                try await DialogNavigator.jump(to: folder, in: dialog)
                history.record(folder)
                let ms = Int((ContinuousClock.now - start) / .milliseconds(1))
                lastResult = "Jumped to \(folder.lastPathComponent) (\(ms) ms)"
            } catch DialogNavigator.Failure.folderNotFound {
                history.remove(folder)
                lastResult = "Folder not found: \(folder.lastPathComponent)"
                NSSound.beep()
            } catch {
                // The standard jump failed (non-standard dialog?): fall back to copying the path (F8).
                lastResult = "Failed: \(error)"
                FallbackService.copyPath(folder)
            }
        }
    }

    func setExcluded(_ on: Bool) {
        guard let id = frontApp?.bundleIdentifier else { return }
        rules.setExcluded(id, on)
        detector.rescan()
        updateHotKey()
    }

    func setFallback(_ on: Bool) {
        guard let id = frontApp?.bundleIdentifier else { return }
        rules.setFallback(id, on)
        updateHotKey()
    }

    func pinFrontFinderFolder() {
        guard let folder = FinderBridge.frontWindowFolder() else { NSSound.beep(); return }
        favorites.add(folder)
    }
}
