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
            if let app = model.frontApp, let id = app.bundleIdentifier {
                let name = app.localizedName ?? id
                Toggle("Disable in \(name)", isOn: Binding(get: { model.rules.isExcluded(id) },
                                                          set: { model.setExcluded($0) }))
                Toggle("Use Fallback in \(name)", isOn: Binding(get: { model.rules.usesFallback(id) },
                                                               set: { model.setFallback($0) }))
                if model.rules.usesFallback(id) {
                    Toggle("Type the Path in \(name)", isOn: Binding(get: { model.rules.typesPath(id) },
                                                                    set: { model.rules.setTypePath(id, $0) }))
                }
            }
            Button("Report an Unsupported App…") {
                if let url = FallbackService.reportURL(for: model.frontApp) { NSWorkspace.shared.open(url) }
            }
            Divider()
            Button("Quit FolderHop") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}
