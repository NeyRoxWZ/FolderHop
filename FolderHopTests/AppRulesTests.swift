import Foundation
import Testing
@testable import FolderHop

@MainActor
struct AppRulesTests {
    @Test func excludeAndRestore() {
        let rules = AppRules(storage: nil)
        #expect(!rules.isExcluded("com.apple.TextEdit"))
        rules.setExcluded("com.apple.TextEdit", true)
        #expect(rules.isExcluded("com.apple.TextEdit"))
        rules.setExcluded("com.apple.TextEdit", false)
        #expect(!rules.isExcluded("com.apple.TextEdit"))
        #expect(!rules.isExcluded(nil))
    }

    @Test func blenderUsesFallbackByDefaultAndTypingIsOff() {
        let rules = AppRules(storage: nil)
        #expect(rules.usesFallback("org.blenderfoundation.blender"))
        #expect(!rules.typesPath("org.blenderfoundation.blender"))
        #expect(!rules.usesFallback("com.apple.TextEdit"))
    }

    @Test func persists() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let storage = JSONStorage<AppRules.Rules>(fileName: "rules.json", directory: dir)
        let rules = AppRules(storage: storage)
        rules.setTypePath("org.gimp.gimp", true)
        rules.flush()
        #expect(AppRules(storage: storage).typesPath("org.gimp.gimp"))
    }
}
