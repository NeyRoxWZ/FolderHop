import Foundation

/// Persists one Codable value as JSON in ~/Library/Application Support/FolderHop/.
/// Writes are grouped (2 s delay) and atomic (temp file then replace).
@MainActor
final class JSONStorage<Value: Codable> {
    let fileURL: URL
    private var pendingValue: Value?
    private var pendingTask: Task<Void, Never>?

    static var defaultDirectory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("FolderHop", isDirectory: true)
    }

    init(fileName: String, directory: URL = JSONStorage.defaultDirectory) {
        fileURL = directory.appendingPathComponent(fileName)
    }

    func load() -> Value? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(Value.self, from: data)
    }

    func save(_ value: Value) {
        pendingValue = value
        pendingTask?.cancel()
        pendingTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            self?.flush()
        }
    }

    /// Writes now (also called when the app quits, so nothing is lost).
    func flush() {
        guard let value = pendingValue else { return }
        pendingValue = nil
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            try encoder.encode(value).write(to: fileURL, options: .atomic)
        } catch {
            NSLog("FolderHop: could not save \(fileURL.lastPathComponent): \(error)")
        }
    }
}
