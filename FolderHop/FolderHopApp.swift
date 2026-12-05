import Carbon.HIToolbox
import SwiftUI

@main
struct FolderHopApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        MenuBarExtra("FolderHop", systemImage: model.accessibilityGranted ? "folder" : "folder.badge.questionmark") {
            if model.accessibilityGranted {
                Text("Accessibility: granted")
            } else {
                Button("Grant Accessibility…") { PermissionsManager.requestAccessibility() }
            }
            Text("Dialog: \(model.dialogDescription)")
            if !model.lastResult.isEmpty { Text(model.lastResult) }
            Divider()
            Button("Quit FolderHop") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}

/// Step 2 prototype wiring: detector + Ctrl+G jump to the front Finder window.
@MainActor
@Observable
final class AppModel {
    var accessibilityGranted = PermissionsManager.isAccessibilityTrusted
    var dialogDescription = "none"
    var lastResult = ""

    @ObservationIgnored private let detector = DialogDetector()
    @ObservationIgnored private var hotKey: HotKey?
    @ObservationIgnored private let overlays = OverlayController()

    init() {
        hotKey = HotKey(keyCode: kVK_ANSI_G, modifiers: controlKey) { [weak self] in self?.hop() }
        detector.onChange = { [weak self] dialog in self?.dialogChanged(dialog) }
        overlays.onPick = { [weak self] folder in self?.jump(to: folder) }
        // Permission can be granted or removed while we run: check every 2 s, no relaunch needed.
        Task { [weak self] in
            while let self {
                self.refreshPermissions()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func refreshPermissions() {
        accessibilityGranted = PermissionsManager.isAccessibilityTrusted
        if accessibilityGranted { detector.start() }
    }

    private func dialogChanged(_ dialog: DialogDetector.Dialog?) {
        // Ctrl+G is only taken while a dialog is shown, so other apps keep it otherwise.
        if let dialog {
            dialogDescription = "\(dialog.kind.rawValue) in \(dialog.bundleID ?? "?")"
            hotKey?.register()
            overlays.show()
        } else {
            dialogDescription = "none"
            hotKey?.unregister()
            overlays.hide()
        }
    }

    /// F3: Ctrl+G jumps to the front Finder window.
    private func hop() {
        guard detector.current != nil else { return }
        guard let folder = FinderBridge.frontWindowFolder() else {
            lastResult = "No Finder window"
            NSSound.beep()
            return
        }
        jump(to: folder)
    }

    func jump(to folder: URL) {
        guard let dialog = detector.current else { return }
        let start = ContinuousClock.now
        Task {
            do {
                try await DialogNavigator.jump(to: folder, in: dialog)
                let ms = Int((ContinuousClock.now - start) / .milliseconds(1))
                lastResult = "Jumped to \(folder.lastPathComponent) (\(ms) ms)"
            } catch {
                lastResult = "Failed: \(error)"
                NSSound.beep()
            }
        }
    }
}
