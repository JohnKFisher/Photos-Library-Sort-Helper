#!/usr/bin/python3
"""Package the finalized universal Public app at the root of an unsigned UDZO image."""

from __future__ import annotations

import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import uuid


def run(args: list[str], *, capture: bool = False) -> str:
    result = subprocess.run(
        args,
        check=True,
        text=True,
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.STDOUT if capture else None,
    )
    return result.stdout.strip() if capture else ""


def write_json(path: pathlib.Path, payload: dict[str, object]) -> None:
    temporary = path.with_name(f".{path.name}.{os.getpid()}.tmp")
    try:
        temporary.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        os.chmod(temporary, 0o600)
        os.replace(temporary, path)
    finally:
        if temporary.exists():
            temporary.unlink()


def main() -> int:
    if len(sys.argv) != 2 or sys.argv[1] in ("-h", "--help"):
        print("Usage: /usr/bin/python3 scripts/package_public_dmg.py CANDIDATE_DIRECTORY")
        return 0 if len(sys.argv) == 2 else 2
    output_root = pathlib.Path(sys.argv[1]).expanduser().resolve(strict=True)
    record_path = output_root / "Evidence/build-record.json"
    record = json.loads(record_path.read_text(encoding="utf-8"))
    version = str(record["marketing_version"])
    build = str(record["build_number"])
    app = output_root / "Final" / "Photos Library Sort Helper.app"
    manifest = output_root / "Manifests/Public-App.json"
    evidence_dir = output_root / "Evidence"
    packaging_dir = output_root / "Packaging"
    unsigned_dmg = packaging_dir / f"Photos Library Sort Helper {version} build{build} unsigned.dmg"
    temporary_dmg = packaging_dir / f".photos-sort-{uuid.uuid4().hex}.dmg"
    app_evidence = evidence_dir / "DMG-staged-app-verification.json"
    package_evidence = evidence_dir / "DMG-package-verification.json"
    if not app.is_dir() or not manifest.is_file():
        raise SystemExit("A finalized app and Public app manifest are required before DMG packaging.")
    if unsigned_dmg.exists() or app_evidence.exists() or package_evidence.exists():
        raise SystemExit("Refusing to overwrite existing DMG candidate or evidence; use a new build folder.")

    verifier = pathlib.Path.home() / "Development/Tools/sidelark-signing/bin/sidelark-verify"
    run([str(verifier), "--manifest", str(manifest), "--evidence", str(app_evidence), str(app)])

    staging = pathlib.Path(tempfile.mkdtemp(prefix="photos-sort-dmg-stage-", dir=packaging_dir))
    try:
        staged_app = staging / app.name
        run(["/usr/bin/ditto", str(app), str(staged_app)])
        run([str(verifier), "--manifest", str(manifest), str(staged_app)])
        checksum_output = run(
            ["/usr/bin/hdiutil", "create", "-volname", "Photos Library Sort Helper", "-srcfolder", str(staging), "-format", "UDZO", str(temporary_dmg)],
            capture=True,
        )
        verify_output = run(["/usr/bin/hdiutil", "verify", str(temporary_dmg)], capture=True)
        os.link(temporary_dmg, unsigned_dmg)
        temporary_dmg.unlink()
        write_json(package_evidence, {
            "schema_version": 1,
            "artifact": str(unsigned_dmg),
            "format": "UDZO",
            "root_app_name": app.name,
            "staged_app_full_strict_verification": "passed",
            "hdiutil_create": checksum_output,
            "hdiutil_verify": verify_output,
        })
    finally:
        shutil.rmtree(staging)

    record["unsigned_dmg"] = str(unsigned_dmg)
    write_json(record_path, record)
    print(f"Unsigned UDZO DMG: {unsigned_dmg}")
    print(f"Packaging evidence: {package_evidence}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
