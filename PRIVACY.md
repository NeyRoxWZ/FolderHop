# Privacy

**No data ever leaves your Mac.**

## What FolderHop stores

Only in `~/Library/Application Support/FolderHop/` and in its preferences, on your Mac:

- `history.json` — paths of recently used folders, with a use count and a date.
- `favorites.json` — your favorite folders (macOS bookmarks, so they follow renames).
- `habits.json` — for each app (bundle identifier) and file extension, the last 5 folders used.
- `rules.json` — your per-app settings (exclusions, fallback mode).

That is: folder paths, app identifiers, file extensions and dates. **Never file contents, never file lists, never keystrokes.** "Clear History and Memory" in Settings > Privacy deletes the history and the habits.

## What FolderHop reads

- **Accessibility**: the Save / Open window of the app in front (to detect it and move it to a folder, and to read the file name you typed when you save).
- **Finder automation**: the folder shown by your Finder windows and their position.
- **File system events**, for 5 seconds after a Save window closes: the *name* of newly created files, to find the folder you saved to.
- **Full Disk Access** (optional, only if you click "Import Finder Sidebar"): your Finder sidebar favorites.

## Network

The only connection is the update check (Sparkle): once a day, FolderHop downloads
`https://raw.githubusercontent.com/NeyRoxWZ/FolderHop/main/appcast.xml`. It sends nothing about you beyond what any web request contains (IP address, app version). Turn it off in Settings > General.

No analytics, no crash reporting, no account.
