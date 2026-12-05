import Foundation

/// Short, readable folder paths for menus and the side panel.
enum PathFormatter {
    /// "/Users/me/Documents/Clients" -> "~/Documents/Clients". A long path keeps its first
    /// component and as many trailing folders as fit: "~/…/Dupont/Devis".
    static func abbreviated(_ url: URL, maxLength: Int = 40, home: String = NSHomeDirectory()) -> String {
        var path = url.standardizedFileURL.path
        if path.count > 1, path.hasSuffix("/") { path.removeLast() }
        if path == home { return "~" }
        if path.hasPrefix(home + "/") { path = "~" + path.dropFirst(home.count) }

        let parts = path.split(separator: "/").map(String.init)
        guard path.count > maxLength, parts.count > 2 else { return path }

        let head = path.hasPrefix("/") ? "/" + parts[0] : parts[0]
        var tail = [parts[parts.count - 1]]
        for part in parts.dropFirst().dropLast().reversed() {
            if ([head, "…", part] + tail).joined(separator: "/").count > maxLength { break }
            tail.insert(part, at: 0)
        }
        return ([head, "…"] + tail).joined(separator: "/")
    }
}
