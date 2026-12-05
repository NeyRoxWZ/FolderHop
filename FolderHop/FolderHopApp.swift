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

            Menu("Recents") {
                let recents = model.history.top()
                if recents.isEmpty { Text("No recent folders") }
                ForEach(recents, id: \.self) { url in
                    Button(PathFormatter.abbreviated(url)) { model.jump(to: url) }
                }
                Divider()
                Button("Clear History") { model.history.clear() }
            }
            Menu("Favorites") {
                let favorites = model.favorites.urls
                if favorites.isEmpty { Text("No favorites") }
                ForEach(favorites, id: \.self) { url in
                    Button(PathFormatter.abbreviated(url)) { model.jump(to: url) }
                }
            }
            Button("Pin Current Finder Folder") { model.pinFrontFinderFolder() }
            Divider()
            Button("Quit FolderHop") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}
