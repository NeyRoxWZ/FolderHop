<div align="center">
  <img src="FolderHop/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="100" alt="FolderHop">
  <h1>FolderHop</h1>
  <p>Jump straight to the right folder from a macOS Save or Open dialog.</p>
  <p><a href="https://github.com/NeyRoxWZ/FolderHop/releases/latest"><strong>Download</strong></a> · <a href="https://neyroxwz.github.io/FolderHop/">Website and demo</a> · <a href="https://github.com/NeyRoxWZ/FolderHop">Source code</a> · <a href="README.fr.md">Français</a></p>
  <p>Free and open source · macOS 14+ · MIT</p>
  <a href="https://neyroxwz.github.io/FolderHop/"><img src="docs/demo.gif" width="920" alt="Click a Finder window to change the destination of a Save dialog"></a>
</div>

## What it does

- **Click a Finder window** while a Save / Open dialog is open: the dialog jumps to that folder.
- **Control-G** jumps to the front Finder window (only while a dialog is shown, so other apps keep Control-G).
- **Side panel** next to the dialog: Finder windows, the suggested folder, recent folders, favorites. Control-1…9 picks a row.
- **Automatic memory**: FolderHop learns, per app *and* per file type, where you usually save. After two PDFs saved to the same folder from the same app, the next Save dialog opens there directly.
- **Fallback** for apps with their own dialogs (Blender, GIMP…): Control-G copies the folder path.
- **Favorites** with optional global shortcuts, **recent folders**, **per-app exclusions**.

Works automatically in every app that uses the standard macOS Save / Open window (native apps, Microsoft Office, browsers, Electron apps…). No list of apps to maintain.

<a id="install"></a>

## Installation

1. Download `FolderHop-x.y.z.dmg` from [Releases](https://github.com/NeyRoxWZ/FolderHop/releases) and drag FolderHop to Applications.
2. **First launch:** FolderHop is not notarized by Apple (that costs 99 $/year). macOS will say it cannot check it. Open **System Settings > Privacy & Security**, scroll down and click **Open Anyway** next to FolderHop. You only do this once.
3. Follow the welcome assistant: allow **Accessibility** and **Finder automation**.

With Homebrew:

```bash
brew tap neyroxwz/folderhop https://github.com/NeyRoxWZ/FolderHop
brew install --cask neyroxwz/folderhop/folderhop
```

Updates are automatic (Sparkle, signed). The Accessibility permission survives updates: every release is signed with the same certificate.

## Privacy

FolderHop never reads file contents, never records keystrokes and never connects to the internet except to check for updates (once a day, can be turned off). See [PRIVACY.md](PRIVACY.md).

## Supported apps

| Kind | Examples | Support |
| --- | --- | --- |
| Native Mac apps | TextEdit, Pages, Keynote, Preview, Xcode | Automatic |
| Suites | Microsoft Office, Photoshop, Affinity, Figma | Automatic (Adobe: to be confirmed) |
| Browsers | Safari, Chrome, Firefox, Arc | Automatic |
| Electron | Slack, Discord, VS Code, Notion | Automatic |
| Own dialogs | Blender, GIMP, some Java/Qt apps, LibreOffice | Fallback (Control-G copies the path) |

The list is being confirmed by testing. An app does not work? Use **Report an Unsupported App…** in the menu.

## Build from source

Open `FolderHop.xcodeproj` in Xcode 26+ and run the `FolderHop` scheme. `FolderHopTestHost` is an internal app that opens standard Save / Open panels for testing. Unit tests: `xcodebuild test -scheme FolderHop`.

The project signs with a local certificate named `FolderHop Self-Signed` (keeps the macOS Accessibility permission across rebuilds). Without it, build with `CODE_SIGN_IDENTITY=-` (ad hoc): you will have to re-allow Accessibility after each build.

## Distribution

Releases are built by GitHub Actions when a `vX.Y.Z` tag is pushed (`.github/workflows/release.yml`): tests, universal build, zip + dmg, GitHub Release, `appcast.xml` for Sparkle. Notarization (Developer ID) is prepared in `scripts/notarize.sh` but disabled.

## Other projects

[MacTendly](https://github.com/NeyRoxWZ/MacTendly) · [Traverse](https://github.com/NeyRoxWZ/traverse)

## License

MIT — see [LICENSE](LICENSE). Dependencies: [Sparkle](https://sparkle-project.org) (MIT), [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) (MIT).
