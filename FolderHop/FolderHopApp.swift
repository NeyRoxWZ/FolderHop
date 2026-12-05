import SwiftUI

@main
struct FolderHopApp: App {
    var body: some Scene {
        MenuBarExtra("FolderHop", systemImage: "folder") {
            Button("Quit FolderHop") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
