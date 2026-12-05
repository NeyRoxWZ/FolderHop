import Foundation

/// Reads folders from Finder windows through Apple Events.
enum FinderBridge {
    /// Folder shown by the frontmost Finder window, or nil (no window, or a special view like Recents).
    /// The first call triggers the macOS "FolderHop wants to control Finder" prompt.
    @MainActor
    static func frontWindowFolder() -> URL? {
        let source = """
        tell application "Finder"
            if (count of Finder windows) is 0 then return ""
            try
                return POSIX path of (target of front Finder window as alias)
            on error
                return ""
            end try
        end tell
        """
        var error: NSDictionary?
        guard let path = NSAppleScript(source: source)?.executeAndReturnError(&error).stringValue,
              !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }
}
