#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
if [[ "${PHOTOS_SORT_BUILD_LOCK_HELD:-0}" != "1" ]]; then
    exec /usr/bin/python3 "$ROOT_DIR/scripts/with_build_lock.py" "$ROOT_DIR/scripts/bump_build_number.sh" "$@"
fi
if [[ "$#" -gt 0 ]]; then
    echo "Usage: $0" >&2
    exit 2
fi

CURRENT_BUILD="$(cat BUILD_NUMBER)"
if ! [[ "$CURRENT_BUILD" =~ ^[0-9]+$ ]]; then
    echo "BUILD_NUMBER must be numeric; got: $CURRENT_BUILD" >&2
    exit 1
fi
NEXT_BUILD="$((CURRENT_BUILD + 1))"
BUILD_NUMBER_TMP="$(mktemp "$ROOT_DIR/.BUILD_NUMBER.XXXXXX")"
trap 'rm -f "$BUILD_NUMBER_TMP"' EXIT
printf '%s\n' "$NEXT_BUILD" > "$BUILD_NUMBER_TMP"
mv "$BUILD_NUMBER_TMP" BUILD_NUMBER
./scripts/prepare_version_metadata.sh
echo "BUILD_NUMBER: $CURRENT_BUILD -> $NEXT_BUILD"
