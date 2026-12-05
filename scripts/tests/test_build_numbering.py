#!/usr/bin/python3
"""Exercise shared version allocation in an isolated temporary repository."""

from __future__ import annotations

import concurrent.futures
import json
import os
import pathlib
import plistlib
import shutil
import subprocess
import tempfile
import unittest


SOURCE_ROOT = pathlib.Path(__file__).resolve().parents[2]
SCRIPT_NAMES = (
    "bump_build_number.sh",
    "bump_release_version.sh",
    "allocate_public_build.sh",
    "prepare_version_metadata.sh",
    "with_build_lock.py",
)


class BuildNumberingTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary = tempfile.TemporaryDirectory(prefix="photos-sort-versioning-")
        self.root = pathlib.Path(self.temporary.name)
        self.child_environment = os.environ.copy()
        self.child_environment.pop("PHOTOS_SORT_BUILD_LOCK_HELD", None)
        for directory in (".git", "scripts", "Resources", "iOSApp"):
            (self.root / directory).mkdir()
        for name in SCRIPT_NAMES:
            shutil.copy2(SOURCE_ROOT / "scripts" / name, self.root / "scripts" / name)
        (self.root / "VERSION").write_text("2.5.5\n", encoding="utf-8")
        (self.root / "BUILD_NUMBER").write_text("105\n", encoding="utf-8")
        with (self.root / "Resources/Info.plist").open("wb") as destination:
            plistlib.dump({"CFBundleIdentifier": "com.sidelarklabs.photoslibrarysorthelper"}, destination)
        (self.root / "iOSApp/BuildVersion.xcconfig").write_text(
            "MARKETING_VERSION = 2.5.5\nCURRENT_PROJECT_VERSION = 105\n", encoding="utf-8"
        )
        subprocess.run(["/usr/bin/git", "init", "-q", "-b", "main"], cwd=self.root, check=True)
        subprocess.run(["/usr/bin/git", "config", "user.name", "Build Number Test"], cwd=self.root, check=True)
        subprocess.run(["/usr/bin/git", "config", "user.email", "build-test@example.invalid"], cwd=self.root, check=True)
        subprocess.run(["/usr/bin/git", "add", "."], cwd=self.root, check=True)
        subprocess.run(["/usr/bin/git", "commit", "-q", "-m", "Test fixture"], cwd=self.root, check=True)

    def tearDown(self) -> None:
        self.temporary.cleanup()

    def test_concurrent_build_allocations_are_unique_and_serialized(self) -> None:
        script = str(self.root / "scripts/bump_build_number.sh")

        def allocate() -> tuple[int, str, str]:
            result = subprocess.run(
                [script], cwd=self.root, env=self.child_environment, text=True, capture_output=True, check=False
            )
            return result.returncode, result.stdout, result.stderr

        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as executor:
            results = list(executor.map(lambda _: allocate(), range(8)))
        self.assertEqual([result[0] for result in results], [0] * 8, msg="\n".join(result[2] for result in results))
        numbers = sorted(int(result[1].split("->", 1)[1].strip()) for result in results)
        self.assertEqual(numbers, list(range(106, 114)))
        self.assertEqual((self.root / "BUILD_NUMBER").read_text().strip(), "113")
        self.assertEqual((self.root / "iOSApp/BuildVersion.xcconfig").read_text().splitlines()[-1], "CURRENT_PROJECT_VERSION = 113")

    def test_mac_only_metadata_does_not_rewrite_tracked_ios_metadata(self) -> None:
        ios_metadata = self.root / "iOSApp/BuildVersion.xcconfig"
        original = ios_metadata.read_bytes()
        result = subprocess.run(
            [str(self.root / "scripts/prepare_version_metadata.sh"), "mac-only"],
            cwd=self.root,
            env=self.child_environment,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        self.assertEqual(ios_metadata.read_bytes(), original)
        with (self.root / ".build/BuildInfo.plist").open("rb") as source:
            metadata = plistlib.load(source)
        self.assertEqual(metadata["CFBundleShortVersionString"], "2.5.5")
        self.assertEqual(metadata["CFBundleVersion"], "105")

    def test_release_version_bump_allocates_one_shared_build(self) -> None:
        result = subprocess.run(
            [str(self.root / "scripts/bump_release_version.sh")],
            cwd=self.root,
            env=self.child_environment,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        self.assertEqual((self.root / "VERSION").read_text().strip(), "2.5.6")
        self.assertEqual((self.root / "BUILD_NUMBER").read_text().strip(), "106")
        self.assertEqual((self.root / "iOSApp/BuildVersion.xcconfig").read_text().splitlines(), [
            "MARKETING_VERSION = 2.5.6",
            "CURRENT_PROJECT_VERSION = 106",
        ])
        allocation = json.loads((self.root / "RELEASE_ALLOCATION.json").read_text())
        self.assertEqual(allocation["version"], "2.5.6")
        self.assertEqual(allocation["build_number"], "106")
        self.assertRegex(allocation["allocation_id"], r"^[0-9a-f-]{36}$")

    def test_public_allocation_marks_the_project_category_and_build(self) -> None:
        result = subprocess.run(
            [str(self.root / "scripts/allocate_public_build.sh")],
            cwd=self.root,
            env=self.child_environment,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        self.assertEqual((self.root / "BUILD_NUMBER").read_text().strip(), "106")
        allocation = json.loads((self.root / "PUBLIC_BUILD_ALLOCATION.json").read_text())
        self.assertEqual(allocation["project"], "photos-sort")
        self.assertEqual(allocation["category"], "Public")
        self.assertEqual(allocation["marketing_version"], "2.5.5")
        self.assertEqual(allocation["build_number"], "106")
        self.assertRegex(allocation["allocation_id"], r"^[0-9a-f-]{36}$")


if __name__ == "__main__":
    unittest.main(verbosity=2)
