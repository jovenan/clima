#!/bin/sh
# Builds the menu bar app and assembles Clima.app.
# Usage: scripts/build_app.sh [destination-folder]   (default: ~/Applications)
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-$HOME/Applications}"
APP="$DEST/Clima.app"

echo "→ Building the app (swift build -c release)..."
# Output is shown only if the build fails (with Command Line Tools, SwiftPM warns about XCTest for no reason)
if ! output="$(swift build -c release --package-path "$ROOT/app" --product Clima 2>&1)"; then
  echo "$output" >&2
  exit 1
fi

# Assembled apart and swapped in: macOS kills a signed binary that was overwritten in place
mkdir -p "$DEST"
STAGE="$(mktemp -d "$DEST/.Clima.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/Clima.app/Contents/MacOS"
cp "$ROOT/app/.build/release/Clima" "$STAGE/Clima.app/Contents/MacOS/Clima"
cp "$ROOT/app/Support/Info.plist" "$STAGE/Clima.app/Contents/Info.plist"
codesign --force --sign - "$STAGE/Clima.app" 2>/dev/null  # local (ad-hoc) signature
rm -rf "$APP"
mv "$STAGE/Clima.app" "$APP"
echo "✓ $APP"
