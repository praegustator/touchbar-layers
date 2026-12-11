#!/bin/bash
# Сборка TouchBarLayers.app в build/. Только swiftc из Xcode, без зависимостей.
# Универсальный бинарник: работает на Apple Silicon и на Intel.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/build/TouchBarLayers.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$ROOT/app/Info.plist" "$APP/Contents/Info.plist"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
swiftc -O -target arm64-apple-macos15.0 "$ROOT"/app/Sources/*.swift -o "$TMP/arm64"
swiftc -O -target x86_64-apple-macos15.0 "$ROOT"/app/Sources/*.swift -o "$TMP/x86_64"
lipo -create -output "$APP/Contents/MacOS/TouchBarLayers" "$TMP/arm64" "$TMP/x86_64"

codesign --force --sign - "$APP" >/dev/null
echo "$APP"
