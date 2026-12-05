import AppKit
import KeyboardShortcuts
import Observation
import ServiceManagement

extension KeyboardShortcuts.Name {
    /// F3: only active while a Save / Open dialog is shown (or in fallback apps).
    static let jumpToFinder = Self("jumpToFinder", initial: .init(.g, modifiers: [.control]))
    /// F4 "on shortcut only" mode: shows the side panel.
    static let showPanel = Self("showPanel", initial: .init(.g, modifiers: [.control, .shift]))

    static func favorite(_ id: UUID) -> Self { Self("favorite-\(id.uuidString)") }
}

/// User preferences (UserDefaults). Lists (favorites, rules…) live in their own stores.
@MainActor
@Observable
final class Settings {
    enum PanelMode: String, CaseIterable, Identifiable {
        case automatic, shortcutOnly, never
        var id: String { rawValue }
    }

    enum MenuBarIcon: String, CaseIterable, Identifiable {
        case folder = "folder", arrow = "arrow.turn.right.up", hare = "hare"
        var id: String { rawValue }
    }

    enum Language: String, CaseIterable, Identifiable {
        case automatic, en, fr
        var id: String { rawValue }
    }

    @ObservationIgnored private let defaults: UserDefaults

    var paused: Bool { didSet { defaults.set(paused, forKey: "paused") } }
    var overlaysEnabled: Bool { didSet { defaults.set(overlaysEnabled, forKey: "overlaysEnabled") } }
    var overlayColorHex: String { didSet { defaults.set(overlayColorHex, forKey: "overlayColor") } }
    var panelMode: PanelMode { didSet { defaults.set(panelMode.rawValue, forKey: "panelMode") } }
    var recentsCount: Int { didSet { defaults.set(recentsCount, forKey: "recentsCount") } }
    var autoJump: Bool { didSet { defaults.set(autoJump, forKey: "autoJump") } }
    var menuBarIcon: MenuBarIcon { didSet { defaults.set(menuBarIcon.rawValue, forKey: "menuBarIcon") } }
    var checkForUpdates: Bool { didSet { defaults.set(checkForUpdates, forKey: "checkForUpdates") } }
    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: "onboardingDone") } }

    /// Applies at next launch (AppleLanguages override for FolderHop only).
    var language: Language {
        didSet {
            if language == .automatic { defaults.removeObject(forKey: "AppleLanguages") }
            else { defaults.set([language.rawValue], forKey: "AppleLanguages") }
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            "overlaysEnabled": true, "overlayColor": "", "panelMode": PanelMode.automatic.rawValue,
            "recentsCount": 5, "autoJump": true, "menuBarIcon": MenuBarIcon.folder.rawValue,
            "checkForUpdates": true,
        ])
        paused = defaults.bool(forKey: "paused")
        overlaysEnabled = defaults.bool(forKey: "overlaysEnabled")
        overlayColorHex = defaults.string(forKey: "overlayColor") ?? ""
        panelMode = PanelMode(rawValue: defaults.string(forKey: "panelMode") ?? "") ?? .automatic
        recentsCount = defaults.integer(forKey: "recentsCount")
        autoJump = defaults.bool(forKey: "autoJump")
        menuBarIcon = MenuBarIcon(rawValue: defaults.string(forKey: "menuBarIcon") ?? "") ?? .folder
        checkForUpdates = defaults.bool(forKey: "checkForUpdates")
        onboardingDone = defaults.bool(forKey: "onboardingDone")
        language = (defaults.array(forKey: "AppleLanguages") as? [String])?.first
            .flatMap { Language(rawValue: String($0.prefix(2))) } ?? .automatic
    }

    /// Empty = system accent color.
    var overlayColor: NSColor {
        get { NSColor(hex: overlayColorHex) ?? .controlAccentColor }
        set { overlayColorHex = newValue.hex }
    }

    // MARK: - Launch at login (SMAppService, nothing stored by us)

    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("FolderHop: launch at login: \(error)")
            }
        }
    }
}

extension NSColor {
    convenience init?(hex: String) {
        guard hex.count == 6, let value = Int(hex, radix: 16) else { return nil }
        self.init(srgbRed: CGFloat((value >> 16) & 0xFF) / 255, green: CGFloat((value >> 8) & 0xFF) / 255,
                  blue: CGFloat(value & 0xFF) / 255, alpha: 1)
    }

    var hex: String {
        guard let c = usingColorSpace(.sRGB) else { return "" }
        return String(format: "%02X%02X%02X", Int(c.redComponent * 255), Int(c.greenComponent * 255),
                      Int(c.blueComponent * 255))
    }
}
