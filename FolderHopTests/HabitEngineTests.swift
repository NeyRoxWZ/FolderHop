import Foundation
import Testing
@testable import FolderHop

@MainActor
struct HabitEngineTests {
    let app = "com.example.writer"
    let invoices = URL(fileURLWithPath: "/Users/x/Invoices")
    let photos = URL(fileURLWithPath: "/Users/x/Photos")
    let generic: Set<String> = ["Documents", "Desktop"]

    @Test func oneUseIsNotAHabit() {
        let habits = HabitEngine(storage: nil)
        habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices)
        #expect(habits.suggestion(bundleID: app, kind: .save, ext: "pdf") == nil)
    }

    /// Spec acceptance: after 2 PDFs saved in the same folder, the 3rd opens there directly;
    /// an image from the same app does not.
    @Test func twoPdfsThenThirdJumpsButImageDoesNot() {
        let habits = HabitEngine(storage: nil)
        habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices)
        habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices)
        #expect(habits.autoJumpTarget(bundleID: app, kind: .save, ext: "pdf", startFolderName: "Documents",
                                      genericFolderNames: generic)?.path == invoices.path)
        #expect(habits.autoJumpTarget(bundleID: app, kind: .save, ext: "png", startFolderName: "Documents",
                                      genericFolderNames: generic) == nil)
    }

    @Test func noAutoJumpWhenAppProposesItsOwnFolder() {
        let habits = HabitEngine(storage: nil)
        for _ in 0..<2 { habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices) }
        #expect(habits.autoJumpTarget(bundleID: app, kind: .save, ext: "pdf", startFolderName: "Project X",
                                      genericFolderNames: generic) == nil)
    }

    @Test func noAutoJumpForOpenDialogs() {
        let habits = HabitEngine(storage: nil)
        for _ in 0..<2 { habits.learn(bundleID: app, kind: .open, ext: nil, folder: invoices) }
        #expect(habits.suggestion(bundleID: app, kind: .open, ext: nil)?.path == invoices.path)
        #expect(habits.autoJumpTarget(bundleID: app, kind: .open, ext: nil, startFolderName: "Documents",
                                      genericFolderNames: generic) == nil)
    }

    @Test func habitChangesAfterTwoUsesOfNewFolder() {
        let habits = HabitEngine(storage: nil)
        for _ in 0..<3 { habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices) }
        habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: photos)
        #expect(habits.suggestion(bundleID: app, kind: .save, ext: "pdf")?.path == invoices.path)
        habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: photos)
        #expect(habits.suggestion(bundleID: app, kind: .save, ext: "pdf")?.path == photos.path)
    }

    @Test func suggestionFallsBackToAppAlone() {
        let habits = HabitEngine(storage: nil)
        for _ in 0..<2 { habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices) }
        #expect(habits.suggestion(bundleID: app, kind: .save, ext: "docx")?.path == invoices.path)
        #expect(habits.suggestion(bundleID: "com.other", kind: .save, ext: "pdf") == nil)
    }

    @Test func keepsOnlyLastFiveUses() {
        let habits = HabitEngine(storage: nil)
        for _ in 0..<2 { habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: invoices) }
        for i in 0..<5 { habits.learn(bundleID: app, kind: .save, ext: "pdf", folder: URL(fileURLWithPath: "/Users/x/T\(i)")) }
        #expect(habits.suggestion(bundleID: app, kind: .save, ext: "pdf") == nil)
    }

    @Test func extensionIsCaseInsensitive() {
        #expect(HabitEngine.fileExtension(of: "Report.PDF") == "pdf")
        #expect(HabitEngine.fileExtension(of: "Untitled") == "")
    }
}
