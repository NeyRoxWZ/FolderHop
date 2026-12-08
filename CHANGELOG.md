# Changelog

## [Unreleased]

### Changed
- Unified the website layout, custom language switch, download instructions and FAQ with the other NeyRox projects.

### Fixed
- The website opens in English by default, remembers the selected language and fades the wordmark above the footer links.

### Changed
- Aligned the website and README with the other NeyRox desktop projects and added an interactive footer wordmark.

## [0.1.6] - 2026-12-05

### Fixed
- Side panel and layers react faster: the dialog is looked at again several times while macOS animates it, instead of waiting for the next 0.5 s check.
- A closing dialog could be seen for a split second as a new Open dialog (layers flickering).

## [0.1.5] - 2026-12-05

### Fixed
- Updates found by the daily check now really appear in front: FolderHop shows them itself (Sparkle's pattern for apps without a Dock icon). 0.1.3's fix was not enough in release builds.

## [0.1.4] - 2026-12-05

### Fixed
- "Settings…" in the menu opened nothing: the window now opens and comes to the front.
- Side panel: no more empty band at the top (borderless panel), tighter spacing; it appears as soon as the dialog opens (Finder windows are filled in right after) and disappears as soon as the dialog closes.

### Added
- Nicer Dock icons in the website demo; GIF rebuilt.
- Demo GIF in the README (`docs/demo.gif`, rebuilt from the website demo by `scripts/make-demo-gif.sh`).

## [0.1.3] - 2026-12-05

### Fixed
- Updates found by the daily check were not shown: FolderHop has no Dock icon, so Sparkle's window stayed hidden. FolderHop now comes forward to show it (Sparkle gentle reminders).

## [0.1.2] - 2026-12-05

### Changed
- The menu bar icon is now FolderHop's logo (a template image that follows light and dark menu bars; still orange when a permission is missing, dimmed while paused). The plain folder and the arrow stay available in Settings > General.
- The welcome assistant shows the app icon.

## [0.1.1] - 2026-12-05

### Changed
- First update published through Sparkle, to check the 0.1.0 → 0.1.1 update path end to end. No functional change.

## [0.1.0] - 2026-12-05

### Fixed
- Finder window list was always empty (a filtered AppleScript reference cannot become an alias): overlays and the side panel's Finder group now work.
- Overlays now follow folder changes inside a Finder window (checked every 2 s, redrawn only on change).

### Added
- Accessibility permission requested at launch; debug log `~/Library/Logs/FolderHop/debug.log` (Debug builds only).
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
- F5 `HistoryStore`: recent folders ranked by frecency, duplicates merged, 50 kept / 10 shown, system and hidden folders ignored, missing folders purged at launch; fed by jumps and Finder windows (sampled every 30 s and when a dialog opens). Ctrl+G falls back to the last Finder folder.
- F6 `FavoritesStore`: favorites stored as bookmarks (follow renames/moves), reorder, Finder sidebar import helper; "Pin Current Finder Folder" menu item.
- Recents / Favorites menus; grouped atomic JSON writes (`JSONStorage`).
- F4 `SidePanelController`: floating panel beside the dialog (right, else left, else over its bottom-right corner) with Finder windows, suggested, recents (5) and favorites; rows 1–9 on Ctrl+1…9; right-click "Pin to Favorites"; follows the dialog and disappears with it; empty-state hint.
- F7 `HabitEngine`: learns per app + file extension (Save) and per app (Open); a folder is "usual" after 2 of the last 5 uses and a new one takes over after 2 uses; suggestion at the top of the side panel ("Usual"); automatic jump for Save dialogs opening in a generic folder (cancelled if the name changes within 300 ms). The final folder comes from the app's new document window (AXDocument) or, failing that, the file with the typed name created in the next 5 s (FSEvents, names only). Feeds the history.
- F8 `FallbackService`: in apps with non-standard dialogs (Blender, GIMP, LibreOffice by default, or "Use Fallback in [app]"), Ctrl+G copies the folder path and shows "Path copied"; optional per-app "Type the Path" mode (pastes, presses Return, restores the clipboard); used too when a standard jump fails; "Report an Unsupported App…" opens a prefilled GitHub issue.
- F9 `AppRules`: per-app exclusion ("Disable in [app]"): no layer, panel, auto jump or shortcut there.
- Step 8: `Settings` (UserDefaults) and a Settings window with 5 tabs (General, Jump, Favorites, Apps, Privacy); configurable shortcuts through KeyboardShortcuts 3.1 (Ctrl+G jump, Ctrl+Shift+G panel, optional shortcut per favorite); side panel mode (automatic / on shortcut / never) and recents count; launch at login (`SMAppService`); pause; menu bar icon choice, orange when a permission is missing, "Permission Missing — Fix…"; 4-screen first-run assistant with a guided demo; full menu (Settings…, Report a Problem…, About); English + French (`Localizable.xcstrings`, `InfoPlist.xcstrings`).
- Step 9: Sparkle 2.10 updates (EdDSA-signed, daily check, can be turned off, "Check for Updates…" menu item; the only network access); GitHub Actions release workflow on `vX.Y.Z` tags (tests, universal build signed with the project certificate, zip + dmg, GitHub Release, appcast.xml); notarization script kept disabled for option B; Homebrew cask in `Casks/` of this repository (no separate tap), updated by the release workflow.
- Website (`site/`, GitHub Pages): pastel design (chosen among five directions, see `docs/design/moodboard.md`), bento feature cards, guided demo with real Dock icons; interactive pretend-Mac demo (drag windows, ⌘S, click a Finder window, ⌃G, memory), scroll-driven demo on phones, English/French.
- App icon.
- Unit tests (Swift Testing): `HistoryStore`, `FavoritesStore`, `PathFormatter`, `HabitEngine` (incl. the spec's PDF/image acceptance case), `AppRules`.
