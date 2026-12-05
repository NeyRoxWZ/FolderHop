# Changelog

## [Unreleased]

### Added
- Xcode project skeleton: menu bar app (no Dock icon), macOS 14+, Hardened Runtime, no sandbox.
- Menu bar icon with a Quit item.
- Internal `FolderHopTestHost` app that opens Save / Open panels (window and sheet).
- MIT license, minimal README.
- Step 2 prototype: `PermissionsManager` (Accessibility, Finder automation), `DialogDetector` (F1),
  `FinderBridge` (front Finder window folder), `DialogNavigator` (Go to Folder jump, file name kept),
  Ctrl+G active only while a dialog is shown.
- Signing with a stable self-signed certificate so the Accessibility permission survives rebuilds.
- `docs/prototype-findings.md`.
- F2 `OverlayController`: tinted clickable layer on each visible Finder window (hover highlight, folder name), click on empty desktop jumps to Desktop; layers follow window moves and disappear with the dialog.
