import Foundation
import Observation

/// F5: recent folders, ranked by "frecency" (recent + frequent).
@MainActor
@Observable
final class HistoryStore {
    struct Entry: Codable, Equatable {
        var path: String
        var count: Int
        var lastUsed: Date
    }

    struct Payload: Codable {
        var entries: [Entry] = []
        var lastFinderFolder: String?
    }

    static let maxKept = 50
    static let maxShown = 10

    private(set) var entries: [Entry] = []
    /// Last folder seen in the Finder: Ctrl+G target when no Finder window is open.
    private(set) var lastFinderFolder: URL?

    @ObservationIgnored private let storage: JSONStorage<Payload>?
    @ObservationIgnored private let now: () -> Date

    init(storage: JSONStorage<Payload>? = JSONStorage(fileName: "history.json"), now: @escaping () -> Date = Date.init) {
        self.storage = storage
        self.now = now
        if let payload = storage?.load() {
            entries = payload.entries
            lastFinderFolder = payload.lastFinderFolder.map { URL(fileURLWithPath: $0, isDirectory: true) }
        }
    }

    func record(_ url: URL, fromFinder: Bool = false) {
        let path = Self.normalized(url)
        guard !Self.isIgnored(path) else { return }
        if fromFinder { lastFinderFolder = URL(fileURLWithPath: path, isDirectory: true) }
        if let i = entries.firstIndex(where: { $0.path == path }) {
            entries[i].count += 1
            entries[i].lastUsed = now()
        } else {
            entries.append(Entry(path: path, count: 1, lastUsed: now()))
        }
        if entries.count > Self.maxKept {
            entries.sort { score($0) > score($1) }
            entries.removeLast(entries.count - Self.maxKept)
        }
        persist()
    }

    /// Best folders first, duplicates already merged.
    func top(_ limit: Int = HistoryStore.maxShown) -> [URL] {
        entries.sorted { score($0) > score($1) }
            .prefix(min(limit, Self.maxShown))
            .map { URL(fileURLWithPath: $0.path, isDirectory: true) }
    }

    func remove(_ url: URL) {
        let path = Self.normalized(url)
        entries.removeAll { $0.path == path }
        if lastFinderFolder.map(Self.normalized) == path { lastFinderFolder = nil }
        persist()
    }

    /// At launch: forget folders that no longer exist.
    func purgeMissing(exists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) {
        let before = entries.count
        entries.removeAll { !exists($0.path) }
        if let last = lastFinderFolder, !exists(last.path) { lastFinderFolder = nil }
        if entries.count != before { persist() }
    }

    func clear() {
        entries = []
        lastFinderFolder = nil
        persist()
    }

    func flush() { storage?.flush() }

    // MARK: - Rules

    func score(_ entry: Entry) -> Double {
        let days = now().timeIntervalSince(entry.lastUsed) / 86_400
        let weight: Double = switch days {
        case ..<4: 1.0
        case ..<14: 0.7
        case ..<31: 0.5
        case ..<90: 0.3
        default: 0.1
        }
        return Double(entry.count) * weight
    }

    static func normalized(_ url: URL) -> String {
        let path = url.standardizedFileURL.path
        return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
    }

    /// System and hidden folders never enter the history.
    static func isIgnored(_ path: String) -> Bool {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let systemPrefixes = ["/private", "/tmp", "/var", "/etc", "/System", "/Library", "/usr", "/bin", "/sbin", "/opt", "/cores", "/dev",
                              home + "/Library"]
        if systemPrefixes.contains(where: { path == $0 || path.hasPrefix($0 + "/") }) { return true }
        return path.split(separator: "/").contains { $0.hasPrefix(".") }
    }

    private func persist() {
        storage?.save(Payload(entries: entries, lastFinderFolder: lastFinderFolder?.path))
    }
}
