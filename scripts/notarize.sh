#!/bin/bash
# Option B (Apple Developer Program, 99 $/year) — DISABLED until a Developer ID exists.
# Usage once enabled: DEVELOPER_ID="Developer ID Application: …" APPLE_ID=… TEAM_ID=… \
#   APP_PASSWORD=… scripts/notarize.sh path/to/FolderHop.app
# Then: remove com.apple.security.cs.disable-library-validation from Config/FolderHop.entitlements
# and set CODE_SIGN_IDENTITY to the Developer ID in the project.
set -euo pipefail
if [ -z "${DEVELOPER_ID:-}" ]; then
  echo "Notarization is disabled (no DEVELOPER_ID). See README > Distribution." >&2
  exit 0
fi
APP="$1"
codesign --force --deep --options runtime --timestamp --sign "$DEVELOPER_ID" \
  --entitlements Config/FolderHop.entitlements "$APP"
ditto -c -k --keepParent "$APP" "$RUNNER_TEMP/notarize.zip"
xcrun notarytool submit "$RUNNER_TEMP/notarize.zip" --apple-id "$APPLE_ID" --team-id "$TEAM_ID" \
  --password "$APP_PASSWORD" --wait
xcrun stapler staple "$APP"
