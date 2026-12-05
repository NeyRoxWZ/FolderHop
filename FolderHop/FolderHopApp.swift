import SwiftUI

@main
struct FolderHopApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        MenuBarExtra {
            MenuContent(model: model)
        } label: {
            MenuBarIcon(symbol: model.settings.menuBarIcon.rawValue, warning: model.permissionMissing,
                        paused: model.settings.paused)
        }

        SwiftUI.Settings {
            SettingsView(model: model)
        }
    }
}

/// FolderHop's logo (or a symbol chosen in Settings) as a template image: it follows light/dark menu bars.
/// Orange when a permission is missing, dimmed while paused.
private struct MenuBarIcon: View {
    let symbol: String
    let warning: Bool
    let paused: Bool

    var body: some View {
        Image(nsImage: image)
            .opacity(paused ? 0.45 : 1)
            .accessibilityLabel("FolderHop")
    }

    private var image: NSImage {
        let base = Self.image(for: symbol)
        guard warning else { return base }
        // Template images cannot be colored: draw an orange, non-template copy.
        let tinted = NSImage(size: base.size, flipped: false) { rect in
            base.draw(in: rect)
            NSColor.systemOrange.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        tinted.isTemplate = false
        return tinted
    }

    static func image(for symbol: String) -> NSImage {
        let image = symbol == Settings.MenuBarIcon.logo.rawValue
            ? NSImage(named: "MenuBarIcon")
            : NSImage(systemSymbolName: symbol, accessibilityDescription: "FolderHop")
        let result = image ?? NSImage()
        result.isTemplate = true
        return result
    }
}

private struct MenuContent: View {
    @Bindable var model: AppModel
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        if model.permissionMissing {
            Button("Permission Missing — Fix…") {
                if !model.accessibilityGranted { PermissionsManager.requestAccessibility() }
                else { PermissionsManager.openSettings("Privacy_Automation") }
            }
            Divider()
        }
        Toggle("Pause FolderHop", isOn: Binding(get: { model.settings.paused }, set: { model.setPaused($0) }))
        #if DEBUG
        Text(verbatim: "Dialog: \(model.dialogDescription)")
        if !model.lastResult.isEmpty { Text(verbatim: model.lastResult) }
        #endif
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
            Divider()
        }
        Button("Settings…") {
            // A menu bar app is never in front: open the window, then bring it (and the app) forward.
            openSettings()
            NSApp.activate(ignoringOtherApps: true)
            DispatchQueue.main.async {
                NSApp.windows.first { $0.identifier?.rawValue.contains("Settings") == true }?.makeKeyAndOrderFront(nil)
            }
        }
        .keyboardShortcut(",")
        Button("Check for Updates…") { model.updater.checkForUpdates() }
        Button("Report a Problem…") {
            NSWorkspace.shared.open(URL(string: "https://github.com/NeyRoxWZ/FolderHop/issues/new")!)
        }
        Button("Report an Unsupported App…") {
            if let url = FallbackService.reportURL(for: model.frontApp) { NSWorkspace.shared.open(url) }
        }
        Button("About FolderHop") {
            NSApp.activate()
            NSApp.orderFrontStandardAboutPanel(options: [
                .credits: NSAttributedString(string: String(localized: "Free and open source (MIT).\ngithub.com/NeyRoxWZ/FolderHop — Support the project with a star or a donation.")),
            ])
        }
        Divider()
        Button("Quit FolderHop") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
