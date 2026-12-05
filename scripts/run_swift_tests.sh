#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
if [[ "${PHOTOS_SORT_BUILD_LOCK_HELD:-0}" != "1" ]]; then
    exec /usr/bin/python3 "$ROOT_DIR/scripts/with_build_lock.py" "$ROOT_DIR/scripts/run_swift_tests.sh" "$@"
fi
./scripts/prepare_version_metadata.sh mac-only
/usr/bin/python3 -B scripts/tests/test_build_numbering.py
swift test "$@"
