import Foundation
import Observation

/// F9 exclusions, F8 per-app fallback options (and later F11 forced folders), by bundle ID.
@MainActor
@Observable
final class AppRules {
    struct Rules: Codable, Equatable {
        /// FolderHop does nothing in these apps.
        var excluded: Set<String> = []
        /// Apps with their own (non-standard) dialogs: Ctrl+G uses the fallback there.
        var fallback: Set<String> = AppRules.defaultFallbackApps
        /// Fallback "type the path" mode (off by default): paste the path into the field, then Return.
        var typePath: Set<String> = []
    }

    /// Apps known to draw their own Save / Open windows (spec §1).
    nonisolated static let defaultFallbackApps: Set<String> = [
        "org.blenderfoundation.blender", "org.gimp.gimp-2.10", "org.gimp.gimp", "org.libreoffice.script",
    ]

    private(set) var rules: Rules
    @ObservationIgnored private let storage: JSONStorage<Rules>?

    init(storage: JSONStorage<Rules>? = JSONStorage(fileName: "rules.json")) {
        self.storage = storage
        rules = storage?.load() ?? Rules()
    }

    func isExcluded(_ bundleID: String?) -> Bool { bundleID.map(rules.excluded.contains) ?? false }
    func usesFallback(_ bundleID: String?) -> Bool { bundleID.map(rules.fallback.contains) ?? false }
    func typesPath(_ bundleID: String?) -> Bool { bundleID.map(rules.typePath.contains) ?? false }

    func setExcluded(_ bundleID: String, _ on: Bool) { update(\.excluded, bundleID, on) }
    func setFallback(_ bundleID: String, _ on: Bool) { update(\.fallback, bundleID, on) }
    func setTypePath(_ bundleID: String, _ on: Bool) { update(\.typePath, bundleID, on) }

    func flush() { storage?.flush() }

    private func update(_ set: WritableKeyPath<Rules, Set<String>>, _ bundleID: String, _ on: Bool) {
        if on { rules[keyPath: set].insert(bundleID) } else { rules[keyPath: set].remove(bundleID) }
        storage?.save(rules)
    }
}
