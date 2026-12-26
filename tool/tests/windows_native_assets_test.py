import json
from pathlib import Path
import struct
import sys
import tempfile
import unittest
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import check_windows_native_assets as checker


def fake_pe(machine):
    data = bytearray(128)
    data[:2] = b"MZ"
    struct.pack_into("<I", data, 0x3C, 0x40)
    data[0x40:0x44] = b"PE\0\0"
    struct.pack_into("<H", data, 0x44, machine)
    return bytes(data)


def write_bundle(root, machine, *, arch="x64", sqlite=True, extra_elf=None):
    (root / "data" / "flutter_assets").mkdir(parents=True)
    (root / "data" / "flutter_assets" / "NativeAssetsManifest.json").write_text(
        json.dumps(
            {
                "native-assets": {
                    f"windows_{arch}": {
                        "package:sqlite3/src/ffi/libsqlite3.g.dart": [
                            "absolute",
                            "sqlite3.dll",
                        ]
                    }
                }
            }
        ),
        encoding="utf-8",
    )
    (root / "data" / "app.so").write_bytes(b"\x7fELF" + b"aot")
    if sqlite:
        (root / "sqlite3.dll").write_bytes(fake_pe(machine))
    if extra_elf:
        path = root / extra_elf
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(b"\x7fELF" + b"android")


class WindowsNativeAssetsTest(unittest.TestCase):
    def test_accepts_matching_dll_and_flutter_aot(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            result = checker.validate(root, "x64")
            self.assertTrue(result["passed"], result["errors"])

    def test_reports_missing_dll(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"], sqlite=False)
            result = checker.validate(root, "x64")
            self.assertFalse(result["passed"])
            self.assertIn("missing native asset: sqlite3.dll", result["errors"])

    def test_rejects_manifest_without_sqlite_asset_entry(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            manifest_path = root / checker.MANIFEST_PATH
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            manifest["native-assets"]["windows_x64"] = {}
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "missing required SQLite native asset entry" in error
                    for error in result["errors"]
                )
            )

    def test_rejects_wrong_architecture(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["arm64"])
            result = checker.validate(root, "x64")
            self.assertFalse(result["passed"])
            self.assertTrue(any("wrong PE architecture" in error for error in result["errors"]))

    def test_rejects_rooted_native_asset_paths(self):
        for asset_path in ("/sqlite3.dll", r"\sqlite3.dll"):
            with self.subTest(asset_path=asset_path):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory)
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    manifest_path = root / checker.MANIFEST_PATH
                    manifest = json.loads(
                        manifest_path.read_text(encoding="utf-8")
                    )
                    manifest["native-assets"]["windows_x64"][
                        "package:sqlite3/src/ffi/libsqlite3.g.dart"
                    ][1] = asset_path
                    manifest_path.write_text(
                        json.dumps(manifest), encoding="utf-8"
                    )

                    result = checker.validate(root, "x64")

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any("Invalid bundled asset path" in error
                            for error in result["errors"])
                    )

    def test_rejects_android_elf_but_allows_flutter_aot(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(
                root,
                checker.EXPECTED_MACHINES["x64"],
                extra_elf="data/flutter_assets/native_assets/jniLibs/lib/armeabi-v7a/libsqlite3.so",
            )
            result = checker.validate(root, "x64")
            self.assertFalse(result["passed"])
            self.assertEqual(result["elf_files"], [
                "data/app.so",
                "data/flutter_assets/native_assets/jniLibs/lib/armeabi-v7a/libsqlite3.so",
            ])

    def test_reads_portable_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory, "bundle")
            root.mkdir()
            write_bundle(
                root,
                checker.EXPECTED_MACHINES["arm64"],
                arch="arm64",
            )
            archive_path = Path(directory, "portable.zip")
            with zipfile.ZipFile(archive_path, "w") as archive:
                for path in root.rglob("*"):
                    if path.is_file():
                        archive.write(path, path.relative_to(root).as_posix())
            result = checker.validate(archive_path, "arm64")
            self.assertTrue(result["passed"], result["errors"])

    def test_records_system_and_linked_assets_without_packaging_them(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            manifest_path = root / checker.MANIFEST_PATH
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            assets = manifest["native-assets"]["windows_x64"]
            assets["system-fixture"] = ["system", "system.dll"]
            assets["process-fixture"] = ["process", "process.dll"]
            assets["executable-fixture"] = ["executable", ""]
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")

            result = checker.validate(root, "x64")

            self.assertTrue(result["passed"], result["errors"])
            modes = {
                asset["id"]: (asset["kind"], asset["present"])
                for asset in result["native_assets"]
            }
            self.assertEqual(modes["system-fixture"], ("system", None))
            self.assertEqual(modes["process-fixture"], ("process", None))
            self.assertEqual(modes["executable-fixture"], ("executable", None))

    def test_rejects_duplicate_paths_in_portable_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory, "duplicate.zip")
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("data/app.so", b"\x7fELFfirst")
                archive.writestr("data/app.so", b"\x7fELFsecond")
            with self.assertRaisesRegex(ValueError, "Duplicate bundle path"):
                checker.validate(archive_path, "x64")


if __name__ == "__main__":
    unittest.main()
