import AppKit
import ApplicationServices

/// F1: knows whether a standard Save / Open dialog is shown in the frontmost app.
@MainActor
final class DialogDetector {
    enum Kind: String { case open, save }

    struct Dialog {
        let kind: Kind
        let pid: pid_t
        let bundleID: String?
        let element: AXUIElement
        var frame: CGRect?

        func isSame(as other: Dialog?) -> Bool {
            guard let other else { return false }
            return pid == other.pid && kind == other.kind && CFEqual(element, other.element)
        }
    }

    private(set) var current: Dialog?
    var onChange: ((Dialog?) -> Void)?
    var onMove: ((CGRect) -> Void)?
    /// F9: dialogs in excluded apps are ignored (no layer, panel, auto jump or shortcut).
    var isExcluded: (String?) -> Bool = { _ in false }
    /// Onboarding demo: FolderHop's own Save window counts too.
    var allowSelf = false

    private var observer: AXObserver?
    private var observedPID: pid_t = 0
    private var pollTimer: Timer?
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let pid = (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.processIdentifier
            MainActor.assumeIsolated { self?.watch(pid: pid) }
        }
        watch(pid: NSWorkspace.shared.frontmostApplication?.processIdentifier)
        // shortcut: polls every 0.5 s as a safety net for missing AX notifications (known Sequoia bug);
        // spec wants it only when notifications fail — tighten once the matrix tests show how often.
        pollTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.rescan() }
        }
    }

    private func watch(pid: pid_t?) {
        guard let pid, pid != observedPID else { return }
        if pid == ProcessInfo.processInfo.processIdentifier && !allowSelf { return } // our own menu / settings
        stopObserving()
        observedPID = pid

        var obs: AXObserver?
        let callback: AXObserverCallback = { _, _, _, refcon in
            guard let refcon else { return }
            let detector = Unmanaged<DialogDetector>.fromOpaque(refcon).takeUnretainedValue()
            MainActor.assumeIsolated {
                detector.rescanSoon()
            }
        }
        let created = AXObserverCreate(pid, callback, &obs)
        guard created == .success, let obs else { rescan(); return }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        for name in [kAXFocusedWindowChangedNotification, kAXWindowCreatedNotification,
                     kAXSheetCreatedNotification, kAXUIElementDestroyedNotification] {
            AXObserverAddNotification(obs, app, name as CFString, refcon)
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(obs), .defaultMode)
        observer = obs
        rescan()
    }

    private func stopObserving() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        }
        observer = nil
        observedPID = 0
    }

    /// The dialog's AX tree is often filled in just after the notification.
    private func rescanSoon() {
        rescan()
        // Sheets slide in and out for ~0.3 s: look again during the animation instead of waiting for the poll.
        for delay in [0.05, 0.12, 0.2, 0.3, 0.45] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                MainActor.assumeIsolated { self?.rescan() }
            }
        }
    }

    func rescan() {
        let found = findDialog(pid: observedPID)
        if let found, found.isSame(as: current) {
            if let frame = found.frame, frame != current?.frame {
                current?.frame = frame
                onMove?(frame)
            }
            return
        }
        if found == nil && current == nil { return }
        current = found
        // Hear the dialog's own closing, instead of waiting for the next poll.
        if let found, let observer {
            AXObserverAddNotification(observer, found.element, kAXUIElementDestroyedNotification as CFString,
                                      Unmanaged.passUnretained(self).toOpaque())
        }
        #if DEBUG
        if let found { AXDebugDump.write(found.element, name: "ax-dump-\(found.kind.rawValue).txt") }
        #endif
        onChange?(current)
    }

    private func findDialog(pid: pid_t) -> Dialog? {
        guard pid != 0 else { return nil }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        guard let window: AXUIElement = app.attribute(kAXFocusedWindowAttribute) else { return nil }
        // The panel is the window itself, or a sheet / child a few levels down.
        guard let panel = window.first(maxDepth: 3, where: {
            let id = $0.identifier
            return id == "open-panel" || id == "save-panel"
        }), let frame = panel.frame else { return nil } // no frame: a closing panel, not a real dialog
        let bundleID = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier
        guard !isExcluded(bundleID) else { return nil }
        return Dialog(
            kind: panel.identifier == "save-panel" ? .save : .open,
            pid: pid,
            bundleID: bundleID,
            element: panel,
            frame: frame
        )
    }
}

#if DEBUG
/// Debug only: appends a line to ~/Library/Logs/FolderHop/debug.log.
enum DebugLog {
    static func write(_ line: String) {
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/FolderHop")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("debug.log")
        let text = String(format: "%.3f ", Date().timeIntervalSince1970) + line + "\n"
        if let handle = try? FileHandle(forWritingTo: file) {
            handle.seekToEndOfFile()
            handle.write(Data(text.utf8))
            try? handle.close()
        } else {
            try? text.write(to: file, atomically: true, encoding: .utf8)
        }
    }
}

/// Debug only: writes a dialog's AX tree to ~/Library/Logs/FolderHop/ to study it (step 2, check a).
enum AXDebugDump {
    static func write(_ root: AXUIElement, name: String) {
        var lines: [String] = []
        func visit(_ el: AXUIElement, _ depth: Int) {
            guard depth < 14, lines.count < 3000 else { return }
            let parts: [String?] = [
                el.role,
                el.attribute(kAXSubroleAttribute),
                el.identifier.map { "id=\($0)" },
                (el.attribute(kAXTitleAttribute) as String?).map { "title=\($0)" },
                (el.attribute(kAXDescriptionAttribute) as String?).map { "desc=\($0)" },
                el.stringValue.map { "value=\($0.prefix(80))" },
                (el.attribute("AXURL") as URL?).map { "url=\($0.path)" },
                (el.attribute("AXDocument") as String?).map { "doc=\($0)" },
            ]
            lines.append(String(repeating: "  ", count: depth) + parts.compactMap { $0 }.joined(separator: " "))
            for child in el.children { visit(child, depth + 1) }
        }
        visit(root, 0)
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/FolderHop")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? lines.joined(separator: "\n").write(to: dir.appendingPathComponent(name), atomically: true, encoding: .utf8)
    }
}
#endif
