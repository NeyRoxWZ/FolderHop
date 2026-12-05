import AppKit
import SwiftUI

/// First-run assistant: welcome, Accessibility, Finder automation, guided try.
@MainActor
enum Onboarding {
    private static var window: NSWindow?

    static func show(model: AppModel) {
        if window == nil {
            let w = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 520, height: 400),
                             styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = String(localized: "Welcome to FolderHop")
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: OnboardingView(model: model) { close() })
            w.center()
            window = w
        }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    static func close() {
        window?.close()
        window = nil
    }
}

private struct OnboardingView: View {
    @Bindable var model: AppModel
    let done: () -> Void
    @State private var page = 0
    @State private var launchAtLogin = true
    @State private var hop = false

    var body: some View {
        VStack(spacing: 20) {
            Group {
                switch page {
                case 0: welcome
                case 1: accessibility
                case 2: finder
                default: tryIt
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                ForEach(0..<4) { i in
                    Circle().fill(i == page ? Color.accentColor : Color.secondary.opacity(0.3)).frame(width: 7, height: 7)
                }
                Spacer()
                if page > 0 { Button("Back") { page -= 1 } }
                Button(page == 3 ? LocalizedStringKey("Done") : LocalizedStringKey("Continue")) { next() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(28)
        .frame(width: 520, height: 400)
        // Detects the permissions every second and moves on by itself.
        .task(id: page) {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if page == 1 && model.accessibilityGranted { page = 2 }
            }
        }
    }

    private var welcome: some View {
        VStack(spacing: 16) {
            HStack(spacing: 40) {
                Image(systemName: "doc.badge.arrow.up").font(.system(size: 44))
                Image(systemName: "arrow.right").font(.title).foregroundStyle(.secondary)
                Image(systemName: "folder.fill").font(.system(size: 44)).foregroundStyle(Color.accentColor)
                    .offset(y: hop ? -12 : 0)
                    .animation(.spring(duration: 0.5).repeatCount(10, autoreverses: true), value: hop)
            }
            .onAppear { hop = true }
            Text("Every Save and Open window, straight to the right folder.").font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
            Text("FolderHop never reads the contents of your files and never connects to the internet.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
        }
    }

    private var accessibility: some View {
        VStack(spacing: 14) {
            Image(systemName: model.accessibilityGranted ? "checkmark.circle.fill" : "accessibility")
                .font(.system(size: 44)).foregroundStyle(model.accessibilityGranted ? .green : .accentColor)
            Text("Allow Accessibility").font(.title3.weight(.semibold))
            Text("FolderHop needs it to see Save and Open windows and to move them to a folder. Turn FolderHop on in the list that opens.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            if !model.accessibilityGranted {
                Button("Open System Settings") { PermissionsManager.requestAccessibility() }
            }
        }
    }

    private var finder: some View {
        VStack(spacing: 14) {
            Image(systemName: model.finderAutomationGranted ? "checkmark.circle.fill" : "macwindow")
                .font(.system(size: 44)).foregroundStyle(model.finderAutomationGranted ? .green : .accentColor)
            Text("Allow FolderHop to read your Finder windows").font(.title3.weight(.semibold))
            Text("Only to know which folders they show.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            if PermissionsManager.finderAutomation == .denied {
                Text("It was refused. Turn FolderHop > Finder back on in System Settings > Privacy & Security > Automation.")
                    .multilineTextAlignment(.center).font(.callout)
                Button("Open System Settings") { PermissionsManager.openSettings("Privacy_Automation") }
            } else if !model.finderAutomationGranted {
                Button("Allow") { _ = FinderBridge.frontWindowFolder() }
            }
        }
    }

    private var tryIt: some View {
        VStack(spacing: 14) {
            Image(systemName: "hand.tap").font(.system(size: 44)).foregroundStyle(Color.accentColor)
            Text("Try it").font(.title3.weight(.semibold))
            Text("A Finder window and a Save window open. Click the Finder window, or press Control-G: the Save window jumps to its folder.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button("Open the Demo") { openDemo() }
            Toggle("Launch FolderHop at login", isOn: $launchAtLogin)
        }
    }

    private func next() {
        if page < 3 { page += 1; return }
        model.settings.launchAtLogin = launchAtLogin
        model.settings.onboardingDone = true
        model.allowOwnDialogs = false
        done()
    }

    private func openDemo() {
        NSWorkspace.shared.open(FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0])
        model.allowOwnDialogs = true
        Task {
            try? await Task.sleep(for: .milliseconds(800))
            NSApp.activate()
            let panel = NSSavePanel()
            panel.nameFieldStringValue = String(localized: "FolderHop demo.txt")
            panel.runModal() // nothing is written: the chosen location is ignored
            model.allowOwnDialogs = false
        }
    }
}
