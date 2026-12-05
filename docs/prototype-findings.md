# Step 2 prototype findings

## Detection (F1)
- Save/Open panels expose `AXIdentifier` `save-panel` / `open-panel` on the panel itself:
  an `AXWindow`/`AXDialog` for app-modal panels, an `AXSheet` for sheets. Both are the app's
  `AXFocusedWindow`, so a depth-3 search from it is enough.
- Useful identifiers inside: `saveAsNameTextField`, `where popup`, `NS_OPEN_SAVE_DISCLOSURE_TRIANGLE`,
  `ColumnView` (AXBrowser), `OKButton`, `CancelButton`, `NewFolderButton`.

## Jump (DialogNavigator)
- Cmd+Shift+G then setting `AXValue` of the new text field then Return works in a collapsed
  and an expanded panel; the file name is kept.

## (a) Reading the final folder (for F7)
- Expanded panel: items in the browser are `AXTextField`s carrying `AXURL` (full path).
  Current folder = parent of an item of the last column.
- Collapsed panel: only the folder *name* is exposed (`where popup` value), not the path.
- Empty folder (expanded) has no item to read either.
- => F7 uses AXURL when available, else the FSEvents fallback (file with the typed name
  created within 5 s).

## (b) Accessibility permission across rebuilds
- Ad hoc signing: the permission is lost at every rebuild (the code hash changes).
- Signing with a self-signed certificate ("FolderHop Self-Signed", kept outside the repo in
  `~/.folderhop-signing/`) gives a stable designated requirement
  (`identifier "com.neyroxwz.folderhop" and certificate leaf = H"…"`), so the permission
  survives rebuilds and, if releases use the same certificate, updates.
