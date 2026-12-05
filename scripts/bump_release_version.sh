#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
if [[ "${PHOTOS_SORT_BUILD_LOCK_HELD:-0}" != "1" ]]; then
    exec /usr/bin/python3 "$ROOT_DIR/scripts/with_build_lock.py" "$ROOT_DIR/scripts/bump_release_version.sh" "$@"
fi
if [[ "$#" -gt 0 ]]; then
    echo "Usage: $0" >&2
    exit 2
fi

MARKETING_VERSION="$(cat VERSION)"
BUILD_NUMBER="$(cat BUILD_NUMBER)"

IFS='.' read -r MAJOR MINOR PATCH <<<"$MARKETING_VERSION"
if [[ -z "${MAJOR:-}" || -z "${MINOR:-}" || -z "${PATCH:-}" ]]; then
    echo "Expected CFBundleShortVersionString in MAJOR.MINOR.PATCH form, got: $MARKETING_VERSION" >&2
    exit 1
fi

if ! [[ "$MAJOR" =~ ^[0-9]+$ && "$MINOR" =~ ^[0-9]+$ && "$PATCH" =~ ^[0-9]+$ && "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
    echo "Version and build must be numeric. Got version=$MARKETING_VERSION build=$BUILD_NUMBER" >&2
    exit 1
fi

NEXT_VERSION="${MAJOR}.${MINOR}.$((PATCH + 1))"
NEXT_BUILD="$((BUILD_NUMBER + 1))"
ALLOCATION_ID="$(/usr/bin/uuidgen | tr '[:upper:]' '[:lower:]')"

printf '%s\n' "$NEXT_VERSION" > VERSION
printf '%s\n' "$NEXT_BUILD" > BUILD_NUMBER
./scripts/prepare_version_metadata.sh
/usr/bin/python3 - "$ROOT_DIR/RELEASE_ALLOCATION.json" "$NEXT_VERSION" "$NEXT_BUILD" "$ALLOCATION_ID" <<'PY'
import json
import os
import pathlib
import sys
import tempfile

path = pathlib.Path(sys.argv[1])
payload = {
    "schema_version": 1,
    "allocation_id": sys.argv[4],
    "version": sys.argv[2],
    "build_number": sys.argv[3],
}
descriptor, name = tempfile.mkstemp(prefix=".release-allocation-", dir=path.parent)
try:
    with os.fdopen(descriptor, "w", encoding="utf-8") as output:
        json.dump(payload, output, indent=2)
        output.write("\n")
        output.flush()
        os.fsync(output.fileno())
    os.chmod(name, 0o644)
    os.replace(name, path)
finally:
    if os.path.exists(name):
        os.unlink(name)
PY

echo "Updated root version authority."
echo "Previous version: $MARKETING_VERSION ($BUILD_NUMBER)"
echo "Next version: $NEXT_VERSION ($NEXT_BUILD)"
echo "Release allocation ID: $ALLOCATION_ID"
