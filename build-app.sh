#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "Building my-island-pet..."
swift build -c release 2>&1

APP_DIR="dist/my-island-pet.app/Contents"
rm -rf dist
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

cp .build/release/MyIslandPet "$APP_DIR/MacOS/MyIslandPet"
cp MyIslandPet/Info.plist "$APP_DIR/Info.plist"

# SPM resource bundle (sprites, etc.)
BUNDLE="$(find .build -type d -name 'MyIslandPet_MyIslandPet.bundle' | head -n 1)"
if [[ -n "$BUNDLE" ]]; then
  cp -R "$BUNDLE" "$APP_DIR/Resources/"
  echo "Bundled resources from $BUNDLE"
else
  echo "WARNING: MyIslandPet_MyIslandPet.bundle not found — sprites may be missing"
fi

echo ""
echo "my-island-pet.app built successfully!"
echo "Location: dist/my-island-pet.app"
echo "To run:   open \"dist/my-island-pet.app\""
