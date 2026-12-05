import AppKit

/// F8: for apps whose Save / Open window is not the standard one.
@MainActor
enum FallbackService {
    /// Copies the folder path and shows "Path copied — paste it in the window".
    static func copyPath(_ folder: URL) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(folder.path, forType: .string)
        HUD.show(String(localized: "Path copied — paste it in the window"), detail: PathFormatter.abbreviated(folder))
    }

    /// "Type the path" mode: pastes the path into the focused field, presses Return,
    /// then puts the user's clipboard back.
    static func typePath(_ folder: URL) async {
        let pasteboard = NSPasteboard.general
        let previous = pasteboard.string(forType: .string)
        pasteboard.clearContents()
        pasteboard.setString(folder.path, forType: .string)
        try? await Task.sleep(for: .milliseconds(150)) // let the user release Ctrl+G
        postKey(9 /* kVK_ANSI_V */, flags: .maskCommand)
        try? await Task.sleep(for: .milliseconds(150))
        postKey(36 /* Return */, flags: [])
        try? await Task.sleep(for: .milliseconds(300))
        pasteboard.clearContents()
        if let previous { pasteboard.setString(previous, forType: .string) }
    }

    /// Menu "Report an unsupported app": opens a prefilled GitHub issue in the browser.
    static func reportURL(for app: NSRunningApplication?) -> URL? {
        let bundle = app?.bundleURL.flatMap(Bundle.init(url:))
        let name = app?.localizedName ?? "?"
        let version = bundle?.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let body = """
        App: \(name) (\(app?.bundleIdentifier ?? "?")) \(version)
        macOS: \(ProcessInfo.processInfo.operatingSystemVersionString)
        FolderHop: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")

        What happens:
        """
        var components = URLComponents(string: "https://github.com/NeyRoxWZ/FolderHop/issues/new")
        components?.queryItems = [
            .init(name: "title", value: "Unsupported app: \(name)"),
            .init(name: "labels", value: "unsupported-app"),
            .init(name: "body", value: body),
        ]
        return components?.url
    }

    private static func postKey(_ code: CGKeyCode, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: down)
            event?.flags = flags
            event?.post(tap: .cghidEventTap)
        }
    }
}

/// Small transient message near the top of the screen (no notification permission needed).
@MainActor
enum HUD {
    private static var panel: NSPanel?
    private static var hideTask: Task<Void, Never>?

    static func show(_ text: String, detail: String? = nil) {
        let panel = self.panel ?? {
            let p = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.level = .statusBar
            p.isOpaque = false
            p.backgroundColor = .clear
            p.ignoresMouseEvents = true
            p.collectionBehavior = [.canJoinAllSpaces, .transient, .fullScreenAuxiliary]
            return p
        }()
        self.panel = panel

        let title = NSTextField(labelWithString: text)
        title.font = .boldSystemFont(ofSize: 14)
        let stack = NSStackView(views: [title] + (detail.map { [NSTextField(labelWithString: $0)] } ?? []))
        stack.orientation = .vertical
        stack.edgeInsets = NSEdgeInsets(top: 12, left: 18, bottom: 12, right: 18)
        let effect = NSVisualEffectView()
        effect.material = .hudWindow
        effect.state = .active
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 12
        effect.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: effect.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: effect.trailingAnchor),
            stack.topAnchor.constraint(equalTo: effect.topAnchor),
            stack.bottomAnchor.constraint(equalTo: effect.bottomAnchor),
        ])
        panel.contentView = effect
        let size = stack.fittingSize
        let screen = NSScreen.main?.visibleFrame ?? .zero
        panel.setFrame(CGRect(x: screen.midX - size.width / 2, y: screen.maxY - size.height - 40,
                              width: size.width, height: size.height), display: true)
        panel.setAccessibilityLabel(text)
        panel.orderFrontRegardless()
        NSAccessibility.post(element: panel, notification: .announcementRequested,
                             userInfo: [.announcement: text])

        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            panel.orderOut(nil)
        }
    }
}
