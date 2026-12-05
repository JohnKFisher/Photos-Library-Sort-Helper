#!/usr/bin/python3
"""Serialize local test and artifact builds that share version metadata."""

from __future__ import annotations

import fcntl
import os
import pathlib
import subprocess
import sys


def git_directory(root: pathlib.Path) -> pathlib.Path:
    git_entry = root / ".git"
    if git_entry.is_dir():
        return git_entry
    if git_entry.is_file():
        marker = git_entry.read_text(encoding="utf-8").strip()
        if marker.startswith("gitdir: "):
            target = pathlib.Path(marker[len("gitdir: "):])
            if not target.is_absolute():
                target = root / target
            return target.resolve()
    raise SystemExit(f"Cannot locate the Git metadata directory for {root}.")


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: with_build_lock.py COMMAND [ARG ...]", file=sys.stderr)
        return 2
    root = pathlib.Path(__file__).resolve().parent.parent
    lock_path = git_directory(root) / "photos-sort-build.lock"
    descriptor = os.open(lock_path, os.O_CREAT | os.O_RDWR, 0o600)
    try:
        os.fchmod(descriptor, 0o600)
        fcntl.flock(descriptor, fcntl.LOCK_EX)
        environment = os.environ.copy()
        environment["PHOTOS_SORT_BUILD_LOCK_HELD"] = "1"
        command = sys.argv[1:]
        if not os.path.isabs(command[0]):
            command[0] = str((root / command[0]).resolve())
        return subprocess.run(command, cwd=root, env=environment, check=False).returncode
    finally:
        os.close(descriptor)


if __name__ == "__main__":
    raise SystemExit(main())
