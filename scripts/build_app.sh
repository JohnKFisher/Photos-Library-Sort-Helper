#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [[ "${PHOTOS_SORT_BUILD_LOCK_HELD:-0}" != "1" ]]; then
    exec /usr/bin/python3 "$ROOT_DIR/scripts/with_build_lock.py" "$ROOT_DIR/scripts/build_app.sh" "$@"
fi

INFO_PLIST_PATH="${INFO_PLIST_PATH:-$ROOT_DIR/Resources/Info.plist}"
ENTITLEMENTS_PATH="${ENTITLEMENTS_PATH:-$ROOT_DIR/Resources/PhotosLibrarySortHelper.entitlements}"
if [[ -n "${BUILD_NUMBER_PREALLOCATED:-}" ]]; then
    CURRENT_BUILD="$(cat "$ROOT_DIR/BUILD_NUMBER")"
    if [[ "$BUILD_NUMBER_PREALLOCATED" != "$CURRENT_BUILD" ]]; then
        echo "BUILD_NUMBER_PREALLOCATED=$BUILD_NUMBER_PREALLOCATED does not match BUILD_NUMBER=$CURRENT_BUILD." >&2
        exit 2
    fi
    INFO_PLIST_PATH="$INFO_PLIST_PATH" "$ROOT_DIR/scripts/prepare_version_metadata.sh" mac-only
else
    INFO_PLIST_PATH="$INFO_PLIST_PATH" "$ROOT_DIR/scripts/bump_build_number.sh"
fi
BUILD_INFO_PLIST_PATH="$ROOT_DIR/.build/BuildInfo.plist"
DISPLAY_NAME="$(
    /usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' "$INFO_PLIST_PATH"
)"
EXECUTABLE_NAME="$(
    /usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$INFO_PLIST_PATH"
)"
APP_NAME="${APP_NAME:-$DISPLAY_NAME.app}"
APP_DIR="${APP_DIR:-$ROOT_DIR/dist/$APP_NAME}"
APP_NAME="$(basename "$APP_DIR")"
DMG_PATH="${DMG_PATH:-$ROOT_DIR/dist/PhotosLibrarySortHelper-macos-universal.dmg}"
CODESIGN_IDENTITY="${CODESIGN_IDENTITY:--}"
MARKETING_VERSION="$(cat "$ROOT_DIR/VERSION")"
BUILD_NUMBER="$(cat "$ROOT_DIR/BUILD_NUMBER")"
MIN_SYSTEM_VERSION="$(
    /usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$INFO_PLIST_PATH"
)"
ARM_TRIPLE="${ARM_TRIPLE:-arm64-apple-macosx$MIN_SYSTEM_VERSION}"
X86_TRIPLE="${X86_TRIPLE:-x86_64-apple-macosx$MIN_SYSTEM_VERSION}"
echo "Preparing $APP_NAME version $MARKETING_VERSION build $BUILD_NUMBER for macOS $MIN_SYSTEM_VERSION..."

echo "Building release binaries..."
# The default "swiftbuild" build system (current Xcode toolchains) puts every
# --triple build under the same .build/out/Products/Release directory, so the
# arm64 and x86_64 binaries collide before lipo can combine them. --build-system
# native restores the classic per-triple .build/<triple>/release layout this
# script relies on.
BUILD_SYSTEM_FLAG="${BUILD_SYSTEM_FLAG:---build-system native}"
swift build -c release --triple "$ARM_TRIPLE" $BUILD_SYSTEM_FLAG >/dev/null
swift build -c release --triple "$X86_TRIPLE" $BUILD_SYSTEM_FLAG >/dev/null

ARM_BIN_DIR="$(swift build -c release --triple "$ARM_TRIPLE" $BUILD_SYSTEM_FLAG --show-bin-path)"
X86_BIN_DIR="$(swift build -c release --triple "$X86_TRIPLE" $BUILD_SYSTEM_FLAG --show-bin-path)"
ARM_EXECUTABLE_PATH="$ARM_BIN_DIR/$EXECUTABLE_NAME"
X86_EXECUTABLE_PATH="$X86_BIN_DIR/$EXECUTABLE_NAME"
RESOURCE_BUNDLE_PATH="$ARM_BIN_DIR/${EXECUTABLE_NAME}_${EXECUTABLE_NAME}.bundle"
ICONSET_SOURCE_DIR="$ROOT_DIR/Sources/PhotoSortHelper/Assets.xcassets/AppIcon.appiconset"
ICONSET_TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/photosort-icon.XXXXXX")"
ICONSET_TMP_DIR="$ICONSET_TMP_ROOT/AppIcon.iconset"

cleanup() {
    rm -rf "$ICONSET_TMP_ROOT"
}
trap cleanup EXIT

if [[ ! -f "$ARM_EXECUTABLE_PATH" ]]; then
    echo "Missing arm64 executable at: $ARM_EXECUTABLE_PATH" >&2
    exit 1
fi

if [[ ! -f "$X86_EXECUTABLE_PATH" ]]; then
    echo "Missing x86_64 executable at: $X86_EXECUTABLE_PATH" >&2
    exit 1
fi

if [[ ! -d "$RESOURCE_BUNDLE_PATH" ]]; then
    echo "Missing resource bundle at: $RESOURCE_BUNDLE_PATH" >&2
    exit 1
fi

if [[ ! -d "$ICONSET_SOURCE_DIR" ]]; then
    echo "Missing app icon source set at: $ICONSET_SOURCE_DIR" >&2
    exit 1
fi

if [[ ! -f "$ENTITLEMENTS_PATH" ]]; then
    echo "Missing entitlements file at: $ENTITLEMENTS_PATH" >&2
    exit 1
fi

echo "Creating app bundle at: $APP_DIR"
mkdir -p "$(dirname "$APP_DIR")"
rm -rf "$APP_DIR"
if [[ "${SKIP_DMG:-0}" != "1" ]]; then rm -f "$DMG_PATH"; fi
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

lipo -create "$ARM_EXECUTABLE_PATH" "$X86_EXECUTABLE_PATH" -output "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME"
cp "$BUILD_INFO_PLIST_PATH" "$APP_DIR/Contents/Info.plist"
cp -R "$RESOURCE_BUNDLE_PATH" "$APP_DIR/Contents/Resources/"
if [[ -n "${SIDELARK_BUILD_EVIDENCE_FILE:-}" ]]; then
    if [[ ! -f "$SIDELARK_BUILD_EVIDENCE_FILE" ]]; then
        echo "Missing Public build evidence: $SIDELARK_BUILD_EVIDENCE_FILE" >&2
        exit 1
    fi
    cp "$SIDELARK_BUILD_EVIDENCE_FILE" "$APP_DIR/Contents/Resources/SidelarkBuildEvidence.json"
fi
chmod +x "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME"

echo "Generating AppIcon.icns..."
mkdir -p "$ICONSET_TMP_DIR"
cp "$ICONSET_SOURCE_DIR"/icon_*.png "$ICONSET_TMP_DIR/"
iconutil -c icns "$ICONSET_TMP_DIR" -o "$APP_DIR/Contents/Resources/AppIcon.icns"

echo "Removing extended attributes from app bundle..."
xattr -cr "$APP_DIR"

echo "Code-signing app bundle..."
if [[ "$CODESIGN_IDENTITY" == "-" ]]; then
    codesign --force --deep --sign - --entitlements "$ENTITLEMENTS_PATH" "$APP_DIR"
else
    codesign --force --deep --options runtime --timestamp --sign "$CODESIGN_IDENTITY" --entitlements "$ENTITLEMENTS_PATH" "$APP_DIR"
fi

echo "Verifying app signature..."
codesign --verify --deep --strict --verbose=2 "$APP_DIR"
APP_ENTITLEMENTS_TMP="$(mktemp "${TMPDIR:-/tmp}/photosort-app-entitlements.XXXXXX.plist")"
codesign -d --entitlements :- "$APP_DIR" > "$APP_ENTITLEMENTS_TMP"
if [[ "$(
    /usr/libexec/PlistBuddy -c 'Print :com.apple.security.personal-information.photos-library' "$APP_ENTITLEMENTS_TMP"
)" != "true" ]]; then
    echo "Signed app is missing the Photos Library entitlement." >&2
    exit 1
fi
rm -f "$APP_ENTITLEMENTS_TMP"

if [[ "${SKIP_DMG:-0}" != "1" ]]; then
    echo "Creating DMG at: $DMG_PATH"
    hdiutil create \
        -volname "$DISPLAY_NAME" \
        -srcfolder "$APP_DIR" \
        -ov -format UDZO \
        "$DMG_PATH" >/dev/null

    if [[ "$CODESIGN_IDENTITY" != "-" ]]; then
        echo "Code-signing DMG..."
        codesign --force --timestamp --sign "$CODESIGN_IDENTITY" "$DMG_PATH"

        echo "Verifying DMG signature..."
        codesign --verify --strict --verbose=2 "$DMG_PATH"
    fi
fi

echo "Done."
echo "App: $APP_DIR"
if [[ "${SKIP_DMG:-0}" != "1" ]]; then echo "DMG: $DMG_PATH"; fi
echo "Version: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP_DIR/Contents/Info.plist")"
echo "Build: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP_DIR/Contents/Info.plist")"
