import AppKit
import ApplicationServices
import CoreServices

/// F7 helpers: what the dialog shows, and which folder the user really saved to / opened from.
/// See docs/prototype-findings.md (a).
@MainActor
extension DialogDetector.Dialog {
    /// Save dialogs: the name typed by the user.
    var fileName: String? {
        element.first(maxDepth: 6) { $0.identifier == "saveAsNameTextField" }?.stringValue
    }

    /// Display name of the folder the dialog shows ("Documents"), collapsed or expanded.
    var folderName: String? {
        element.first(maxDepth: 6) { $0.identifier == "where popup" }?.stringValue
    }

    /// Full path of the shown folder, only readable when the dialog is expanded and the folder has items:
    /// items carry AXURL; the deepest parent is the folder being browsed.
    var folderGuess: URL? {
        let items = element.all(maxDepth: 12) { ($0.attribute("AXURL") as URL?) != nil }.prefix(300)
        return items.compactMap { ($0.attribute("AXURL") as URL?)?.deletingLastPathComponent() }
            .max { $0.path.count < $1.path.count }
    }
}

@MainActor
enum DialogOutcome {
    /// Paths of the documents the app's windows show (AXDocument).
    static func documentPaths(pid: pid_t) -> Set<String> {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        let windows: [AXUIElement] = app.attribute(kAXWindowsAttribute) ?? []
        return Set(windows.compactMap { window in
            (window.attribute(kAXDocumentAttribute) as String?).flatMap { URL(string: $0)?.path }
        })
    }

    /// Folder of the file the dialog produced, or nil (cancelled / unknown):
    /// 1) a document window that was not there before; 2) a file with the typed name created on disk
    /// in the next 5 s (FSEvents); only file names are looked at, never contents.
    static func resolve(pid: pid_t, documentsBefore: Set<String>, typedName: String?,
                        since eventID: FSEventStreamEventId) async -> URL? {
        try? await Task.sleep(for: .milliseconds(800))
        let newDocs = documentPaths(pid: pid).subtracting(documentsBefore)
        if let doc = newDocs.first(where: { typedName == nil || matches(URL(fileURLWithPath: $0).lastPathComponent, typedName!) })
            ?? newDocs.first {
            return URL(fileURLWithPath: doc).deletingLastPathComponent()
        }
        guard let typedName, !typedName.isEmpty else { return nil }
        return await CreatedFileWatcher.find(name: typedName, since: eventID, timeout: .seconds(5))?
            .deletingLastPathComponent()
    }

    /// "Report" matches "Report.pdf" (hidden extension) and "Report.pdf".
    static func matches(_ fileName: String, _ typed: String) -> Bool {
        fileName == typed || (fileName as NSString).deletingPathExtension == typed
    }
}

/// Watches FSEvents for a newly created file with a given name (home folder and external disks).
@MainActor
final class CreatedFileWatcher {
    private var continuation: CheckedContinuation<URL?, Never>?
    private var stream: FSEventStreamRef?
    private let name: String

    private init(name: String) { self.name = name }

    static func find(name: String, since eventID: FSEventStreamEventId, timeout: Duration) async -> URL? {
        let watcher = CreatedFileWatcher(name: name)
        return await withCheckedContinuation { continuation in
            watcher.continuation = continuation
            watcher.start(since: eventID)
            Task { @MainActor in
                try? await Task.sleep(for: timeout)
                watcher.finish(nil)
            }
        }
    }

    private func start(since eventID: FSEventStreamEventId) {
        var context = FSEventStreamContext(version: 0, info: Unmanaged.passRetained(self).toOpaque(),
                                           retain: nil, release: nil, copyDescription: nil)
        let callback: FSEventStreamCallback = { _, info, count, paths, flags, _ in
            guard let info else { return }
            let watcher = Unmanaged<CreatedFileWatcher>.fromOpaque(info).takeUnretainedValue()
            let list = Unmanaged<CFArray>.fromOpaque(paths).takeUnretainedValue() as? [String] ?? []
            let created = (0..<count).compactMap { i -> String? in
                let f = flags[i]
                let isFile = f & UInt32(kFSEventStreamEventFlagItemIsFile) != 0
                let made = f & UInt32(kFSEventStreamEventFlagItemCreated | kFSEventStreamEventFlagItemRenamed) != 0
                return isFile && made && i < list.count ? list[i] : nil
            }
            MainActor.assumeIsolated { watcher.check(created) }
        }
        let paths = [NSHomeDirectory(), "/Volumes"] as CFArray
        let flags = UInt32(kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagUseCFTypes)
        guard let stream = FSEventStreamCreate(nil, callback, &context, paths, eventID, 0.2, flags) else {
            finish(nil)
            return
        }
        self.stream = stream
        FSEventStreamSetDispatchQueue(stream, .main)
        FSEventStreamStart(stream)
    }

    private func check(_ paths: [String]) {
        if let hit = paths.first(where: { DialogOutcome.matches(($0 as NSString).lastPathComponent, name) }),
           FileManager.default.fileExists(atPath: hit) {
            finish(URL(fileURLWithPath: hit))
        }
    }

    private func finish(_ url: URL?) {
        guard let continuation else { return }
        self.continuation = nil
        if let stream {
            FSEventStreamStop(stream)
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
            self.stream = nil
            Unmanaged.passUnretained(self).release() // balances passRetained in start()
        }
        continuation.resume(returning: url)
    }
}
