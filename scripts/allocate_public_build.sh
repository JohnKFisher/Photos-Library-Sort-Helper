#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
if [[ "${PHOTOS_SORT_BUILD_LOCK_HELD:-0}" != "1" ]]; then
    exec /usr/bin/python3 "$ROOT_DIR/scripts/with_build_lock.py" "$ROOT_DIR/scripts/allocate_public_build.sh" "$@"
fi
if [[ "$#" -gt 0 ]]; then
    echo "Usage: $0" >&2
    exit 2
fi
if [[ "$(git branch --show-current)" != "main" ]]; then
    echo "Public build allocation requires main." >&2
    exit 1
fi
if [[ -n "$(git status --porcelain=v1 --untracked-files=all)" ]]; then
    echo "Commit or resolve all existing changes before allocating a Public build." >&2
    exit 1
fi

MARKETING_VERSION="$(cat VERSION)"
CURRENT_BUILD="$(cat BUILD_NUMBER)"
if ! [[ "$MARKETING_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$CURRENT_BUILD" =~ ^[0-9]+$ ]]; then
    echo "Invalid VERSION or BUILD_NUMBER." >&2
    exit 1
fi
if (( CURRENT_BUILD < 105 )); then
    echo "Reconcile all consumed builds through 105 before allocating a Public build." >&2
    exit 1
fi

./scripts/bump_build_number.sh
ALLOCATED_BUILD="$(cat BUILD_NUMBER)"
ALLOCATION_ID="$(/usr/bin/uuidgen | tr '[:upper:]' '[:lower:]')"
/usr/bin/python3 - "$ROOT_DIR/PUBLIC_BUILD_ALLOCATION.json" "$MARKETING_VERSION" "$ALLOCATED_BUILD" "$ALLOCATION_ID" <<'PY'
import json
import os
import pathlib
import sys
import tempfile

path = pathlib.Path(sys.argv[1])
payload = {
    "schema_version": 1,
    "allocation_id": sys.argv[4],
    "project": "photos-sort",
    "category": "Public",
    "bundle_identifier": "com.sidelarklabs.photoslibrarysorthelper",
    "marketing_version": sys.argv[2],
    "build_number": sys.argv[3],
}
descriptor, name = tempfile.mkstemp(prefix=".public-allocation-", dir=path.parent)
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

echo "Allocated Photos Library Sort Helper Public $MARKETING_VERSION ($ALLOCATED_BUILD)."
echo "Allocation ID: $ALLOCATION_ID"
echo "Review and commit BUILD_NUMBER, iOSApp/BuildVersion.xcconfig, and PUBLIC_BUILD_ALLOCATION.json before building."
