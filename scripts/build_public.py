#!/usr/bin/python3
"""Build a universal Public macOS app from the exact committed source snapshot."""

from __future__ import annotations

import hashlib
import io
import json
import os
import pathlib
import platform
import plistlib
import posixpath
import re
import subprocess
import sys
import tarfile
import tempfile


ROOT = pathlib.Path(__file__).resolve().parent.parent
DISPLAY_NAME = "Photos Library Sort Helper"
BUNDLE_ID = "com.sidelarklabs.photoslibrarysorthelper"
MIN_PUBLIC_BUILD = 106
ATTESTATION_RELATIVE = pathlib.Path("Contents/Resources/SidelarkBuildEvidence.json")


def run(args: list[str], *, cwd: pathlib.Path = ROOT, capture: bool = False) -> str:
    result = subprocess.run(
        args,
        cwd=cwd,
        check=True,
        text=True,
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.PIPE if capture else None,
    )
    return result.stdout.strip() if capture else ""


def fail(message: str) -> None:
    raise SystemExit(message)


def capture_source(*, require_clean: bool) -> tuple[dict[str, object], bytes]:
    status = run(["/usr/bin/git", "status", "--porcelain=v1", "--untracked-files=all"], capture=True)
    if require_clean and status:
        fail("The Public build requires a clean, committed source tree.")
    commit = run(["/usr/bin/git", "rev-parse", "HEAD"], capture=True)
    tree = run(["/usr/bin/git", "rev-parse", f"{commit}^{{tree}}"], capture=True)
    archive = subprocess.run(
        ["/usr/bin/git", "archive", "--format=tar", commit],
        cwd=ROOT,
        check=True,
        stdout=subprocess.PIPE,
    ).stdout
    return ({
        "commit": commit,
        "tree": tree,
        "archive_sha256": hashlib.sha256(archive).hexdigest(),
        "dirty": bool(status),
    }, archive)


def extract_archive(archive_bytes: bytes, destination: pathlib.Path) -> None:
    """Extract regular files, directories, and contained relative symlinks only."""
    destination.mkdir(mode=0o700)
    root = destination.resolve(strict=True)
    with tarfile.open(fileobj=io.BytesIO(archive_bytes), mode="r:") as archive:
        for member in archive:
            relative = pathlib.PurePosixPath(member.name)
            if relative.is_absolute() or not relative.parts or any(part in ("", ".", "..") for part in relative.parts):
                fail(f"Committed source archive has an unsafe path: {member.name!r}")
            target = root.joinpath(*relative.parts)
            if member.isdir():
                target.mkdir(parents=True, exist_ok=True, mode=0o700)
                continue
            target.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
            if member.isfile():
                source = archive.extractfile(member)
                if source is None:
                    fail(f"Could not read committed source file: {member.name}")
                with source, target.open("xb") as output:
                    output.write(source.read())
                target.chmod(member.mode & 0o777)
                continue
            if member.issym():
                if member.linkname.startswith("/"):
                    fail(f"Committed source archive has an absolute symlink: {member.name}")
                resolved = posixpath.normpath(posixpath.join(str(relative.parent), member.linkname))
                if resolved == ".." or resolved.startswith("../"):
                    fail(f"Committed source archive has an escaping symlink: {member.name}")
                target.symlink_to(member.linkname)
                continue
            fail(f"Committed source archive contains an unsupported file type: {member.name}")


def save_record(path: pathlib.Path, record: dict[str, object]) -> None:
    descriptor, temporary_name = tempfile.mkstemp(prefix=".build-record-", dir=path.parent)
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as temporary:
            json.dump(record, temporary, indent=2)
            temporary.write("\n")
            temporary.flush()
            os.fsync(temporary.fileno())
        os.chmod(temporary_name, 0o600)
        os.replace(temporary_name, path)
        directory = os.open(path.parent, os.O_RDONLY)
        try:
            os.fsync(directory)
        finally:
            os.close(directory)
    finally:
        if os.path.exists(temporary_name):
            os.unlink(temporary_name)


def main() -> None:
    if len(sys.argv) > 1:
        if len(sys.argv) == 2 and sys.argv[1] in ("-h", "--help"):
            print("Build the committed Photos Library Sort Helper Public source as a universal macOS app.")
            print("Usage: /usr/bin/python3 scripts/build_public.py")
            return
        fail("This fixed-purpose Public builder accepts no arguments. Use --help for usage.")
    if os.environ.get("PHOTOS_SORT_BUILD_LOCK_HELD") != "1":
        os.execv(
            "/usr/bin/python3",
            ["/usr/bin/python3", str(ROOT / "scripts/with_build_lock.py"), str(pathlib.Path(__file__).resolve())],
        )
    if sys.platform != "darwin":
        fail("The Public macOS build must run on Cernan macOS.")
    if run(["/usr/bin/git", "branch", "--show-current"], capture=True) != "main":
        fail("The Public build must run from main.")

    source_before, archive_bytes = capture_source(require_clean=True)
    validation_root = pathlib.Path.home() / "Development" / "Validation"
    if not validation_root.is_dir() or not os.access(validation_root, os.W_OK | os.X_OK):
        fail(f"The established validation output root is missing or unavailable: {validation_root}")

    with tempfile.TemporaryDirectory(prefix="PhotosSortHelper-source-", dir=validation_root) as snapshot_name:
        snapshot_source = pathlib.Path(snapshot_name) / "Source"
        extract_archive(archive_bytes, snapshot_source)
        version = (snapshot_source / "VERSION").read_text(encoding="utf-8").strip()
        build_number = (snapshot_source / "BUILD_NUMBER").read_text(encoding="utf-8").strip()
        if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
            fail("Committed VERSION must be MAJOR.MINOR.PATCH.")
        if not re.fullmatch(r"[0-9]+", build_number) or int(build_number) < MIN_PUBLIC_BUILD:
            fail(f"Committed BUILD_NUMBER must be at least {MIN_PUBLIC_BUILD} for this migration.")

        allocation_path = snapshot_source / "PUBLIC_BUILD_ALLOCATION.json"
        try:
            allocation = json.loads(allocation_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as error:
            fail(f"Committed Public build allocation is missing or invalid: {error}")
        if not isinstance(allocation, dict):
            fail("Committed Public allocation must be a JSON object.")
        allocation_id = allocation.get("allocation_id")
        expected_allocation = {
            "schema_version": 1,
            "allocation_id": allocation_id,
            "project": "photos-sort",
            "category": "Public",
            "bundle_identifier": BUNDLE_ID,
            "marketing_version": version,
            "build_number": build_number,
        }
        if allocation != expected_allocation or not isinstance(allocation_id, str) or not re.fullmatch(
            r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}", allocation_id
        ):
            fail("Committed Public allocation does not match the approved project, category, version, and build.")
        changed_files = set(run(["/usr/bin/git", "diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD"], capture=True).splitlines())
        expected_allocation_files = {"BUILD_NUMBER", "iOSApp/BuildVersion.xcconfig", "PUBLIC_BUILD_ALLOCATION.json"}
        if changed_files != expected_allocation_files:
            fail(f"HEAD is not a dedicated Public allocation commit: {sorted(changed_files)}")

        xcconfig = (snapshot_source / "iOSApp/BuildVersion.xcconfig").read_text(encoding="utf-8")
        if not re.search(rf"(?m)^MARKETING_VERSION\s*=\s*{re.escape(version)}\s*$", xcconfig):
            fail("Committed iOS BuildVersion.xcconfig marketing version does not match VERSION.")
        if not re.search(rf"(?m)^CURRENT_PROJECT_VERSION\s*=\s*{re.escape(build_number)}\s*$", xcconfig):
            fail("Committed iOS BuildVersion.xcconfig build number does not match BUILD_NUMBER.")

        output_root = validation_root / f"PhotosSortHelper-Public-v{version}-build{build_number}"
        if output_root.exists():
            fail(f"Refusing to reuse existing candidate folder: {output_root}. Allocate another build number.")
        output_root.mkdir(mode=0o700)
        for name in ("Unsigned", "Signed", "Final", "Packaging", "Manifests", "Evidence", "Publication"):
            (output_root / name).mkdir(mode=0o700)

        attestation = {
            "schema_version": 1,
            "category": "Public",
            "bundle_identifier": BUNDLE_ID,
            "marketing_version": version,
            "build_number": build_number,
            "development_features_enabled": False,
        }
        attestation_bytes = (json.dumps(attestation, indent=2) + "\n").encode("utf-8")
        attestation_path = output_root / "Evidence/SidelarkBuildEvidence.json"
        attestation_path.write_bytes(attestation_bytes)
        os.chmod(attestation_path, 0o600)

        source_entitlements = snapshot_source / "Resources/PhotosLibrarySortHelper.entitlements"
        entitlements = plistlib.loads(source_entitlements.read_bytes())
        if entitlements != {"com.apple.security.personal-information.photos-library": True}:
            fail("The committed Photos entitlement differs from the previously qualified app policy.")
        entitlements_path = output_root / "Manifests/PhotosLibrarySortHelper.entitlements"
        entitlements_path.write_bytes(source_entitlements.read_bytes())
        os.chmod(entitlements_path, 0o600)

        app_manifest = {
            "schema_version": 1,
            "category": "Public",
            "artifact_kind": "app",
            "expectations": {
                "name": DISPLAY_NAME,
                "bundle_identifier": BUNDLE_ID,
                "marketing_version": version,
                "build_number": build_number,
                "architectures": {"default": ["arm64", "x86_64"], "overrides": {}},
                "signing": {
                    "identity_class": "developer_id_application",
                    "team_id": "5Y9T5WZ4J3",
                    "identity_prefix": "Developer ID Application: John Fisher",
                    "identity_sha1": "56ECF7A72ABB92141A38970934DDA7ECC188C5BB",
                    "hardened_runtime": True,
                    "secure_timestamp": True,
                    "sandbox": "forbidden",
                    "entitlements": {"default": entitlements, "overrides": {}},
                },
                "development_features": {
                    "enabled": False,
                    "attestation_path": str(ATTESTATION_RELATIVE),
                    "attestation_sha256": hashlib.sha256(attestation_bytes).hexdigest(),
                },
            },
        }
        dmg_manifest = json.loads(json.dumps(app_manifest))
        dmg_manifest["artifact_kind"] = "dmg"
        dmg_manifest["expectations"]["dmg"] = {
            "app_relative_path": f"{DISPLAY_NAME}.app",
            "signing_identifier": f"{BUNDLE_ID}.diskimage",
        }
        manifest_path = output_root / "Manifests/Public-App.json"
        dmg_manifest_path = output_root / "Manifests/Public-DMG.json"
        signing_plan_path = output_root / "Manifests/macos-signing-plan.json"
        signing_plan = {"schema_version": 1, "operations": [{"target": ".", "entitlements": entitlements_path.name}]}
        for path, value in ((manifest_path, app_manifest), (dmg_manifest_path, dmg_manifest), (signing_plan_path, signing_plan)):
            path.write_text(json.dumps(value, indent=2) + "\n", encoding="utf-8")
            os.chmod(path, 0o600)

        build_record: dict[str, object] = {
            "schema_version": 1,
            "status": "reserved",
            "category": "Public",
            "project": DISPLAY_NAME,
            "bundle_identifier": BUNDLE_ID,
            "marketing_version": version,
            "build_number": build_number,
            "allocation_id": allocation_id,
            "source_before_build": source_before,
            "attestation_sha256": hashlib.sha256(attestation_bytes).hexdigest(),
        }
        record_path = output_root / "Evidence/build-record.json"
        save_record(record_path, build_record)

        try:
            build_record.update({
                "xcode_version": run(["/usr/bin/xcodebuild", "-version"], capture=True),
                "swift_version": run(["/usr/bin/swift", "--version"], capture=True),
                "macos_version": platform.mac_ver()[0],
                "sdk_version": run(["/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-version"], capture=True),
                "status": "building",
            })
            save_record(record_path, build_record)
        except subprocess.CalledProcessError as error:
            build_record.update({"status": "failed", "failure_phase": "toolchain-probe", "exit_code": error.returncode})
            save_record(record_path, build_record)
            fail(f"Public build toolchain probe failed with exit {error.returncode}; build {build_number} remains consumed.")

        unsigned_app = output_root / "Unsigned" / f"{DISPLAY_NAME}.app"
        environment = os.environ.copy()
        for inherited in ("INFO_PLIST_PATH", "ENTITLEMENTS_PATH", "ARM_TRIPLE", "X86_TRIPLE", "BUILD_SYSTEM_FLAG"):
            environment.pop(inherited, None)
        info_plist_path = snapshot_source / "Resources/Info.plist"
        minimum_system_version = str(plistlib.loads(info_plist_path.read_bytes())["LSMinimumSystemVersion"])
        environment.update({
            "PHOTOS_SORT_BUILD_LOCK_HELD": "1",
            "BUILD_NUMBER_PREALLOCATED": build_number,
            "SIDELARK_BUILD_EVIDENCE_FILE": str(attestation_path),
            "SKIP_DMG": "1",
            "APP_DIR": str(unsigned_app),
            "DMG_PATH": str(output_root / "Packaging/not-created.dmg"),
            "CODESIGN_IDENTITY": "-",
            "INFO_PLIST_PATH": str(info_plist_path),
            "ENTITLEMENTS_PATH": str(snapshot_source / "Resources/PhotosLibrarySortHelper.entitlements"),
            "ARM_TRIPLE": f"arm64-apple-macosx{minimum_system_version}",
            "X86_TRIPLE": f"x86_64-apple-macosx{minimum_system_version}",
            "BUILD_SYSTEM_FLAG": "--build-system native",
        })
        command = [str(snapshot_source / "scripts/build_app.sh")]
        print(f"Building {DISPLAY_NAME} Public {version} ({build_number}), universal Release, staged for centralized signing.", flush=True)
        result = subprocess.run(command, cwd=snapshot_source, env=environment, check=False)
        if result.returncode != 0:
            build_record.update({"status": "failed", "failure_phase": "swiftpm-universal-build", "exit_code": result.returncode})
            save_record(record_path, build_record)
            fail(f"Public build failed with exit {result.returncode}; build {build_number} remains consumed.")

        try:
            info = plistlib.loads((unsigned_app / "Contents/Info.plist").read_bytes())
            executable = unsigned_app / "Contents/MacOS" / str(info.get("CFBundleExecutable", ""))
            architecture_output = run(["/usr/bin/lipo", "-archs", str(executable)], capture=True)
            architectures = sorted(architecture_output.split())
            expected_architectures = ["arm64", "x86_64"]
            if info.get("CFBundleIdentifier") != BUNDLE_ID:
                fail(f"Built bundle ID mismatch: {info.get('CFBundleIdentifier')!r}.")
            if info.get("CFBundleShortVersionString") != version or info.get("CFBundleVersion") != build_number:
                fail("Built Info.plist version/build does not match the committed source metadata.")
            if architectures != expected_architectures:
                fail(f"Built app architectures were {architectures}; expected {expected_architectures}.")
            resource_bundles = sorted(
                str(path.relative_to(unsigned_app))
                for path in (unsigned_app / "Contents/Resources").rglob("*.bundle")
                if path.is_dir()
            )
            if resource_bundles:
                fail(f"The app contains redundant SwiftPM resource bundles that iCloud may decorate with nested FinderInfo: {resource_bundles}.")
            app_icon_path = unsigned_app / "Contents/Resources/AppIcon.icns"
            if not app_icon_path.is_file() or app_icon_path.stat().st_size == 0:
                fail("The app icon generated from the excluded icon catalog is missing or empty.")
            prohibited_nested_code = [
                str(path.relative_to(unsigned_app))
                for extension in ("*.framework", "*.xpc", "*.appex")
                for path in unsigned_app.rglob(extension)
            ]
            if prohibited_nested_code:
                fail(f"Unexpected nested code is outside the qualified Homegrown policy: {prohibited_nested_code}.")
            if not (unsigned_app / ATTESTATION_RELATIVE).is_file():
                fail("The Public build attestation is missing from the app.")
            source_after, _ = capture_source(require_clean=False)
            if source_before != source_after:
                fail("The committed source tree changed while the archived source was building.")
        except (OSError, plistlib.InvalidFileException, subprocess.CalledProcessError, ValueError) as error:
            build_record.update({"status": "failed", "failure_phase": "artifact-check", "failure": str(error)})
            save_record(record_path, build_record)
            fail(f"Public build artifact check failed; build {build_number} remains consumed: {error}")
        except SystemExit as error:
            build_record.update({"status": "failed", "failure_phase": "artifact-check", "failure": str(error)})
            save_record(record_path, build_record)
            raise

        build_record.update({
            "status": "unsigned_app_ready",
            "architectures": expected_architectures,
            "development_features_enabled": False,
            "swiftpm_resource_bundles": resource_bundles,
            "icon_catalog_excluded_from_swiftpm": "Assets.xcassets (AppIcon only; emitted as Contents/Resources/AppIcon.icns)",
            "app_icon": str(app_icon_path),
            "nested_code_outputs": prohibited_nested_code,
            "unsigned_app": str(unsigned_app),
            "source_after_build": source_after,
        })
        save_record(record_path, build_record)
        print(f"Unsigned app: {unsigned_app}")
        print(f"Public evidence: {record_path}")
        print(f"Candidate: {output_root}")


if __name__ == "__main__":
    main()
