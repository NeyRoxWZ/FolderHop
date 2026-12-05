import KeyboardShortcuts
import SwiftUI
import UniformTypeIdentifiers

/// Settings window: General, Jump, Favorites, Apps, Privacy.
struct SettingsView: View {
    @Bindable var model: AppModel

    var body: some View {
        TabView {
            GeneralTab(settings: model.settings, updater: model.updater)
                .tabItem { Label("General", systemImage: "gearshape") }
            JumpTab(settings: model.settings)
                .tabItem { Label("Jump", systemImage: "arrow.turn.right.up") }
            FavoritesTab(model: model)
                .tabItem { Label("Favorites", systemImage: "star") }
            AppsTab(rules: model.rules)
                .tabItem { Label("Apps", systemImage: "square.grid.2x2") }
            PrivacyTab(model: model)
                .tabItem { Label("Privacy", systemImage: "hand.raised") }
        }
        .frame(width: 520, height: 420)
    }
}

private struct GeneralTab: View {
    @Bindable var settings: Settings
    let updater: Updater
    @State private var launchAtLogin = false
    @State private var checkUpdates = true

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: $launchAtLogin)
                .onAppear { launchAtLogin = settings.launchAtLogin }
                .onChange(of: launchAtLogin) { _, on in settings.launchAtLogin = on }
            Picker("Language", selection: $settings.language) {
                Text("Automatic").tag(Settings.Language.automatic)
                Text(verbatim: "English").tag(Settings.Language.en)
                Text(verbatim: "Français").tag(Settings.Language.fr)
            }
            Text("The language changes the next time FolderHop starts.")
                .font(.caption).foregroundStyle(.secondary)
            Picker("Menu bar icon", selection: $settings.menuBarIcon) {
                ForEach(Settings.MenuBarIcon.allCases) { icon in
                    Image(nsImage: menuBarImage(icon)).tag(icon)
                }
            }
            .pickerStyle(.segmented)
            Toggle("Check for updates automatically", isOn: $checkUpdates)
                .onAppear { checkUpdates = updater.automaticallyChecks }
                .onChange(of: checkUpdates) { _, on in updater.automaticallyChecks = on }
        }
        .formStyle(.grouped)
    }
}

private struct JumpTab: View {
    @Bindable var settings: Settings

    var body: some View {
        Form {
            Section("Finder windows") {
                Toggle("Show clickable layers on Finder windows", isOn: $settings.overlaysEnabled)
                ColorPicker("Layer color", selection: Binding(
                    get: { Color(nsColor: settings.overlayColor) },
                    set: { settings.overlayColor = NSColor($0) }
                ), supportsOpacity: false)
                KeyboardShortcuts.Recorder("Jump to the front Finder window:", name: .jumpToFinder)
            }
            Section("Side panel") {
                Picker("Show the panel", selection: $settings.panelMode) {
                    Text("Automatically").tag(Settings.PanelMode.automatic)
                    Text("On shortcut only").tag(Settings.PanelMode.shortcutOnly)
                    Text("Never").tag(Settings.PanelMode.never)
                }
                KeyboardShortcuts.Recorder("Panel shortcut:", name: .showPanel)
                Stepper("Recent folders shown: \(settings.recentsCount)", value: $settings.recentsCount, in: 1...10)
            }
            Section("Memory") {
                Toggle("Go straight to the usual folder", isOn: $settings.autoJump)
                Text("Save dialogs only, and only when the app opens them in Documents, Desktop, Downloads or your home folder.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

private struct FavoritesTab: View {
    @Bindable var model: AppModel
    @State private var selection: FavoritesStore.Favorite.ID?

    var body: some View {
        VStack(alignment: .leading) {
            List(selection: $selection) {
                ForEach(model.favorites.favorites) { favorite in
                    HStack {
                        Image(nsImage: NSWorkspace.shared.icon(forFile: favorite.lastKnownPath))
                            .resizable().frame(width: 18, height: 18)
                        VStack(alignment: .leading) {
                            Text(favorite.name)
                            Text(PathFormatter.abbreviated(URL(fileURLWithPath: favorite.lastKnownPath)))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        KeyboardShortcuts.Recorder(for: .favorite(favorite.id))
                    }
                    .tag(favorite.id)
                }
                .onMove { model.favorites.move(fromOffsets: $0, toOffset: $1) }
            }
            .dropDestination(for: URL.self) { urls, _ in
                for url in urls where url.hasDirectoryPath { model.favorites.add(url) }
                model.registerFavoriteShortcuts()
                return true
            }
            HStack {
                Button { addFolder() } label: { Image(systemName: "plus") }
                Button {
                    if let selection { model.favorites.remove(id: selection) }
                } label: { Image(systemName: "minus") }
                .disabled(selection == nil)
                Spacer()
                Button("Import Finder Sidebar") { importSidebar() }
            }
            Text("Drag folders here. Importing the Finder sidebar needs Full Disk Access.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding()
    }

    private func addFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        panel.urls.forEach { model.favorites.add($0) }
        model.registerFavoriteShortcuts()
    }

    private func importSidebar() {
        let folders = FavoritesStore.finderSidebarFolders()
        if folders.isEmpty {
            PermissionsManager.openSettings("Privacy_AllFiles")
            return
        }
        folders.forEach { model.favorites.add($0) }
        model.registerFavoriteShortcuts()
    }
}

private struct AppsTab: View {
    @Bindable var rules: AppRules

    var body: some View {
        Form {
            AppListSection(title: "FolderHop is disabled in", ids: rules.rules.excluded) { id, on in
                rules.setExcluded(id, on)
            }
            AppListSection(title: "Apps with their own dialogs (Ctrl+G copies the path)", ids: rules.rules.fallback) { id, on in
                rules.setFallback(id, on)
            }
            AppListSection(title: "Type the path instead of copying it", ids: rules.rules.typePath) { id, on in
                rules.setTypePath(id, on)
            }
        }
        .formStyle(.grouped)
    }
}

private struct AppListSection: View {
    let title: LocalizedStringKey
    let ids: Set<String>
    let set: (String, Bool) -> Void

    var body: some View {
        Section(title) {
            ForEach(ids.sorted(), id: \.self) { id in
                HStack {
                    Text(Self.name(of: id))
                    Spacer()
                    Button { set(id, false) } label: { Image(systemName: "minus.circle") }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(Text("Remove"))
                }
            }
            Button("Add an App…") {
                let panel = NSOpenPanel()
                panel.allowedContentTypes = [.application]
                panel.directoryURL = URL(fileURLWithPath: "/Applications")
                guard panel.runModal() == .OK, let url = panel.url,
                      let id = Bundle(url: url)?.bundleIdentifier else { return }
                set(id, true)
            }
        }
    }

    static func name(of bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path)
    }
}

private struct PrivacyTab: View {
    @Bindable var model: AppModel
    @State private var confirmClear = false

    var body: some View {
        Form {
            Section("Permissions") {
                PermissionRow(title: "Accessibility", granted: model.accessibilityGranted) {
                    PermissionsManager.requestAccessibility()
                }
                PermissionRow(title: "Finder automation", granted: model.finderAutomationGranted) {
                    _ = FinderBridge.frontWindowFolder()
                    if PermissionsManager.finderAutomation == .denied { PermissionsManager.openSettings("Privacy_Automation") }
                }
            }
            Section {
                Button("Clear History and Memory…", role: .destructive) { confirmClear = true }
                Text("No data ever leaves your Mac. FolderHop only stores folder paths, app identifiers, file extensions and dates, never file contents or keystrokes.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Clear the recent folders and the learned habits?", isPresented: $confirmClear) {
            Button("Clear", role: .destructive) { model.clearHistoryAndMemory() }
        }
    }
}

private struct PermissionRow: View {
    let title: LocalizedStringKey
    let granted: Bool
    let fix: () -> Void

    var body: some View {
        HStack {
            Image(systemName: granted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(granted ? .green : .orange)
            Text(title)
            Spacer()
            if !granted { Button("Allow…", action: fix) }
        }
    }
}

/// Same images as the menu bar (logo asset or SF Symbol).
@MainActor
private func menuBarImage(_ icon: Settings.MenuBarIcon) -> NSImage {
    let image = icon == .logo ? NSImage(named: "MenuBarIcon") : NSImage(systemSymbolName: icon.rawValue, accessibilityDescription: nil)
    image?.isTemplate = true
    return image ?? NSImage()
}
