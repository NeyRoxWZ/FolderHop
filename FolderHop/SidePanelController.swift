import AppKit
import SwiftUI

/// F4: small floating panel next to the Save / Open dialog with Finder windows, the suggested
/// folder (F7), recents (F5) and favorites (F6). Rows 1–9 answer Ctrl+1…9.
@MainActor
final class SidePanelController {
    struct Row: Identifiable {
        enum Group: String { case finder = "Finder Windows", suggested = "Suggested", recents = "Recents", favorites = "Favorites" }
        let id = UUID()
        let group: Group
        let url: URL
        var number: Int?
    }

    var onPick: ((URL) -> Void)?
    var onPin: ((URL) -> Void)?
    private(set) var rows: [Row] = []
    private var panel: NSPanel?
    static let width: CGFloat = 270

    func show(rows newRows: [Row], beside dialogFrame: CGRect) {
        rows = newRows
        for i in rows.indices where i < 9 { rows[i].number = i + 1 }
        let view = SidePanelView(rows: rows, pick: { [weak self] url in self?.onPick?(url) },
                                 pin: { [weak self] url in self?.onPin?(url) })
        let hosting = NSHostingView(rootView: view)
        let height = min(max(hosting.fittingSize.height, 80), 520)

        let panel = self.panel ?? Self.makePanel()
        panel.contentView = hosting
        panel.setContentSize(CGSize(width: Self.width, height: height))
        self.panel = panel
        follow(dialogFrame)
        panel.orderFrontRegardless()
    }

    /// `dialogFrame` is in accessibility coordinates (top-left origin).
    func follow(_ dialogFrame: CGRect) {
        guard let panel else { return }
        let mainHeight = NSScreen.screens.first?.frame.height ?? 0
        let dialog = CGRect(x: dialogFrame.minX, y: mainHeight - dialogFrame.maxY,
                            width: dialogFrame.width, height: dialogFrame.height)
        let screen = NSScreen.screens.first { $0.frame.intersects(dialog) }?.visibleFrame ?? .zero
        let size = panel.frame.size
        let top = min(dialog.maxY, screen.maxY)
        var origin: CGPoint
        if dialog.maxX + 8 + size.width <= screen.maxX {
            origin = CGPoint(x: dialog.maxX + 8, y: top - size.height)          // right of the dialog
        } else if dialog.minX - 8 - size.width >= screen.minX {
            origin = CGPoint(x: dialog.minX - 8 - size.width, y: top - size.height) // left
        } else {
            origin = CGPoint(x: dialog.maxX - size.width - 12, y: dialog.minY + 12) // over it, bottom right
        }
        origin.y = max(origin.y, screen.minY)
        if panel.frame.origin != origin { panel.setFrameOrigin(origin) }
    }

    func hide() {
        panel?.orderOut(nil)
        rows = []
    }

    func pick(number: Int) {
        guard let row = rows.first(where: { $0.number == number }) else { NSSound.beep(); return }
        onPick?(row.url)
    }

    private static func makePanel() -> NSPanel {
        // Borderless: no invisible title bar eating the top of the panel; the SwiftUI view draws the rounded box.
        let panel = KeyablePanel(contentRect: .zero, styleMask: [.nonactivatingPanel, .borderless],
                                 backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovable = false
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary, .moveToActiveSpace]
        return panel
    }
}

private struct SidePanelView: View {
    let rows: [SidePanelController.Row]
    let pick: (URL) -> Void
    let pin: (URL) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if rows.isEmpty {
                Text("Open a folder in the Finder or add a favorite")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
            ForEach(groups, id: \.self) { group in
                Text(LocalizedStringKey(group.rawValue))
                    .textCase(.uppercase)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, group == groups.first ? 2 : 8)
                    .padding(.horizontal, 8)
                ForEach(rows.filter { $0.group == group }) { row in
                    RowView(row: row) { pick(row.url) }
                        .contextMenu { Button("Pin to Favorites") { pin(row.url) } }
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .frame(width: SidePanelController.width, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(.separator, lineWidth: 0.5))
    }

    private var groups: [SidePanelController.Row.Group] {
        var seen: [SidePanelController.Row.Group] = []
        for row in rows where !seen.contains(row.group) { seen.append(row.group) }
        return seen
    }
}

private struct RowView: View {
    let row: SidePanelController.Row
    let action: () -> Void
    @State private var hovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: row.url.path))
                    .resizable()
                    .frame(width: 18, height: 18)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 4) {
                        Text(FileManager.default.displayName(atPath: row.url.path)).lineLimit(1)
                        if row.group == .suggested {
                            Text("Usual")
                                .font(.caption2)
                                .padding(.horizontal, 4)
                                .background(Capsule().fill(Color.accentColor.opacity(0.2)))
                        }
                    }
                    Text(PathFormatter.abbreviated(row.url, maxLength: 34))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                if let number = row.number {
                    Text("⌃\(number)").font(.caption.monospaced()).foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 3)
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
            .background(RoundedRectangle(cornerRadius: 6).fill(hovered ? Color.accentColor.opacity(0.15) : .clear))
        }
        .buttonStyle(.plain)
        .onHover { hovered = $0 }
        .accessibilityLabel(FileManager.default.displayName(atPath: row.url.path))
    }
}

/// A borderless panel still has to take clicks for its buttons, without activating FolderHop.
private final class KeyablePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
