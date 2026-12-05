import SwiftUI

/// Internal test app: opens standard Save / Open panels, as a window or as a sheet.
@main
struct TestHostApp: App {
    var body: some Scene {
        WindowGroup("FolderHop Test Host") {
            VStack(alignment: .leading, spacing: 12) {
                Button("Save panel (window)") { runSave(asSheet: false) }
                Button("Save panel (sheet)") { runSave(asSheet: true) }
                Button("Open panel (window)") { runOpen(asSheet: false) }
                Button("Open panel (sheet)") { runOpen(asSheet: true) }
            }
            .padding(24)
            .frame(minWidth: 260)
        }
    }

    private func runSave(asSheet: Bool) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Test document.txt"
        show(panel, asSheet: asSheet)
    }

    private func runOpen(asSheet: Bool) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        show(panel, asSheet: asSheet)
    }

    private func show(_ panel: NSSavePanel, asSheet: Bool) {
        // Nothing is written: the panel is only shown, the chosen URL is ignored.
        if asSheet, let window = NSApp.keyWindow {
            panel.beginSheetModal(for: window) { _ in }
        } else {
            panel.runModal()
        }
    }
}
