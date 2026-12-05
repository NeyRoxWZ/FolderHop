import Foundation
import Observation

/// F7: learns, per app and per file type, the folder the user usually saves to / opens from.
@MainActor
@Observable
final class HabitEngine {
    /// Last folders used per key, oldest first, at most 5.
    private(set) var uses: [String: [String]] = [:]
    @ObservationIgnored private let storage: JSONStorage<[String: [String]]>?
    static let window = 5

    init(storage: JSONStorage<[String: [String]]>? = JSONStorage(fileName: "habits.json")) {
        self.storage = storage
        uses = storage?.load() ?? [:]
    }

    // MARK: - Keys

    /// Save keys carry the extension ("" when the name shows none); Open keys have none.
    static func preciseKey(bundleID: String, kind: DialogDetector.Kind, ext: String?) -> String? {
        guard kind == .save, let ext else { return nil }
        return "\(bundleID)|save|\(ext.lowercased())"
    }

    static func appKey(bundleID: String, kind: DialogDetector.Kind) -> String {
        "\(bundleID)|\(kind.rawValue)"
    }

    static func fileExtension(of name: String) -> String { (name as NSString).pathExtension.lowercased() }

    // MARK: - Learning

    func learn(bundleID: String, kind: DialogDetector.Kind, ext: String?, folder: URL) {
        let path = HistoryStore.normalized(folder)
        var keys = [Self.appKey(bundleID: bundleID, kind: kind)]
        if let precise = Self.preciseKey(bundleID: bundleID, kind: kind, ext: ext) { keys.append(precise) }
        for key in keys {
            var list = uses[key] ?? []
            list.append(path)
            uses[key] = Array(list.suffix(Self.window))
        }
        storage?.save(uses)
    }

    // MARK: - Rules

    /// The most recently used folder that appears at least twice among the last 5 uses.
    /// So a folder becomes usual after 2 uses, and a new folder takes over after 2 uses too.
    func usualFolder(forKey key: String) -> URL? {
        guard let list = uses[key] else { return nil }
        for path in list.reversed() where list.filter({ $0 == path }).count >= 2 {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        return nil
    }

    /// Shown at the top of the side panel: most precise key first, then the app alone.
    func suggestion(bundleID: String, kind: DialogDetector.Kind, ext: String?) -> URL? {
        if let precise = Self.preciseKey(bundleID: bundleID, kind: kind, ext: ext),
           let folder = usualFolder(forKey: precise) { return folder }
        return usualFolder(forKey: Self.appKey(bundleID: bundleID, kind: kind))
    }

    /// Automatic jump: Save only, exact app + file type only (an image never follows the PDF habit),
    /// and only when the dialog opened in a generic folder (the app did not propose its own).
    func autoJumpTarget(bundleID: String, kind: DialogDetector.Kind, ext: String?,
                        startFolderName: String?, genericFolderNames: Set<String> = HabitEngine.genericFolderNames) -> URL? {
        guard kind == .save,
              let start = startFolderName, genericFolderNames.contains(start),
              let precise = Self.preciseKey(bundleID: bundleID, kind: kind, ext: ext),
              let folder = usualFolder(forKey: precise),
              FileManager.default.displayName(atPath: folder.path) != start else { return nil }
        return folder
    }

    /// Display names (as the dialog shows them) of Documents, Desktop, Downloads and Home.
    static var genericFolderNames: Set<String> {
        let fm = FileManager.default
        var urls = [fm.homeDirectoryForCurrentUser]
        for dir in [FileManager.SearchPathDirectory.documentDirectory, .desktopDirectory, .downloadsDirectory] {
            urls += fm.urls(for: dir, in: .userDomainMask)
        }
        return Set(urls.map { fm.displayName(atPath: $0.path) })
    }

    func clear() {
        uses = [:]
        storage?.save(uses)
    }

    func flush() { storage?.flush() }
}
