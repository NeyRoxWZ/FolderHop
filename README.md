# FolderHop

Free, open-source (MIT) menu bar app for macOS 14+ that makes any Save or Open dialog jump to the right folder.

**Status:** early development, not usable yet.

## Build

Open `FolderHop.xcodeproj` in Xcode and run the `FolderHop` scheme.
`FolderHopTestHost` is an internal app that opens standard Save / Open panels for testing.

The project signs with a local certificate named `FolderHop Self-Signed` (keeps the macOS Accessibility permission across rebuilds). Without it, build with `CODE_SIGN_IDENTITY=-` (ad hoc): you will have to re-allow Accessibility after each build.

## License

MIT — see [LICENSE](LICENSE).
