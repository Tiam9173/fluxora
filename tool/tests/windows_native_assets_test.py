from contextlib import redirect_stdout
import io
import json
from pathlib import Path
import struct
import sys
import tempfile
import tracemalloc
import unittest
from unittest.mock import patch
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


def zip_bundle(root, archive_path):
    with zipfile.ZipFile(archive_path, "w") as archive:
        for path in root.rglob("*"):
            if path.is_file():
                archive.write(path, path.relative_to(root).as_posix())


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

    def test_compares_portable_zip_key_files_with_release_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory, "Release")
            root.mkdir()
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "extra-native.dll").write_bytes(
                fake_pe(checker.EXPECTED_MACHINES["x64"])
            )
            manifest_path = root / checker.MANIFEST_PATH
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            manifest["native-assets"]["windows_x64"]["extra-fixture"] = [
                "absolute",
                "extra-native.dll",
            ]
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
            archive_path = Path(directory, "portable.zip")
            zip_bundle(root, archive_path)

            result = checker.validate(archive_path, "x64", compare_to=root)

            self.assertTrue(result["passed"], result["errors"])
            self.assertTrue(result["comparison"]["passed"])
            self.assertEqual(
                {item["path"] for item in result["comparison"]["files"]},
                {
                    checker.MANIFEST_PATH,
                    "data/app.so",
                    "sqlite3.dll",
                    "extra-native.dll",
                },
            )
            self.assertTrue(
                all(item["matched"] for item in result["comparison"]["files"])
            )

    def test_fails_zip_release_comparison_for_mismatch_and_missing_file(self):
        for missing in (False, True):
            with self.subTest(missing=missing):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory, "Release")
                    root.mkdir()
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    archive_path = Path(directory, "portable.zip")
                    zip_bundle(root, archive_path)
                    sqlite = root / "sqlite3.dll"
                    if missing:
                        sqlite.unlink()
                    else:
                        sqlite.write_bytes(
                            fake_pe(checker.EXPECTED_MACHINES["x64"]) + b"changed"
                        )

                    result = checker.validate(
                        archive_path, "x64", compare_to=root
                    )

                    self.assertFalse(result["passed"])
                    self.assertFalse(result["comparison"]["passed"])
                    expected = (
                        "comparison Release directory is missing: sqlite3.dll"
                        if missing
                        else "comparison SHA-256 mismatch: sqlite3.dll"
                    )
                    self.assertIn(expected, result["comparison"]["errors"])
                    self.assertIn(expected, result["errors"])

    def test_compare_target_must_be_a_release_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory, "Release")
            root.mkdir()
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            archive_path = Path(directory, "portable.zip")
            zip_bundle(root, archive_path)

            result = checker.validate(
                archive_path, "x64", compare_to=archive_path
            )

            self.assertFalse(result["passed"])
            self.assertIn(
                "comparison target must be a Release directory",
                result["comparison"]["errors"],
            )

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
            result = checker.validate(archive_path, "x64")
            self.assertFalse(result["passed"])
            self.assertTrue(
                any("Duplicate or case-conflicting" in error for error in result["errors"])
            )

    def test_rejects_case_insensitive_path_collision_in_portable_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory, "case-collision.zip")
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("data/app.so", b"\x7fELFfirst")
                archive.writestr("DATA/App.so", b"\x7fELFsecond")

            result = checker.validate(archive_path, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "Duplicate or case-conflicting Windows bundle paths" in error
                    for error in result["errors"]
                )
            )

    def test_rejects_windows_trailing_dot_and_space_path_aliases(self):
        for alias in ("sqlite3.dll.", "sqlite3.dll "):
            with self.subTest(alias=alias):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory, "Release")
                    root.mkdir()
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    archive_path = Path(directory, "portable.zip")
                    with zipfile.ZipFile(archive_path, "w") as archive:
                        for path in root.rglob("*"):
                            if path.is_file():
                                archive.write(
                                    path, path.relative_to(root).as_posix()
                                )
                        archive.writestr(
                            alias,
                            fake_pe(checker.EXPECTED_MACHINES["arm64"]),
                        )

                    result = checker.validate(archive_path, "x64")

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any(
                            "Windows-normalized aliases" in error
                            for error in result["errors"]
                        ),
                        result["errors"],
                    )

    def test_rejects_case_conflict_in_parent_directory_in_portable_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory, "parent-case-collision.zip")
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("Assets/one.dll", b"one")
                archive.writestr("assets/two.dll", b"two")

            result = checker.validate(archive_path, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "Duplicate or case-conflicting Windows bundle paths" in error
                    for error in result["errors"]
                )
            )

    def test_rejects_absolute_and_traversal_zip_member_paths(self):
        for member_path in ("/data/app.so", r"C:\build\app.so", "data/../app.so"):
            with self.subTest(member_path=member_path):
                with tempfile.TemporaryDirectory() as directory:
                    archive_path = Path(directory, "invalid-path.zip")
                    with zipfile.ZipFile(archive_path, "w") as archive:
                        archive.writestr(member_path, b"\x7fELF")

                    result = checker.validate(archive_path, "x64")

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any("Invalid bundle path" in error for error in result["errors"])
                    )

    def test_non_object_manifest_returns_a_diagnostic(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / checker.MANIFEST_PATH).write_text("[]", encoding="utf-8")

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertIn(
                "NativeAssetsManifest.json must contain an object",
                result["errors"],
            )

    def test_invalid_json_manifest_returns_a_diagnostic(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / checker.MANIFEST_PATH).write_text("{", encoding="utf-8")

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any("invalid data/flutter_assets/NativeAssetsManifest.json" in error
                    for error in result["errors"])
            )

    def test_unsupported_architecture_returns_failure(self):
        result = checker.validate("unused.zip", "x86")

        self.assertFalse(result["passed"])
        self.assertIn("unsupported Windows architecture: x86", result["errors"])

    def test_invalid_native_asset_kind_returns_a_diagnostic(self):
        for kind in ([], {}):
            with self.subTest(kind=kind):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory)
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    manifest_path = root / checker.MANIFEST_PATH
                    manifest = json.loads(
                        manifest_path.read_text(encoding="utf-8")
                    )
                    manifest["native-assets"]["windows_x64"][
                        "package:sqlite3/src/ffi/libsqlite3.g.dart"
                    ][0] = kind
                    manifest_path.write_text(json.dumps(manifest), encoding="utf-8")

                    result = checker.validate(root, "x64")

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any(
                            "Unsupported native asset kind" in error
                            for error in result["errors"]
                        )
                    )

    def test_truncated_pe_header_is_reported_without_raising(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            dll = root / "sqlite3.dll"
            data = bytearray(dll.read_bytes())
            struct.pack_into("<I", data, 0x3C, len(data) - 2)
            dll.write_bytes(data)

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "wrong PE architecture for sqlite3.dll: not a PE" in error
                    for error in result["errors"]
                )
            )

    def test_rejects_directory_native_asset_symlink_to_outside_bundle(self):
        with tempfile.TemporaryDirectory() as directory:
            parent = Path(directory)
            root = parent / "bundle"
            root.mkdir()
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            external_dll = parent / "sqlite3.dll"
            external_dll.write_bytes(fake_pe(checker.EXPECTED_MACHINES["x64"]))
            original_is_symlink = Path.is_symlink

            def is_symlink(path):
                return path == root / "sqlite3.dll" or original_is_symlink(path)

            with patch.object(Path, "is_symlink", is_symlink):
                result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "Symbolic links are not allowed in bundle: sqlite3.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_corrupt_zip_returns_failure_json_instead_of_raising(self):
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory, "corrupt.zip")
            with zipfile.ZipFile(
                archive_path, "w", compression=zipfile.ZIP_STORED
            ) as archive:
                archive.writestr("payload.bin", b"known-payload")
            data = archive_path.read_bytes()
            archive_path.write_bytes(data.replace(b"known-payload", b"known-payloaD"))

            result = checker.validate(archive_path, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "Corrupt ZIP member: payload.bin" in error
                    for error in result["errors"]
                )
            )

    def test_non_zip_input_returns_failure_diagnostics(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "not-a-zip.bin")
            path.write_bytes(b"not a zip")

            result = checker.validate(path, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any("Expected a readable ZIP bundle" in error for error in result["errors"])
            )

    def test_cli_failure_writes_diagnostic_json_and_nonzero_exit(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "not-a-zip.bin")
            path.write_bytes(b"not a zip")
            output_path = Path(directory, "diagnostic.json")
            stdout = io.StringIO()

            with redirect_stdout(stdout):
                exit_code = checker.main(
                    [
                        str(path),
                        "--arch",
                        "x64",
                        "--output",
                        str(output_path),
                    ]
                )

            result = json.loads(output_path.read_text(encoding="utf-8"))
            self.assertEqual(exit_code, 1)
            self.assertFalse(result["passed"])
            self.assertIn("Expected a readable ZIP bundle", stdout.getvalue())

    def test_large_directory_payload_is_not_retained_in_memory(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            large_file = root / "large-unrelated-payload.bin"
            with large_file.open("wb") as stream:
                stream.seek(32 * 1024 * 1024 - 1)
                stream.write(b"\0")

            tracemalloc.start()
            result = checker.validate(root, "x64")
            _, peak = tracemalloc.get_traced_memory()
            tracemalloc.stop()

            self.assertTrue(result["passed"], result["errors"])
            self.assertLess(peak, 8 * 1024 * 1024)


if __name__ == "__main__":
    unittest.main()
