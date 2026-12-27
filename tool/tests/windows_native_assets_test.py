from contextlib import redirect_stdout
import hashlib
import io
import json
from pathlib import Path
import re
import struct
import sys
import tempfile
import tracemalloc
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import check_windows_native_assets as checker


ROOT = Path(__file__).resolve().parents[2]
WORKFLOW_PATH = ROOT / ".github" / "workflows" / "build.yaml"


def fake_pe(machine, imports=(), *, delay_imports=()):
    """Build a small structurally valid PE fixture with optional DLL imports."""
    pe_offset = 0x80
    is_pe32 = machine in {0x014C, 0x01C4}
    optional_size = 224 if is_pe32 else 240
    section_offset = pe_offset + 24 + optional_size
    raw_offset = 0x200
    section_rva = 0x1000
    section_size = 0x400
    data = bytearray(raw_offset + section_size)
    data[:2] = b"MZ"
    struct.pack_into("<I", data, 0x3C, pe_offset)
    data[pe_offset : pe_offset + 4] = b"PE\0\0"
    struct.pack_into(
        "<HHIIIHH",
        data,
        pe_offset + 4,
        machine,
        1,
        0,
        0,
        0,
        optional_size,
        0x2022,
    )
    optional_offset = pe_offset + 24
    struct.pack_into("<H", data, optional_offset, 0x10B if is_pe32 else 0x20B)
    directory_count_offset = 92 if is_pe32 else 108
    directory_offset = 96 if is_pe32 else 112
    image_base_offset = 28 if is_pe32 else 24
    if is_pe32:
        struct.pack_into("<I", data, optional_offset + image_base_offset, 0x400000)
    else:
        struct.pack_into("<Q", data, optional_offset + image_base_offset, 0x140000000)
    struct.pack_into(
        "<I",
        data,
        optional_offset + directory_count_offset,
        max(16, 14 if delay_imports else 2 if imports else 0),
    )

    section_name = b".rdata\0\0"
    data[section_offset : section_offset + 8] = section_name
    struct.pack_into(
        "<IIII",
        data,
        section_offset + 8,
        section_size,
        section_rva,
        section_size,
        raw_offset,
    )

    def write_import_directory(directory_index, dll_names, descriptor_size, delayed):
        if not dll_names:
            return
        relative = 0x20 if not delayed else 0x180
        directory_rva = section_rva + relative
        descriptor_count = len(dll_names) + 1
        directory_size = descriptor_count * descriptor_size
        struct.pack_into(
            "<II",
            data,
            optional_offset + directory_offset + directory_index * 8,
            directory_rva,
            directory_size,
        )
        strings_relative = relative + directory_size + 8
        for index, dll_name in enumerate(dll_names):
            descriptor_offset = raw_offset + relative + index * descriptor_size
            name_rva = section_rva + strings_relative
            if delayed:
                struct.pack_into("<II", data, descriptor_offset, 1, name_rva)
            else:
                struct.pack_into("<I", data, descriptor_offset + 12, name_rva)
            encoded = dll_name.encode("ascii") + b"\0"
            string_offset = raw_offset + strings_relative
            data[string_offset : string_offset + len(encoded)] = encoded
            strings_relative += len(encoded)

    write_import_directory(1, tuple(imports), 20, False)
    write_import_directory(13, tuple(delay_imports), 32, True)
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


def write_runtime_source(path, root, arch, names):
    files = []
    for name in names:
        data = (root / name).read_bytes()
        files.append(
            {
                "name": name,
                "size": len(data),
                "sha256": hashlib.sha256(data).hexdigest(),
            }
        )
    path.write_text(
        json.dumps({"schema_version": 1, "arch": arch, "files": files}),
        encoding="utf-8",
    )


class WindowsNativeAssetsTest(unittest.TestCase):
    def test_workflow_extracts_and_validates_windows_installer_payload(self):
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        step = re.search(
            r"(?ms)^      - name: Verify Windows installer payload \(Windows\)\n(?P<body>.*?)(?=^      - name: |^  [A-Za-z_][A-Za-z0-9_-]*:\s*$|\Z)",
            workflow,
        )
        self.assertIsNotNone(step)
        body = step.group("body")
        self.assertIn("if: matrix.platform == 'windows'", body)
        self.assertIn(
            "07ee3b1a05a26fa27a0efe110fe78dfa72c06c71/innounp-2/bin/innounp-270.zip",
            body,
        )
        self.assertIn(
            "d5514cac741f12ca94f642eacd30d514d820dce016e4d016325413df472c34ea",
            body,
        )
        self.assertIn("& $extractor -x -b -q", body)
        self.assertIn("--runtime-source $env:FLUXORA_MSVC_RUNTIME_SOURCE", body)
        self.assertIn("--compare-to $releaseDir", body)
        self.assertIn("Where-Object { $_.Name -ieq '{app}' }", body)
        self.assertIn("$appDirectories[0].FullName", body)
        self.assertLess(
            workflow.index("Verify Windows installer payload (Windows)"),
            workflow.index("Upload Windows build validation records"),
        )

    def test_workflow_selects_latest_available_target_architecture_crt(self):
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        step = re.search(
            r"(?ms)^      - name: Resolve Visual Studio VC Runtime \(Windows\)\n(?P<body>.*?)(?=^      - name: |^  [A-Za-z_][A-Za-z0-9_-]*:\s*$|\Z)",
            workflow,
        )
        self.assertIsNotNone(step)
        body = step.group("body")
        self.assertIn("-all -products '*' -requires $requiredComponent", body)
        self.assertIn("foreach ($installation in $installations)", body)
        self.assertIn("foreach ($candidate in Get-ChildItem", body)
        self.assertIn('"$bundleArch\\Microsoft.VC143.CRT"', body)
        self.assertIn("Sort-Object Version -Descending", body)
        self.assertIn("No official VC143 redistributable for $bundleArch", body)
        self.assertNotIn("$vswhere -latest", body)

        provenance = re.search(
            r"(?ms)^      - name: Record Windows toolchain provenance\n(?P<body>.*?)(?=^      - name: |^  [A-Za-z_][A-Za-z0-9_-]*:\s*$|\Z)",
            workflow,
        )
        self.assertIsNotNone(provenance)
        self.assertLess(
            provenance.group("body").index("flutter --version\n"),
            provenance.group("body").index("flutter --version --machine"),
        )

    def test_cmake_accepts_vc143_redist_with_visual_studio_2026_toolset(self):
        cmake = (ROOT / "windows" / "CMakeLists.txt").read_text(
            encoding="utf-8"
        )
        self.assertIn(
            r'set(FLUXORA_MSVC_CRT_SUFFIX "/${FLUXORA_MSVC_ARCH}/microsoft\\.vc143\\.crt")',
            cmake,
        )
        self.assertIn(
            "Microsoft VC143 CRT directory does not match ${FLUXORA_MSVC_ARCH}",
            cmake,
        )
        self.assertNotIn(
            r"microsoft\.vc${MSVC_TOOLSET_VERSION}", cmake
        )

    def test_accepts_matching_dll_and_flutter_aot(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            result = checker.validate(root, "x64")
            self.assertTrue(result["passed"], result["errors"])

    def test_inspects_bundled_pe_files_and_allows_system_and_api_set_imports(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "Fluxora.exe").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    imports=(
                        "KERNEL32.dll",
                        "ADVAPI32.dll",
                        "api-ms-win-core-file-l1-1-0.dll",
                        "ext-ms-os-shutdown-l1-1-0.dll",
                    ),
                )
            )
            (root / "FlutterEngine.dll").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    delay_imports=("USER32.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertTrue(result["passed"], result["errors"])
            pe_files = {item["path"]: item for item in result["pe_files"]}
            self.assertEqual(
                pe_files["Fluxora.exe"]["imports"],
                [
                    "ADVAPI32.dll",
                    "api-ms-win-core-file-l1-1-0.dll",
                    "ext-ms-os-shutdown-l1-1-0.dll",
                    "KERNEL32.dll",
                ],
            )
            self.assertEqual(
                pe_files["FlutterEngine.dll"]["imports"], []
            )
            self.assertEqual(
                pe_files["FlutterEngine.dll"]["delay_imports"], ["USER32.dll"]
            )
            self.assertEqual(result["vc_runtime_imports"], [])
            self.assertEqual(result["optional_delay_imports"], [])

    def test_rejects_missing_normal_private_import_even_when_nested(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            nested = root / "native"
            nested.mkdir()
            (nested / "private_dep.dll").write_bytes(
                fake_pe(checker.EXPECTED_MACHINES["x64"])
            )
            (root / "Fluxora.exe").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    imports=("private_dep.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "missing non-system import at bundle root: private_dep.dll"
                    in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_keeps_unbundled_delay_jvm_import_optional(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "dartjni.dll").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    delay_imports=("jvm.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertTrue(result["passed"], result["errors"])
            self.assertEqual(
                result["optional_delay_imports"],
                [{"name": "jvm.dll", "required_by": ["dartjni.dll"]}],
            )
            dartjni = next(
                item for item in result["pe_files"] if item["path"] == "dartjni.dll"
            )
            self.assertEqual(dartjni["imports"], [])
            self.assertEqual(dartjni["delay_imports"], ["jvm.dll"])

    def test_rejects_normal_jvm_import_even_when_jvm_is_bundled(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "jvm.dll").write_bytes(fake_pe(checker.EXPECTED_MACHINES["x64"]))
            (root / "dartjni.dll").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    imports=("jvm.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "delay-only import must not be a normal import: "
                    "jvm.dll (required by dartjni.dll)" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_rejects_missing_private_delay_imports_and_only_allows_known_jvm_edge(self):
        for importer, imported in (
            ("FlutterEngine.dll", "optional.dll"),
            ("other_plugin.dll", "jvm.dll"),
        ):
            with self.subTest(importer=importer, imported=imported):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory)
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    (root / importer).write_bytes(
                        fake_pe(
                            checker.EXPECTED_MACHINES["x64"],
                            delay_imports=(imported,),
                        )
                    )

                    result = checker.validate(root, "x64")

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any(
                            f"missing non-system delay import at bundle root: "
                            f"{imported}" in error
                            for error in result["errors"]
                        ),
                        result["errors"],
                    )

    def test_requires_delayed_vc_runtime_dependency(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "Fluxora.exe").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    delay_imports=("vcruntime140_1.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "missing imported VC runtime at bundle root: "
                    "vcruntime140_1.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_accepts_matching_arm64_vc_runtime_dependency_closure(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            arm64 = checker.EXPECTED_MACHINES["arm64"]
            write_bundle(root, arm64, arch="arm64")
            (root / "FluxoraHelperService.exe").write_bytes(
                fake_pe(arm64, imports=("vcruntime140.dll", "msvcp140.dll"))
            )
            (root / "vcruntime140.dll").write_bytes(fake_pe(arm64))
            (root / "msvcp140.dll").write_bytes(
                fake_pe(arm64, imports=("VCRUNTIME140_APP.dll",))
            )
            (root / "VCRUNTIME140_APP.dll").write_bytes(fake_pe(arm64))

            result = checker.validate(root, "arm64")

            self.assertTrue(result["passed"], result["errors"])
            runtime_names = {
                item["name"].casefold()
                for item in result["vc_runtime_imports"]
            }
            self.assertEqual(
                runtime_names,
                {
                    "vcruntime140.dll",
                    "msvcp140.dll",
                    "vcruntime140_app.dll",
                },
            )

    def test_verifies_imported_vc_runtimes_against_trusted_source_manifest(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            arm64 = checker.EXPECTED_MACHINES["arm64"]
            write_bundle(root, arm64, arch="arm64")
            (root / "FluxoraHelperService.exe").write_bytes(
                fake_pe(arm64, imports=("vcruntime140.dll",))
            )
            runtime = root / "vcruntime140.dll"
            runtime.write_bytes(fake_pe(arm64))
            source_path = Path(directory, "runtime-source.json")
            write_runtime_source(source_path, root, "arm64", [runtime.name])

            result = checker.validate(
                root, "arm64", runtime_source=source_path
            )

            self.assertTrue(result["passed"], result["errors"])
            self.assertTrue(result["vc_runtime_source"]["verified"])
            self.assertEqual(
                result["vc_runtime_imports"][0]["source_verified"], True
            )
            self.assertEqual(
                result["vc_runtime_source"]["files"][0]["name"],
                "vcruntime140.dll",
            )

    def test_rejects_vc_runtime_source_size_or_hash_mismatch(self):
        for mismatch in ("size", "sha256"):
            with self.subTest(mismatch=mismatch):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory)
                    x64 = checker.EXPECTED_MACHINES["x64"]
                    write_bundle(root, x64)
                    (root / "Fluxora.exe").write_bytes(
                        fake_pe(x64, imports=("vcruntime140.dll",))
                    )
                    runtime = root / "vcruntime140.dll"
                    runtime.write_bytes(fake_pe(x64))
                    source_path = Path(directory, "runtime-source.json")
                    write_runtime_source(source_path, root, "x64", [runtime.name])
                    manifest = json.loads(source_path.read_text(encoding="utf-8"))
                    if mismatch == "size":
                        manifest["files"][0]["size"] += 1
                    else:
                        manifest["files"][0]["sha256"] = "0" * 64
                    source_path.write_text(json.dumps(manifest), encoding="utf-8")

                    result = checker.validate(
                        root, "x64", runtime_source=source_path
                    )

                    self.assertFalse(result["passed"])
                    self.assertFalse(result["vc_runtime_source"]["verified"])
                    expected_error = (
                        "VC runtime size differs"
                        if mismatch == "size"
                        else "VC runtime SHA-256 differs"
                    )
                    self.assertTrue(
                        any(
                            expected_error in error
                            for error in result["errors"]
                        ),
                        result["errors"],
                    )

    def test_rejects_runtime_source_for_different_arch_or_missing_runtime(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            arm64 = checker.EXPECTED_MACHINES["arm64"]
            write_bundle(root, arm64, arch="arm64")
            (root / "Fluxora.exe").write_bytes(
                fake_pe(arm64, imports=("vcruntime140.dll",))
            )
            (root / "vcruntime140.dll").write_bytes(fake_pe(arm64))
            source_path = Path(directory, "runtime-source.json")
            write_runtime_source(
                source_path, root, "arm64", ["vcruntime140.dll"]
            )
            manifest = json.loads(source_path.read_text(encoding="utf-8"))
            manifest["arch"] = "x64"
            source_path.write_text(json.dumps(manifest), encoding="utf-8")

            wrong_arch = checker.validate(
                root, "arm64", runtime_source=source_path
            )

            self.assertFalse(wrong_arch["passed"])
            self.assertTrue(
                any(
                    "architecture mismatch" in error
                    for error in wrong_arch["errors"]
                ),
                wrong_arch["errors"],
            )

            write_runtime_source(source_path, root, "arm64", [])
            missing = checker.validate(root, "arm64", runtime_source=source_path)

            self.assertFalse(missing["passed"])
            self.assertTrue(
                any(
                    "source manifest is missing imported runtime: "
                    "vcruntime140.dll" in error
                    for error in missing["errors"]
                ),
                missing["errors"],
            )

    def test_rejects_runtime_source_paths_and_duplicate_names(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            source_path = Path(directory, "runtime-source.json")
            source_path.write_text(
                json.dumps(
                    {
                        "schema_version": 1,
                        "arch": "x64",
                        "files": [
                            {
                                "name": "../vcruntime140.dll",
                                "size": 100,
                                "sha256": "a" * 64,
                            }
                        ],
                    }
                ),
                encoding="utf-8",
            )

            path_result = checker.validate(
                root, "x64", runtime_source=source_path
            )

            self.assertFalse(path_result["passed"])
            self.assertTrue(
                any("must be a VC runtime basename" in error
                    for error in path_result["errors"])
            )

            write_runtime_source(
                source_path, root, "x64", []
            )
            manifest = json.loads(source_path.read_text(encoding="utf-8"))
            manifest["files"] = [
                {
                    "name": "vcruntime140.dll",
                    "size": 1,
                    "sha256": "a" * 64,
                },
                {
                    "name": "VCRUNTIME140.dll",
                    "size": 1,
                    "sha256": "a" * 64,
                },
            ]
            source_path.write_text(json.dumps(manifest), encoding="utf-8")

            duplicate_result = checker.validate(
                root, "x64", runtime_source=source_path
            )

            self.assertFalse(duplicate_result["passed"])
            self.assertTrue(
                any("duplicate VC runtime name" in error
                    for error in duplicate_result["errors"])
            )

    def test_rejects_runtime_source_schema_and_digest_format_errors(self):
        for field, value, expected in (
            ("schema_version", True, "schema_version must be 1"),
            ("sha256", "not-a-sha256", "must contain 64 hex digits"),
        ):
            with self.subTest(field=field):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory)
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    source_path = Path(directory, "runtime-source.json")
                    write_runtime_source(source_path, root, "x64", [])
                    manifest = json.loads(source_path.read_text(encoding="utf-8"))
                    if field == "schema_version":
                        manifest[field] = value
                    else:
                        manifest["files"] = [
                            {"name": "vcruntime140.dll", "size": 1, "sha256": value}
                        ]
                    source_path.write_text(json.dumps(manifest), encoding="utf-8")

                    result = checker.validate(
                        root, "x64", runtime_source=source_path
                    )

                    self.assertFalse(result["passed"])
                    self.assertTrue(
                        any(expected in error for error in result["errors"]),
                        result["errors"],
                    )

    def test_rejects_wrong_architecture_vc_runtime_in_source_manifest(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            arm64 = checker.EXPECTED_MACHINES["arm64"]
            write_bundle(root, arm64, arch="arm64")
            (root / "FluxoraHelperService.exe").write_bytes(
                fake_pe(arm64, imports=("vcruntime140.dll",))
            )
            runtime = root / "vcruntime140.dll"
            runtime.write_bytes(fake_pe(0x01C4))
            source_path = Path(directory, "runtime-source.json")
            write_runtime_source(source_path, root, "arm64", [runtime.name])

            result = checker.validate(
                root, "arm64", runtime_source=source_path
            )

            self.assertFalse(result["passed"])
            self.assertFalse(result["vc_runtime_source"]["verified"])
            self.assertTrue(
                any(
                    "wrong PE architecture for VC runtime source manifest file "
                    "vcruntime140.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_rejects_arm32_vc_runtime_and_missing_transitive_vc_import(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(
                root,
                checker.EXPECTED_MACHINES["arm64"],
                arch="arm64",
            )
            (root / "FluxoraHelperService.exe").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["arm64"],
                    imports=("vcruntime140.dll",),
                )
            )
            (root / "vcruntime140.dll").write_bytes(
                fake_pe(0x01C4)
            )
            (root / "msvcp140.dll").write_bytes(
                fake_pe(0x01C4, imports=("VCRUNTIME140_APP.dll",))
            )

            result = checker.validate(root, "arm64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "wrong PE architecture for vcruntime140.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )
            self.assertTrue(
                any(
                    "wrong PE architecture for msvcp140.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )
            self.assertTrue(
                any(
                    "missing imported VC runtime at bundle root: "
                    "VCRUNTIME140_APP.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_rejects_missing_imported_vc_runtime(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            (root / "Fluxora.exe").write_bytes(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    imports=("vcruntime140_1.dll",),
                )
            )

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "missing imported VC runtime at bundle root: "
                    "vcruntime140_1.dll" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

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

    def test_distinguishes_arm64ec_and_rejects_it_as_native_arm64(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(
                root,
                checker.EXPECTED_MACHINES["arm64"],
                arch="arm64",
            )
            (root / "compat.dll").write_bytes(fake_pe(0xA641))

            result = checker.validate(root, "arm64")

            self.assertFalse(result["passed"])
            pe_file = next(item for item in result["pe_files"] if item["path"] == "compat.dll")
            self.assertEqual(pe_file["machine_name"], "arm64ec")
            self.assertTrue(
                any(
                    "wrong PE architecture for compat.dll: 0xa641" in error
                    for error in result["errors"]
                ),
                result["errors"],
            )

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
            (root / "FluxoraCore.exe").write_bytes(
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
                    "FluxoraCore.exe",
                },
            )
            self.assertTrue(
                all(item["matched"] for item in result["comparison"]["files"])
            )

    def test_compares_every_installer_payload_file_with_release_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            release = Path(directory, "Release")
            payload = Path(directory, "extracted", "app")
            release.mkdir()
            payload.mkdir(parents=True)
            write_bundle(release, checker.EXPECTED_MACHINES["x64"])
            (release / "Fluxora.exe").write_bytes(
                fake_pe(checker.EXPECTED_MACHINES["x64"])
            )
            (release / "installer-note.txt").write_text(
                "included by the recursive installer file rule", encoding="utf-8"
            )
            for path in release.rglob("*"):
                if path.is_file():
                    target = payload / path.relative_to(release)
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(path.read_bytes())

            result = checker.validate(payload, "x64", compare_to=release)

            self.assertTrue(result["passed"], result["errors"])
            self.assertTrue(result["comparison"]["passed"])
            self.assertEqual(
                {item["path"] for item in result["comparison"]["files"]},
                {
                    checker.MANIFEST_PATH,
                    "data/app.so",
                    "sqlite3.dll",
                    "Fluxora.exe",
                    "installer-note.txt",
                },
            )
            self.assertTrue(
                all(item["matched"] for item in result["comparison"]["files"])
            )

    def test_rejects_installer_payload_file_mismatch_missing_and_extra_files(self):
        with tempfile.TemporaryDirectory() as directory:
            release = Path(directory, "Release")
            payload = Path(directory, "extracted", "app")
            release.mkdir()
            payload.mkdir(parents=True)
            write_bundle(release, checker.EXPECTED_MACHINES["x64"])
            for path in release.rglob("*"):
                if path.is_file():
                    target = payload / path.relative_to(release)
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(path.read_bytes())
            (release / "version.txt").write_text("expected", encoding="utf-8")
            (payload / "version.txt").write_text("altered", encoding="utf-8")
            (release / "missing.txt").write_text("expected", encoding="utf-8")
            (payload / "extra.txt").write_text("unexpected", encoding="utf-8")

            result = checker.validate(payload, "x64", compare_to=release)

            self.assertFalse(result["passed"])
            self.assertFalse(result["comparison"]["passed"])
            self.assertTrue(
                any("SHA-256 mismatch: version.txt" in error
                    for error in result["comparison"]["errors"])
            )
            self.assertIn(
                "comparison payload is missing: missing.txt",
                result["comparison"]["errors"],
            )
            self.assertIn(
                "comparison Release directory is missing: extra.txt",
                result["comparison"]["errors"],
            )

    def test_fails_zip_release_comparison_for_pe_mismatch_and_missing_file(self):
        for path, missing in (("sqlite3.dll", False), ("FluxoraCore.exe", True)):
            with self.subTest(path=path, missing=missing):
                with tempfile.TemporaryDirectory() as directory:
                    root = Path(directory, "Release")
                    root.mkdir()
                    write_bundle(root, checker.EXPECTED_MACHINES["x64"])
                    (root / "FluxoraCore.exe").write_bytes(
                        fake_pe(checker.EXPECTED_MACHINES["x64"])
                    )
                    archive_path = Path(directory, "portable.zip")
                    zip_bundle(root, archive_path)
                    target = root / path
                    if missing:
                        target.unlink()
                    else:
                        target.write_bytes(
                            fake_pe(
                                checker.EXPECTED_MACHINES["x64"],
                                imports=("KERNEL32.dll",),
                            )
                        )

                    result = checker.validate(
                        archive_path, "x64", compare_to=root
                    )

                    self.assertFalse(result["passed"])
                    self.assertFalse(result["comparison"]["passed"])
                    expected = (
                        f"comparison Release directory is missing: {path}"
                        if missing
                        else f"comparison SHA-256 mismatch: {path}"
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
                    "invalid PE file sqlite3.dll" in error
                    for error in result["errors"]
                )
            )

    def test_malformed_import_name_outside_raw_section_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["x64"])
            malformed = bytearray(
                fake_pe(
                    checker.EXPECTED_MACHINES["x64"],
                    imports=("KERNEL32.dll",),
                )
            )
            # Point the import descriptor beyond the section's raw bytes. The
            # parser must not accept unrelated trailing file bytes as a name.
            section_offset = 0x80 + 24 + 240
            raw_offset = struct.unpack_from("<I", malformed, section_offset + 20)[0]
            struct.pack_into("<I", malformed, raw_offset + 0x20 + 12, 0x1400)
            (root / "Fluxora.exe").write_bytes(malformed)

            result = checker.validate(root, "x64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "invalid PE file Fluxora.exe" in error
                    and (
                        "outside section data" in error
                        or "outside PE sections" in error
                    )
                    for error in result["errors"]
                ),
                result["errors"],
            )

    def test_rejects_machine_and_optional_header_format_mismatch(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            write_bundle(root, checker.EXPECTED_MACHINES["arm64"], arch="arm64")
            malformed = bytearray(fake_pe(checker.EXPECTED_MACHINES["arm64"]))
            optional_offset = 0x80 + 24
            struct.pack_into("<H", malformed, optional_offset, 0x10B)
            (root / "Fluxora.exe").write_bytes(malformed)

            result = checker.validate(root, "arm64")

            self.assertFalse(result["passed"])
            self.assertTrue(
                any(
                    "PE machine 0xaa64 conflicts with optional-header magic"
                    in error
                    for error in result["errors"]
                ),
                result["errors"],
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
