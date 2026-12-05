import AppKit

/// Reads folders from Finder windows through Apple Events.
@MainActor
enum FinderBridge {
    struct Window {
        let number: Int      // CGWindowID, to order overlays just above it
        let frame: CGRect    // Cocoa coordinates (bottom-left origin)
        let folder: URL
    }

    /// Folder shown by the frontmost Finder window, or nil (no window, or a special view like Recents).
    /// The first call triggers the macOS "FolderHop wants to control Finder" prompt.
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
        guard let path = run(source), !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    /// Finder windows visible on the current Space, with their folder (visible tab).
    static func visibleWindows() -> [Window] {
        let source = """
        tell application "Finder"
            set out to ""
            repeat with w in (get every Finder window)
                try
                    -- a filtered ("whose") reference cannot be coerced to alias: test inside the loop
                    set w to contents of w
                    if collapsed of w then error "minimized"
                    set b to bounds of w
                    set p to POSIX path of (target of w as alias)
                    set out to out & (item 1 of b) & "," & (item 2 of b) & "," & (item 3 of b) & "," & (item 4 of b) & tab & p & linefeed
                end try
            end repeat
            return out
        end tell
        """
        guard let text = run(source) else { return [] }
        let onScreen = onScreenWindows()
        let mainHeight = NSScreen.screens.first?.frame.height ?? 0

        return text.split(separator: "\n").compactMap { line in
            let parts = line.split(separator: "\t", maxSplits: 1)
            guard parts.count == 2 else { return nil }
            let n = parts[0].split(separator: ",").compactMap { Double($0) }
            guard n.count == 4 else { return nil }
            // AppleScript bounds: {left, top, right, bottom}, top-left origin like CGWindowList.
            let topLeftRect = CGRect(x: n[0], y: n[1], width: n[2] - n[0], height: n[3] - n[1])
            // Only windows really on screen (current Space): match against the window server list.
            guard let match = onScreen.first(where: { $0.rect.isClose(to: topLeftRect) }) else { return nil }
            let r = match.rect
            return Window(
                number: match.number,
                frame: CGRect(x: r.minX, y: mainHeight - r.maxY, width: r.width, height: r.height),
                folder: URL(fileURLWithPath: String(parts[1]), isDirectory: true)
            )
        }
    }

    /// Cheap (no Apple Event): Finder windows on screen, top-left coordinates. Used to notice moves.
    static func onScreenWindows() -> [(number: Int, rect: CGRect)] {
        guard let finder = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]] else { return [] }
        return list.compactMap { info in
            guard (info[kCGWindowOwnerPID as String] as? pid_t) == finder.processIdentifier,
                  (info[kCGWindowLayer as String] as? Int) == 0,
                  let number = info[kCGWindowNumber as String] as? Int,
                  let dict = info[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: dict) else { return nil }
            return (number, rect)
        }
    }

    private static func run(_ source: String) -> String? {
        var error: NSDictionary?
        return NSAppleScript(source: source)?.executeAndReturnError(&error).stringValue
    }
}

private extension CGRect {
    func isClose(to other: CGRect, tolerance: CGFloat = 4) -> Bool {
        abs(minX - other.minX) <= tolerance && abs(minY - other.minY) <= tolerance
            && abs(width - other.width) <= tolerance && abs(height - other.height) <= tolerance
    }
}
