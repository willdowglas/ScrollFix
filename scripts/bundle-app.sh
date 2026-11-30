#!/usr/bin/env bash
# Assembles a signed ScrollFix.app from a SwiftPM-built executable.
#
# Usage: scripts/bundle-app.sh <executable> <output.app>
#
# Environment:
#   VERSION        CFBundleShortVersionString (default: contents of VERSION)
#   BUILD_NUMBER   CFBundleVersion (default: 1)
#   BUNDLE_ID      CFBundleIdentifier (default: value in App/Info.plist)
#   SIGN_IDENTITY  codesign identity; "-" signs ad hoc (default: -)
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "usage: $0 <executable> <output.app>" >&2
    exit 64
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
executable="$1"
app="$2"
version="${VERSION:-$(cat "$root/VERSION")}"
build_number="${BUILD_NUMBER:-1}"
sign_identity="${SIGN_IDENTITY:--}"
name="$(basename "$app" .app)"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

cp "$executable" "$app/Contents/MacOS/$name"
cp "$root/App/Info.plist" "$app/Contents/Info.plist"
cp "$root/App/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns"
printf 'APPL????' > "$app/Contents/PkgInfo"

plist="$app/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$version" "$plist"
plutil -replace CFBundleVersion -string "$build_number" "$plist"
if [[ -n "${BUNDLE_ID:-}" ]]; then
    plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$plist"
fi

sign_flags=(--force --options runtime --sign "$sign_identity")
if [[ "$sign_identity" != "-" ]]; then
    # A secure timestamp is required for notarization.
    sign_flags+=(--timestamp)
fi
codesign "${sign_flags[@]}" "$app"
codesign --verify --strict "$app"

echo "Built $app ($version, build $build_number, signed with '$sign_identity')"
