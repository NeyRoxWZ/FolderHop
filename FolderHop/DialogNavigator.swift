import AppKit
import ApplicationServices

/// Makes a Save / Open dialog jump to a folder through its "Go to Folder" sheet (Cmd+Shift+G).
@MainActor
enum DialogNavigator {
    enum Failure: Error, CustomStringConvertible {
        case folderNotFound, goToSheetMissing, couldNotFill

        var description: String {
            switch self {
            case .folderNotFound: "Folder not found"
            case .goToSheetMissing: "Go to Folder sheet did not appear"
            case .couldNotFill: "Could not fill the Go to Folder field"
            }
        }
    }

    static func jump(to folder: URL, in dialog: DialogDetector.Dialog) async throws {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDir), isDir.boolValue else {
            throw Failure.folderNotFound
        }
        let panel = dialog.element

        // 1) Bring the dialog forward.
        NSRunningApplication(processIdentifier: dialog.pid)?.activate()
        panel.perform(kAXRaiseAction)

        // Remember every text field (incl. the Save name) to spot the new one and restore the others.
        let before = panel.all(maxDepth: 15) { $0.isTextField }
        let savedValues = before.map { $0.stringValue }

        // 2) Cmd+Shift+G, once the user has released the Ctrl+G modifiers.
        await waitForModifiersReleased()
        postKey(CGKeyCode(5) /* kVK_ANSI_G, same key on AZERTY */, flags: [.maskCommand, .maskShift])

        // 3) Wait (≤ 1 s) for the Go to Folder field: a text field that was not there before.
        var field: AXUIElement?
        for _ in 0..<20 {
            try? await Task.sleep(for: .milliseconds(50))
            field = panel.first(maxDepth: 15) { el in
                el.isTextField && !before.contains { CFEqual($0, el) }
            }
            if field != nil { break }
        }
        guard let field else { throw Failure.goToSheetMissing }

        // 4) Fill it with the AX value (no per-key typing: layout and emoji safe).
        guard field.set(kAXValueAttribute, folder.path as CFString) else { throw Failure.couldNotFill }
        try? await Task.sleep(for: .milliseconds(50))

        // 5) Validate. Return must reach the Go to field, never the dialog's Save button.
        field.set(kAXFocusedAttribute, kCFBooleanTrue)
        guard (field.attribute(kAXFocusedAttribute) as Bool?) == true else { throw Failure.couldNotFill }
        postKey(CGKeyCode(36) /* Return */, flags: [])

        // Restore the file name if the jump changed it.
        try? await Task.sleep(for: .milliseconds(300))
        for (el, old) in zip(before, savedValues) {
            if let old, el.stringValue != old { el.set(kAXValueAttribute, old as CFString) }
        }
    }

    private static func waitForModifiersReleased() async {
        let held: CGEventFlags = [.maskControl, .maskCommand, .maskAlternate, .maskShift]
        for _ in 0..<25 {
            if CGEventSource.flagsState(.combinedSessionState).intersection(held).isEmpty { return }
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    private static func postKey(_ code: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: down)
            event?.flags = flags
            event?.post(tap: .cghidEventTap)
        }
    }
}
