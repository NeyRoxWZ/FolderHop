import Foundation
import Testing
@testable import FolderHop

@MainActor
struct HistoryStoreTests {
    final class Clock { var now = Date(timeIntervalSince1970: 1_800_000_000) }

    func make(_ clock: Clock = Clock()) -> HistoryStore {
        HistoryStore(storage: nil, now: { clock.now })
    }

    @Test func mergesDuplicatesAndTrailingSlash() {
        let store = make()
        store.record(URL(fileURLWithPath: "/Users/x/Projects"))
        store.record(URL(fileURLWithPath: "/Users/x/Projects/"))
        #expect(store.entries.count == 1)
        #expect(store.entries[0].count == 2)
    }

    @Test func ignoresSystemAndHiddenFolders() {
        let store = make()
        for path in ["/private/tmp", "/System/Library", NSHomeDirectory() + "/Library/Caches", "/Users/x/.git"] {
            store.record(URL(fileURLWithPath: path))
        }
        #expect(store.entries.isEmpty)
    }

    @Test func frecencyRanksRecentAndFrequentFirst() {
        let clock = Clock()
        let store = make(clock)
        let old = URL(fileURLWithPath: "/Users/x/Old")
        for _ in 0..<3 { store.record(old) }                 // 3 uses, 100 days ago
        clock.now += 100 * 86_400
        store.record(URL(fileURLWithPath: "/Users/x/New"))   // 1 use, today
        #expect(store.top().map(\.lastPathComponent) == ["New", "Old"])
    }

    @Test func keepsAtMost50AndShowsAtMost10() {
        let store = make()
        for i in 0..<60 { store.record(URL(fileURLWithPath: "/Users/x/F\(i)")) }
        #expect(store.entries.count == HistoryStore.maxKept)
        #expect(store.top(100).count == HistoryStore.maxShown)
    }

    @Test func purgeRemovesMissingFolders() {
        let store = make()
        store.record(URL(fileURLWithPath: "/Users/x/Gone"), fromFinder: true)
        store.record(URL(fileURLWithPath: "/Users/x/Here"))
        store.purgeMissing { $0.hasSuffix("Here") }
        #expect(store.entries.map(\.path) == ["/Users/x/Here"])
        #expect(store.lastFinderFolder == nil)
    }

    @Test func persistsThroughStorage() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let storage = JSONStorage<HistoryStore.Payload>(fileName: "history.json", directory: dir)
        let store = HistoryStore(storage: storage)
        store.record(URL(fileURLWithPath: "/Users/x/Docs"), fromFinder: true)
        store.flush()
        let reloaded = HistoryStore(storage: storage)
        #expect(reloaded.entries.map(\.path) == ["/Users/x/Docs"])
        #expect(reloaded.lastFinderFolder?.path == "/Users/x/Docs")
    }
}

@MainActor
struct FavoritesStoreTests {
    @Test func addDedupeMoveRemove() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let a = dir.appendingPathComponent("A"), b = dir.appendingPathComponent("B")
        try FileManager.default.createDirectory(at: a, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: b, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = FavoritesStore(storage: nil)
        #expect(store.add(a))
        #expect(!store.add(a))
        #expect(store.add(b))
        store.move(fromOffsets: [1], toOffset: 0)
        #expect(store.favorites.map(\.name) == ["B", "A"])
        store.remove(id: store.favorites[0].id)
        #expect(store.favorites.map(\.name) == ["A"])
    }

    @Test func followsRename() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let original = dir.appendingPathComponent("Clients")
        try FileManager.default.createDirectory(at: original, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = FavoritesStore(storage: nil)
        store.add(original)
        try FileManager.default.moveItem(at: original, to: dir.appendingPathComponent("Customers"))
        #expect(store.urls.first?.lastPathComponent == "Customers")
        #expect(store.favorites[0].name == "Customers")
    }
}

struct PathFormatterTests {
    let home = "/Users/me"

    @Test func replacesHome() {
        #expect(PathFormatter.abbreviated(URL(fileURLWithPath: "/Users/me/Documents/"), home: home) == "~/Documents")
        #expect(PathFormatter.abbreviated(URL(fileURLWithPath: "/Users/me"), home: home) == "~")
    }

    @Test func shortensFromTheMiddle() {
        let url = URL(fileURLWithPath: "/Users/me/Documents/Work/Clients/Dupont/Quotes")
        let short = PathFormatter.abbreviated(url, maxLength: 24, home: home)
        #expect(short == "~/…/Dupont/Quotes")
        #expect(short.count <= 24)
    }

    @Test func keepsAccentsAndEmoji() {
        let url = URL(fileURLWithPath: "/Volumes/Disque/Été 📸")
        #expect(PathFormatter.abbreviated(url, home: home) == "/Volumes/Disque/Été 📸")
    }
}
