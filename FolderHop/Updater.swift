import Sparkle
import SwiftUI

/// Sparkle 2: signed (EdDSA) updates from GitHub Releases. Checks once a day unless turned off.
/// FolderHop has no Dock icon, so a scheduled update must bring the app forward to be seen
/// ("gentle reminders" for background apps).
@MainActor
final class Updater: NSObject, SPUStandardUserDriverDelegate {
    private var controller: SPUStandardUpdaterController!

    override init() {
        super.init()
        controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: self)
    }

    var automaticallyChecks: Bool {
        get { controller.updater.automaticallyChecksForUpdates }
        set { controller.updater.automaticallyChecksForUpdates = newValue }
    }

    func checkForUpdates() {
        NSApp.activate()
        controller.checkForUpdates(nil)
    }

    // MARK: - SPUStandardUserDriverDelegate

    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    nonisolated func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem,
                                                               state: SPUUserUpdateState) {
        // A menu bar app is never active by itself: without this the update window stays hidden.
        MainActor.assumeIsolated { NSApp.activate() }
    }
}
