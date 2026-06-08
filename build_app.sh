#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="AppBlocker"
BUNDLE_ID="com.kensuong.AppBlocker"
VERSION="1.0"
DEST_DIR="${1:-$HOME/Applications}"
APP_DIR="$DEST_DIR/$APP_NAME.app"

echo ">> Building release binary"
swift build -c release

echo ">> Creating $APP_DIR"
mkdir -p "$DEST_DIR"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp ".build/release/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"

cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>          <string>en</string>
    <key>CFBundleExecutable</key>                 <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>                 <string>$BUNDLE_ID</string>
    <key>CFBundleInfoDictionaryVersion</key>      <string>6.0</string>
    <key>CFBundleName</key>                       <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>                <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>                <string>APPL</string>
    <key>CFBundleShortVersionString</key>         <string>$VERSION</string>
    <key>CFBundleVersion</key>                    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>             <string>13.0</string>
    <key>LSUIElement</key>                        <true/>
    <key>NSHighResolutionCapable</key>            <true/>
    <key>NSSupportsAutomaticTermination</key>     <false/>
    <key>NSSupportsSuddenTermination</key>        <false/>
</dict>
</plist>
PLIST

echo ">> Ad-hoc code-signing"
codesign --force --deep --sign - "$APP_DIR"

echo ">> Done"
echo "   App: $APP_DIR"
echo "   Open it with: open '$APP_DIR'"