import AppKit

/// F2: while a Save / Open dialog is shown, puts a clickable tinted layer on every visible
/// Finder window (and the empty desktop). Clicking one makes the dialog jump there.
@MainActor
final class OverlayController {
    var onPick: ((URL) -> Void)?
    var color: NSColor = .controlAccentColor

    private var panels: [OverlayPanel] = []
    private var timer: Timer?
    private var signature = ""

    func show() {
        guard timer == nil else { return }
        refresh(force: true)
        // Follows Finder windows that move or open; the check is a cheap window-server query.
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh(force: false) }
        }
    }

    /// Never leaves a ghost layer: called on dialog close, app switch, exclusion.
    func hide() {
        timer?.invalidate()
        timer = nil
        panels.forEach { $0.orderOut(nil) }
        panels = []
        signature = ""
    }

    private func refresh(force: Bool) {
        let sig = FinderBridge.onScreenWindows().map { "\($0.number):\($0.rect)" }.joined(separator: "|")
        guard force || sig != signature else { return }
        signature = sig
        panels.forEach { $0.orderOut(nil) }
        panels = []

        for window in FinderBridge.visibleWindows() {
            let panel = OverlayPanel(frame: window.frame, level: .normal, view: FolderOverlayView(
                title: FileManager.default.displayName(atPath: window.folder.path), color: color
            ) { [weak self] in self?.onPick?(window.folder) })
            // Just above its Finder window: other windows (and the dialog) stay on top of it.
            panel.order(.above, relativeTo: window.number)
            panels.append(panel)
        }

        // shortcut: the desktop catcher swallows clicks on desktop icons while a dialog is open;
        // fine for v1, revisit if testers drag desktop files into Open dialogs.
        let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0]
        for screen in NSScreen.screens {
            let level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
            let panel = OverlayPanel(frame: screen.frame, level: level, view: DesktopCatcherView { [weak self] in
                self?.onPick?(desktop)
            })
            panel.orderFront(nil)
            panels.append(panel)
        }
    }
}

/// Borderless, transparent, never becomes key and never activates FolderHop,
/// so the app with the dialog stays in front.
private final class OverlayPanel: NSPanel {
    init(frame: CGRect, level: NSWindow.Level, view: NSView) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        self.level = level
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary]
        contentView = view
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

private final class FolderOverlayView: NSView {
    private let action: () -> Void
    private let color: NSColor
    private var hovered = false { didSet { needsDisplay = true } }
    private let label: NSTextField

    init(title: String, color: NSColor, action: @escaping () -> Void) {
        self.action = action
        self.color = color
        label = NSTextField(labelWithString: title)
        super.init(frame: .zero)
        label.font = .boldSystemFont(ofSize: 20)
        label.textColor = .white
        label.alignment = .center
        label.wantsLayer = true
        label.layer?.backgroundColor = color.withAlphaComponent(0.85).cgColor
        label.layer?.cornerRadius = 8
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -16),
        ])
        setAccessibilityRole(.button)
        setAccessibilityLabel(title)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self))
    }

    override func mouseEntered(with event: NSEvent) { hovered = true }
    override func mouseExited(with event: NSEvent) { hovered = false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { action() }

    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 2, dy: 2), xRadius: 10, yRadius: 10)
        color.withAlphaComponent(hovered ? 0.35 : 0.12).setFill()
        path.fill()
        color.withAlphaComponent(hovered ? 0.9 : 0.5).setStroke()
        path.lineWidth = hovered ? 4 : 2
        path.stroke()
    }
}

/// Near-invisible layer over the desktop: a click on empty desktop jumps to ~/Desktop.
private final class DesktopCatcherView: NSView {
    private let action: () -> Void
    init(action: @escaping () -> Void) {
        self.action = action
        super.init(frame: .zero)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { action() }
    override func draw(_ dirtyRect: NSRect) {
        // Fully transparent pixels let clicks through; 1 % alpha catches them, invisible to the eye.
        NSColor.black.withAlphaComponent(0.01).setFill()
        dirtyRect.fill()
    }
}
