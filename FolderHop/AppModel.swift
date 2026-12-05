import AppKit
import Carbon.HIToolbox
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

    @ObservationIgnored private let detector = DialogDetector()
    @ObservationIgnored private var hotKey: HotKey?
    @ObservationIgnored private let overlays = OverlayController()
    @ObservationIgnored private var lastFinderFolders: Set<String> = []

    init() {
        history.purgeMissing()
        hotKey = HotKey(keyCode: kVK_ANSI_G, modifiers: controlKey) { [weak self] in self?.hop() }
        detector.onChange = { [weak self] dialog in self?.dialogChanged(dialog) }
        overlays.onPick = { [weak self] folder in self?.jump(to: folder) }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil,
                                               queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.history.flush()
                self?.favorites.flush()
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
        accessibilityGranted = PermissionsManager.isAccessibilityTrusted
        if accessibilityGranted { detector.start() }
    }

    /// F5 source: folders open in the Finder (only newly seen ones count as a visit).
    private func sampleFinderFolders() {
        guard PermissionsManager.finderAutomation == .granted else { return }
        let folders = FinderBridge.visibleWindows().map(\.folder)
        let paths = Set(folders.map(HistoryStore.normalized))
        for folder in folders where !lastFinderFolders.contains(HistoryStore.normalized(folder)) {
            history.record(folder, fromFinder: true)
        }
        lastFinderFolders = paths
    }

    private func dialogChanged(_ dialog: DialogDetector.Dialog?) {
        // Ctrl+G is only taken while a dialog is shown, so other apps keep it otherwise.
        if let dialog {
            dialogDescription = "\(dialog.kind.rawValue) in \(dialog.bundleID ?? "?")"
            hotKey?.register()
            sampleFinderFolders()
            overlays.show()
        } else {
            dialogDescription = "none"
            hotKey?.unregister()
            overlays.hide()
        }
    }

    /// F3: Ctrl+G jumps to the front Finder window, else to the last folder seen in the Finder.
    private func hop() {
        guard detector.current != nil else { return }
        guard let folder = FinderBridge.frontWindowFolder() ?? history.lastFinderFolder else {
            lastResult = "No Finder window"
            NSSound.beep()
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
                lastResult = "Failed: \(error)"
                NSSound.beep()
            }
        }
    }

    func pinFrontFinderFolder() {
        guard let folder = FinderBridge.frontWindowFolder() else { NSSound.beep(); return }
        favorites.add(folder)
    }
}
