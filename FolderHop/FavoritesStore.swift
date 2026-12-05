import Foundation
import Observation

/// F6: pinned folders, stored as macOS bookmarks so they follow renames and moves.
@MainActor
@Observable
final class FavoritesStore {
    struct Favorite: Codable, Identifiable, Equatable {
        var id = UUID()
        var bookmark: Data
        var lastKnownPath: String
        var name: String { (lastKnownPath as NSString).lastPathComponent }
    }

    private(set) var favorites: [Favorite] = []
    @ObservationIgnored private let storage: JSONStorage<[Favorite]>?

    init(storage: JSONStorage<[Favorite]>? = JSONStorage(fileName: "favorites.json")) {
        self.storage = storage
        favorites = storage?.load() ?? []
    }

    /// Returns false if the folder is already a favorite or cannot be bookmarked.
    @discardableResult
    func add(_ url: URL) -> Bool {
        let path = HistoryStore.normalized(url)
        guard !favorites.contains(where: { resolve($0)?.path == path }),
              let data = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
        else { return false }
        favorites.append(Favorite(bookmark: data, lastKnownPath: path))
        persist()
        return true
    }

    func remove(id: Favorite.ID) {
        favorites.removeAll { $0.id == id }
        persist()
    }

    func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        favorites.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    /// Current location of a favorite; refreshes the bookmark when macOS says it is stale.
    func resolve(_ favorite: Favorite) -> URL? {
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: favorite.bookmark, options: [.withoutUI, .withoutMounting],
                                 relativeTo: nil, bookmarkDataIsStale: &stale) else { return nil }
        let path = HistoryStore.normalized(url)
        if let i = favorites.firstIndex(where: { $0.id == favorite.id }),
           stale || favorites[i].lastKnownPath != path {
            if stale, let fresh = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil) {
                favorites[i].bookmark = fresh
            }
            favorites[i].lastKnownPath = path
            persist()
        }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    var urls: [URL] { favorites.compactMap(resolve) }

    func flush() { storage?.flush() }

    /// Finder sidebar favorites. Needs Full Disk Access; returns [] without it.
    static func finderSidebarFolders() -> [URL] {
        let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
            "Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.FavoriteItems.sfl3")
        guard let data = try? Data(contentsOf: file),
              let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return [] }
        unarchiver.requiresSecureCoding = false
        let root = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSDictionary
        let items = root?["items"] as? [NSDictionary] ?? []
        return items.compactMap { item in
            guard let bookmark = item["Bookmark"] as? Data else { return nil }
            var stale = false
            guard let url = try? URL(resolvingBookmarkData: bookmark, options: [.withoutUI, .withoutMounting],
                                     relativeTo: nil, bookmarkDataIsStale: &stale),
                  url.isFileURL, url.hasDirectoryPath || (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
            else { return nil }
            return url
        }
    }

    private func persist() { storage?.save(favorites) }
}
