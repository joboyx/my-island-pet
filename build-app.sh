#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "Building My Island..."
swift build -c release 2>&1

APP_DIR="dist/My Island.app/Contents"
rm -rf dist
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

cp .build/release/MyIsland "$APP_DIR/MacOS/MyIsland"
cp MyIsland/Info.plist "$APP_DIR/Info.plist"

# SPM resource bundle (sprites, etc.)
BUNDLE="$(find .build -type d -name 'MyIsland_MyIsland.bundle' | head -n 1)"
if [[ -n "$BUNDLE" ]]; then
  cp -R "$BUNDLE" "$APP_DIR/Resources/"
  echo "Bundled resources from $BUNDLE"
else
  echo "WARNING: MyIsland_MyIsland.bundle not found — sprites may be missing"
fi

echo ""
echo "My Island.app built successfully!"
echo "Location: dist/My Island.app"
echo "To run:   open \"dist/My Island.app\""
