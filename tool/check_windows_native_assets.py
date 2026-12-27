"""Validate Windows bundles without launching them.

The check follows Flutter's NativeAssetsManifest.json and verifies that each
Windows native asset is present beside the executable with the expected PE
architecture. It also rejects Android ELF libraries accidentally copied into
the Windows bundle while allowing Flutter's normal data/app.so AOT library.
"""

import argparse
from contextlib import contextmanager
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path, PurePosixPath
from pathlib import PureWindowsPath
import re
import struct
import sys
import zipfile
import zlib


EXPECTED_MACHINES = {"x64": 0x8664, "arm64": 0xAA64}
MANIFEST_PATH = "data/flutter_assets/NativeAssetsManifest.json"
SQLITE_ASSET_ID = "package:sqlite3/src/ffi/libsqlite3.g.dart"
SQLITE_ASSET_PATH = "sqlite3.dll"
MAX_MANIFEST_BYTES = 4 * 1024 * 1024
READ_CHUNK_BYTES = 64 * 1024
PE_MACHINE_NAMES = {
    0x014C: "x86",
    0x01C4: "armnt",
    0x8664: "x64",
    0xAA64: "arm64",
    0xA641: "arm64ec",
    0xA64E: "arm64x",
}
PE32_MACHINES = {0x014C, 0x01C0, 0x01C2, 0x01C4}
PE32_PLUS_MACHINES = {0x8664, 0xAA64, 0xA641, 0xA64E}
VC_RUNTIME_IMPORT = re.compile(
    r"^(?:vcruntime|msvcp|concrt|vccorlib|vcamp)140(?:_[a-z0-9]+)*\.dll$",
    re.IGNORECASE,
)
# dartjni.dll can be loaded without a JVM; keep this one optional delay-load
# edge explicit instead of allowing every missing jvm.dll import.
OPTIONAL_DELAY_IMPORTS = {("dartjni.dll", "jvm.dll")}
WINDOWS_SYSTEM_DLLS = frozenset(
    {
        "advapi32.dll",
        "bcrypt.dll",
        "bcryptprimitives.dll",
        "comctl32.dll",
        "crypt32.dll",
        "d3d9.dll",
        "dbghelp.dll",
        "dwmapi.dll",
        "dxgi.dll",
        "gdi32.dll",
        "imm32.dll",
        "iphlpapi.dll",
        "kernel32.dll",
        "ntdll.dll",
        "ole32.dll",
        "oleacc.dll",
        "oleaut32.dll",
        "opengl32.dll",
        "propsys.dll",
        "psapi.dll",
        "rasapi32.dll",
        "rpcrt4.dll",
        "shell32.dll",
        "shlwapi.dll",
        "uiautomationcore.dll",
        "user32.dll",
        "version.dll",
        "wininet.dll",
        "winmm.dll",
        "ws2_32.dll",
    }
)


def _is_windows_system_import(import_name):
    name = PureWindowsPath(import_name).name.casefold()
    return name.startswith(("api-ms-", "ext-ms-")) or name in WINDOWS_SYSTEM_DLLS


def _normalise(path):
    value = str(path).replace("\\", "/")
    windows_path = PureWindowsPath(value)
    relative_path = PurePosixPath(value)
    if (
        not value
        or value.startswith("/")
        or windows_path.is_absolute()
        or windows_path.root
        or windows_path.drive
        or ".." in relative_path.parts
        or relative_path.as_posix() in {"", "."}
    ):
        raise ValueError(f"Invalid bundle path: {value}")
    return relative_path.as_posix()


@dataclass(frozen=True)
class _BundleEntry:
    path: str
    size: int
    source: Path | zipfile.ZipInfo
    archive: zipfile.ZipFile | None = None

    def read(self, offset=0, size=None):
        if isinstance(self.source, Path):
            with self.source.open("rb") as stream:
                stream.seek(offset)
                return stream.read(size)

        if self.archive is None:
            raise ValueError(f"ZIP reader is unavailable for {self.path}")
        with self.archive.open(self.source) as stream:
            if offset:
                stream.seek(offset)
            return stream.read(size)


@contextmanager
def _bundle_entries(bundle):
    bundle = Path(bundle)
    entries = {}
    folded_paths = {}
    windows_paths = {}

    def add(relative, source, size, archive=None):
        folded = relative.casefold()
        previous = folded_paths.get(folded)
        if previous is not None:
            raise ValueError(
                "Duplicate or case-conflicting Windows bundle paths: "
                f"{previous} and {relative}"
            )
        folded_paths[folded] = relative
        entries[relative] = _BundleEntry(relative, size, source, archive)

    def check_case_paths(relative):
        parts = relative.split("/")
        for index in range(len(parts)):
            prefix = "/".join(parts[: index + 1])
            windows_key = "/".join(
                part.rstrip(" .").casefold() for part in parts[: index + 1]
            )
            if any(not part.rstrip(" .") for part in parts[: index + 1]):
                raise ValueError(f"Invalid Windows bundle path: {prefix}")
            previous = windows_paths.get(windows_key)
            if previous is not None and previous != prefix:
                raise ValueError(
                    "Duplicate or case-conflicting Windows bundle paths "
                    "(including Windows-normalized aliases): "
                    f"{previous} and {prefix}"
                )
            windows_paths[windows_key] = prefix

    if bundle.is_dir():
        for path in bundle.rglob("*"):
            relative = _normalise(path.relative_to(bundle))
            if path.is_symlink():
                raise ValueError(f"Symbolic links are not allowed in bundle: {relative}")
            check_case_paths(relative)
            if path.is_file():
                add(relative, path, path.stat().st_size)
        yield entries
        return

    if not bundle.is_file():
        raise ValueError(f"Expected a directory or ZIP bundle: {bundle}")

    try:
        archive = zipfile.ZipFile(bundle)
    except (OSError, zipfile.BadZipFile) as error:
        raise ValueError(f"Expected a readable ZIP bundle: {bundle}: {error}") from error

    with archive:
        seen_members = set()
        for item in archive.infolist():
            # Validate directory entries too so traversal paths cannot hide
            # behind an otherwise unused ZIP member.
            raw_path = item.filename[:-1] if item.is_dir() else item.filename
            relative = _normalise(raw_path)
            check_case_paths(relative)
            folded = relative.casefold()
            if folded in seen_members:
                raise ValueError(
                    "Duplicate or case-conflicting Windows bundle paths: "
                    f"{relative}"
                )
            seen_members.add(folded)
            if item.is_dir():
                continue
            add(relative, item, item.file_size, archive)

        # Read in bounded chunks to validate ZIP CRCs without retaining whole
        # release payloads in memory. Key file contents are read separately.
        bad_member = archive.testzip()
        if bad_member is not None:
            raise ValueError(f"Corrupt ZIP member: {bad_member}")
        yield entries


def _pe_machine(entry):
    try:
        return _parse_pe(entry)["machine"]
    except ValueError:
        return None


def _read_exact(entry, offset, size, label):
    if offset < 0 or size < 0 or offset + size > entry.size:
        raise ValueError(f"invalid {label} bounds")
    data = entry.read(offset, size)
    if len(data) != size:
        raise ValueError(f"truncated {label}")
    return data


def _parse_pe(entry):
    """Read the PE machine and normal/delay-load import names without loading it."""
    dos_header = _read_exact(entry, 0, 64, "DOS header")
    if dos_header[:2] != b"MZ":
        raise ValueError("missing MZ signature")
    pe_offset = struct.unpack_from("<I", dos_header, 0x3C)[0]
    coff = _read_exact(entry, pe_offset, 24, "PE/COFF header")
    if coff[:4] != b"PE\0\0":
        raise ValueError("missing PE signature")
    machine, section_count, _, _, _, optional_size, _ = struct.unpack_from(
        "<HHIIIHH", coff, 4
    )
    if not section_count:
        raise ValueError("PE has no sections")
    optional_offset = pe_offset + 24
    optional = _read_exact(entry, optional_offset, optional_size, "optional header")
    if len(optional) < 2:
        raise ValueError("truncated optional header")
    magic = struct.unpack_from("<H", optional, 0)[0]
    if magic == 0x10B:
        directory_count_offset = 92
        directory_offset = 96
        image_base_offset = 28
        image_base_size = 4
    elif magic == 0x20B:
        directory_count_offset = 108
        directory_offset = 112
        image_base_offset = 24
        image_base_size = 8
    else:
        raise ValueError(f"unsupported optional-header magic 0x{magic:04x}")
    if (
        (machine in PE32_MACHINES and magic != 0x10B)
        or (machine in PE32_PLUS_MACHINES and magic != 0x20B)
    ):
        raise ValueError(
            f"PE machine 0x{machine:04x} conflicts with optional-header magic "
            f"0x{magic:04x}"
        )
    if optional_size < directory_count_offset + 4:
        raise ValueError("optional header is too short for data directories")
    section_offset = optional_offset + optional_size
    section_bytes = _read_exact(
        entry, section_offset, section_count * 40, "section table"
    )
    sections = []
    for index in range(section_count):
        section = section_bytes[index * 40 : (index + 1) * 40]
        virtual_size, virtual_address, raw_size, raw_offset = struct.unpack_from(
            "<IIII", section, 8
        )
        if raw_size and raw_offset + raw_size > entry.size:
            raise ValueError("section extends beyond file")
        sections.append(
            (virtual_address, max(virtual_size, raw_size), raw_offset, raw_size)
        )

    def rva_to_location(rva, size, label):
        for virtual_address, virtual_size, raw_offset, raw_size in sections:
            if virtual_address <= rva and rva + size <= virtual_address + virtual_size:
                relative = rva - virtual_address
                if relative + size > raw_size:
                    raise ValueError(f"{label} points outside section data")
                offset = raw_offset + relative
                if offset + size > entry.size:
                    raise ValueError(f"{label} extends beyond file")
                return offset, raw_size - relative
        raise ValueError(f"{label} points outside PE sections")

    def rva_to_offset(rva, size, label):
        return rva_to_location(rva, size, label)[0]

    def read_c_string(rva, label):
        offset, available = rva_to_location(rva, 1, label)
        data = _read_exact(entry, offset, min(512, available), label)
        terminator = data.find(b"\0")
        if terminator < 0:
            raise ValueError(f"{label} is not terminated within PE section data")
        try:
            return data[:terminator].decode("ascii")
        except UnicodeDecodeError as error:
            raise ValueError(f"{label} is not ASCII") from error

    directory_count = struct.unpack_from(
        "<I", optional, directory_count_offset
    )[0]
    imports = set()
    delay_imports = set()
    image_base = (
        struct.unpack_from("<I", optional, image_base_offset)[0]
        if image_base_size == 4
        else struct.unpack_from("<Q", optional, image_base_offset)[0]
    )
    for directory_index, descriptor_size, delayed in ((1, 20, False), (13, 32, True)):
        if directory_count <= directory_index:
            continue
        directory_entry = directory_offset + directory_index * 8
        if optional_size < directory_entry + 8:
            raise ValueError("optional header truncates import data directory")
        directory_rva, directory_size = struct.unpack_from(
            "<II", optional, directory_entry
        )
        if directory_rva == 0 and directory_size == 0:
            continue
        if directory_rva == 0 or directory_size < descriptor_size:
            raise ValueError(
                f"invalid {'delay-' if delayed else ''}import directory"
            )
        descriptor_count = directory_size // descriptor_size
        terminated = False
        for index in range(descriptor_count):
            descriptor_rva = directory_rva + index * descriptor_size
            descriptor_offset = rva_to_offset(
                descriptor_rva, descriptor_size, "import descriptor"
            )
            descriptor = _read_exact(
                entry, descriptor_offset, descriptor_size, "import descriptor"
            )
            if not any(descriptor):
                terminated = True
                break
            if delayed:
                attributes, name_pointer = struct.unpack_from("<II", descriptor, 0)
                if attributes & 1:
                    name_rva = name_pointer
                else:
                    if name_pointer < image_base:
                        raise ValueError("invalid delay-import DLL address")
                    name_rva = name_pointer - image_base
            else:
                name_rva = struct.unpack_from("<I", descriptor, 12)[0]
            if not name_rva:
                raise ValueError("import descriptor has no DLL name")
            imported_name = read_c_string(name_rva, "import DLL name")
            (delay_imports if delayed else imports).add(imported_name)
        if not terminated:
            raise ValueError(
                f"{'delay-' if delayed else ''}import directory has no terminator"
            )
    return {
        "machine": machine,
        "imports": sorted(imports, key=str.casefold),
        "delay_imports": sorted(delay_imports, key=str.casefold),
    }


def _native_assets(manifest, arch):
    if not isinstance(manifest, dict):
        raise ValueError("NativeAssetsManifest.json must contain an object")
    native_assets = manifest.get("native-assets")
    if not isinstance(native_assets, dict):
        raise ValueError("NativeAssetsManifest.json has no native-assets map")
    target = f"windows_{arch}"
    asset_map = native_assets.get(target)
    if asset_map is None:
        raise ValueError(f"NativeAssetsManifest.json has no {target} target")
    if not isinstance(asset_map, dict):
        raise ValueError("Windows native-assets entry is not an object")
    assets = []
    for asset_id, location in asset_map.items():
        if not isinstance(location, list) or len(location) != 2:
            raise ValueError(f"Invalid native asset location for {asset_id}")
        kind, value = location
        if not isinstance(value, str):
            raise ValueError(f"Unsupported native asset location for {asset_id}")
        if not isinstance(kind, str):
            raise ValueError(f"Unsupported native asset kind for {asset_id}")
        if kind == "absolute":
            # Packaged absolute assets are installed beside the executable.
            # Reject paths that could escape the bundle or embed a build path.
            try:
                relative_path = _normalise(value)
            except ValueError as error:
                raise ValueError(
                    f"Invalid bundled asset path for {asset_id}"
                ) from error
            assets.append({"id": asset_id, "kind": kind, "path": relative_path})
        elif kind in {"system", "process", "executable"}:
            # These link modes are intentionally resolved by the OS or already
            # linked into the executable/process, so they have no bundle file.
            assets.append({"id": asset_id, "kind": kind, "path": value})
        else:
            raise ValueError(f"Unsupported native asset location for {asset_id}")
    return sorted(assets, key=lambda asset: (asset["kind"], asset["id"]))


def _validate_entries(entries, bundle, arch, runtime_source=None):
    errors = []
    manifest = None
    manifest_entry = entries.get(MANIFEST_PATH)
    if manifest_entry is None:
        errors.append(f"missing {MANIFEST_PATH}")
    elif manifest_entry.size > MAX_MANIFEST_BYTES:
        errors.append(
            f"{MANIFEST_PATH} exceeds the {MAX_MANIFEST_BYTES}-byte size limit"
        )
    else:
        try:
            manifest = json.loads(
                manifest_entry.read(0, manifest_entry.size).decode("utf-8")
            )
        except (UnicodeDecodeError, json.JSONDecodeError) as error:
            errors.append(f"invalid {MANIFEST_PATH}: {error}")

    native_assets = []
    if manifest is not None:
        try:
            native_assets = _native_assets(manifest, arch)
        except ValueError as error:
            errors.append(str(error))

    sqlite_asset = next(
        (asset for asset in native_assets if asset["id"] == SQLITE_ASSET_ID),
        None,
    )
    if sqlite_asset is None:
        errors.append(f"missing required SQLite native asset entry: {SQLITE_ASSET_ID}")
    elif (
        sqlite_asset["kind"] != "absolute"
        or sqlite_asset["path"] != SQLITE_ASSET_PATH
    ):
        errors.append(
            "SQLite native asset is not bundled beside the executable as "
            f"{SQLITE_ASSET_PATH}"
        )

    expected_machine = EXPECTED_MACHINES[arch]
    native_results = []
    for asset in native_assets:
        result = dict(asset)
        if asset["kind"] != "absolute":
            result.update(present=None, pe_machine=None)
            native_results.append(result)
            continue
        relative = asset["path"]
        entry = entries.get(relative)
        result.update(present=entry is not None)
        if entry is None:
            errors.append(f"missing native asset: {relative}")
        else:
            machine = _pe_machine(entry)
            result["pe_machine"] = f"0x{machine:04x}" if machine is not None else None
            if machine != expected_machine:
                errors.append(
                    f"wrong PE architecture for {relative}: "
                    f"{result['pe_machine'] or 'not a PE'}; "
                    f"expected 0x{expected_machine:04x}"
                )
        native_results.append(result)

    root_entries = {
        path.casefold(): entry
        for path, entry in entries.items()
        if "/" not in path
    }
    pe_results = []
    vc_imports = {}
    optional_delay_imports = {}
    for path, entry in entries.items():
        if PurePosixPath(path).suffix.casefold() not in {".dll", ".exe"}:
            continue
        try:
            pe = _parse_pe(entry)
        except ValueError as error:
            errors.append(f"invalid PE file {path}: {error}")
            pe_results.append(
                {
                    "path": path,
                    "machine": None,
                    "imports": [],
                    "delay_imports": [],
                    "valid": False,
                }
            )
            continue
        machine = pe["machine"]
        machine_name = PE_MACHINE_NAMES.get(machine)
        pe_results.append(
            {
                "path": path,
                "machine": f"0x{machine:04x}",
                "machine_name": machine_name,
                "imports": pe["imports"],
                "delay_imports": pe["delay_imports"],
                "valid": True,
            }
        )
        if machine != expected_machine:
            errors.append(
                f"wrong PE architecture for {path}: "
                f"0x{machine:04x}; expected 0x{expected_machine:04x}"
            )
        for imported_name in pe["imports"]:
            imported_file = PureWindowsPath(imported_name).name
            key = imported_file.casefold()
            if (path.casefold(), key) in OPTIONAL_DELAY_IMPORTS:
                errors.append(
                    f"delay-only import must not be a normal import: "
                    f"{imported_file} (required by {path})"
                )
            elif VC_RUNTIME_IMPORT.fullmatch(imported_file):
                vc_imports.setdefault(
                    key,
                    {
                        "name": imported_file,
                        "required_by": [],
                    },
                )
                vc_imports[key]["required_by"].append(path)
            elif not _is_windows_system_import(imported_name) and key not in root_entries:
                errors.append(
                    f"missing non-system import at bundle root: {imported_file} "
                    f"(required by {path})"
                )

        for imported_name in pe["delay_imports"]:
            imported_file = PureWindowsPath(imported_name).name
            key = imported_file.casefold()
            if VC_RUNTIME_IMPORT.fullmatch(imported_file):
                vc_imports.setdefault(
                    key,
                    {
                        "name": imported_file,
                        "required_by": [],
                    },
                )
                vc_imports[key]["required_by"].append(path)
            elif _is_windows_system_import(imported_name) or key in root_entries:
                continue
            elif (path.casefold(), key) in OPTIONAL_DELAY_IMPORTS:
                optional_delay_imports.setdefault(
                    key,
                    {"name": imported_file, "required_by": []},
                )["required_by"].append(path)
            else:
                errors.append(
                    f"missing non-system delay import at bundle root: "
                    f"{imported_file} (required by {path})"
                )

    source_checks = {}
    if runtime_source is not None:
        for key, source in sorted(runtime_source.items()):
            entry = root_entries.get(key)
            if entry is None:
                source_checks[key] = False
                errors.append(
                    f"VC runtime source manifest file is missing from bundle: "
                    f"{source['name']}"
                )
                continue
            try:
                machine = _parse_pe(entry)["machine"]
            except ValueError as error:
                source_checks[key] = False
                errors.append(
                    f"invalid VC runtime source manifest file {source['name']}: "
                    f"{error}"
                )
                continue
            source_checks[key] = True
            if machine != expected_machine:
                source_checks[key] = False
                errors.append(
                    f"wrong PE architecture for VC runtime source manifest file "
                    f"{source['name']}: 0x{machine:04x}; "
                    f"expected 0x{expected_machine:04x}"
                )
            if entry.size != source["size"]:
                source_checks[key] = False
                errors.append(
                    f"VC runtime size differs from trusted source: {source['name']}"
                )
            if _sha256(entry) != source["sha256"]:
                source_checks[key] = False
                errors.append(
                    f"VC runtime SHA-256 differs from trusted source: {source['name']}"
                )

    vc_runtime_results = []
    for key, runtime in sorted(vc_imports.items()):
        entry = root_entries.get(key)
        result = {
            "name": runtime["name"],
            "required_by": sorted(set(runtime["required_by"])),
            "present": entry is not None,
            "machine": None,
            "source_verified": (
                None if runtime_source is None else source_checks.get(key, False)
            ),
        }
        source = runtime_source.get(key) if runtime_source is not None else None
        if runtime_source is not None and source is None:
            errors.append(
                f"VC runtime source manifest is missing imported runtime: "
                f"{runtime['name']}"
            )
        if entry is None:
            errors.append(
                f"missing imported VC runtime at bundle root: {runtime['name']} "
                f"(required by {', '.join(result['required_by'])})"
            )
        else:
            try:
                machine = _parse_pe(entry)["machine"]
            except ValueError as error:
                errors.append(
                    f"invalid imported VC runtime {runtime['name']}: {error}"
                )
            else:
                result["machine"] = f"0x{machine:04x}"
                if machine != expected_machine:
                    errors.append(
                        f"wrong PE architecture for imported VC runtime "
                        f"{runtime['name']}: 0x{machine:04x}; "
                        f"expected 0x{expected_machine:04x}"
                    )
                if source is not None:
                    result["source_sha256"] = source["sha256"]
        vc_runtime_results.append(result)
    optional_delay_results = [
        {
            "name": item["name"],
            "required_by": sorted(set(item["required_by"])),
        }
        for item in sorted(
            optional_delay_imports.values(),
            key=lambda value: value["name"].casefold(),
        )
    ]

    elf_paths = []
    for path, entry in entries.items():
        if entry.read(0, 4) == b"\x7fELF":
            elf_paths.append(path)
    unexpected_elf = [
        path for path in elf_paths if path.casefold() != "data/app.so"
    ]
    if unexpected_elf:
        errors.append(
            "unexpected ELF files in Windows bundle: "
            + ", ".join(sorted(unexpected_elf))
        )
    aot_entry = entries.get("data/app.so")
    if aot_entry is None:
        errors.append("missing Flutter AOT library: data/app.so")
    elif aot_entry.read(0, 4) != b"\x7fELF":
        errors.append("data/app.so is not an ELF Flutter AOT library")

    return {
        "bundle": str(Path(bundle)),
        "arch": arch,
        "manifest": manifest_entry is not None,
        "native_assets": native_results,
        "pe_files": sorted(pe_results, key=lambda item: item["path"].casefold()),
        "vc_runtime_imports": vc_runtime_results,
        "vc_runtime_source": (
            None
            if runtime_source is None
            else {
                "arch": arch,
                "files": [
                    {
                        "name": source["name"],
                        "size": source["size"],
                        "sha256": source["sha256"],
                    }
                    for _, source in sorted(runtime_source.items())
                ],
                "verified": all(source_checks.values())
                and all(key in runtime_source for key in vc_imports),
            }
        ),
        "optional_delay_imports": optional_delay_results,
        "elf_files": sorted(elf_paths),
        "unexpected_elf": sorted(unexpected_elf),
        "passed": not errors,
        "errors": errors,
    }


def _sha256(entry):
    digest = hashlib.sha256()
    if isinstance(entry.source, Path):
        stream_context = entry.source.open("rb")
    else:
        if entry.archive is None:
            raise ValueError(f"ZIP reader is unavailable for {entry.path}")
        stream_context = entry.archive.open(entry.source)
    with stream_context as stream:
        while chunk := stream.read(READ_CHUNK_BYTES):
            digest.update(chunk)
    return digest.hexdigest()


def _compare_zip_to_directory(zip_entries, release_directory, native_assets):
    if not Path(release_directory).is_dir():
        return {
            "passed": False,
            "files": [],
            "errors": ["comparison target must be a Release directory"],
        }
    try:
        with _bundle_entries(release_directory) as release_entries:
            paths = {MANIFEST_PATH, "data/app.so"}
            paths.update(
                asset["path"]
                for asset in native_assets
                if asset["kind"] == "absolute"
            )
            paths.update(
                path
                for path in set(zip_entries) | set(release_entries)
                if PurePosixPath(path).suffix.casefold() in {".dll", ".exe"}
            )
            files = []
            errors = []
            for path in sorted(paths):
                zip_entry = zip_entries.get(path)
                release_entry = release_entries.get(path)
                if zip_entry is None:
                    errors.append(f"comparison ZIP is missing: {path}")
                    continue
                if release_entry is None:
                    errors.append(f"comparison Release directory is missing: {path}")
                    continue
                zip_hash = _sha256(zip_entry)
                release_hash = _sha256(release_entry)
                matched = zip_hash == release_hash
                files.append(
                    {
                        "path": path,
                        "zip_sha256": zip_hash,
                        "release_sha256": release_hash,
                        "matched": matched,
                    }
                )
                if not matched:
                    errors.append(f"comparison SHA-256 mismatch: {path}")
            return {"passed": not errors, "files": files, "errors": errors}
    except (
        OSError,
        RuntimeError,
        EOFError,
        ValueError,
        zipfile.BadZipFile,
        zlib.error,
    ) as error:
        return {
            "passed": False,
            "files": [],
            "errors": [f"cannot compare Release directory: {error}"],
        }


def _compare_directory_to_directory(payload_entries, release_directory):
    if not Path(release_directory).is_dir():
        return {
            "passed": False,
            "files": [],
            "errors": ["comparison target must be a Release directory"],
        }
    try:
        with _bundle_entries(release_directory) as release_entries:
            files = []
            errors = []
            payload_paths = set(payload_entries)
            release_paths = set(release_entries)
            for path in sorted(payload_paths - release_paths):
                errors.append(f"comparison Release directory is missing: {path}")
            for path in sorted(release_paths - payload_paths):
                errors.append(f"comparison payload is missing: {path}")
            for path in sorted(payload_paths & release_paths):
                payload_hash = _sha256(payload_entries[path])
                release_hash = _sha256(release_entries[path])
                matched = payload_hash == release_hash
                files.append(
                    {
                        "path": path,
                        "payload_sha256": payload_hash,
                        "release_sha256": release_hash,
                        "matched": matched,
                    }
                )
                if not matched:
                    errors.append(f"comparison SHA-256 mismatch: {path}")
            return {"passed": not errors, "files": files, "errors": errors}
    except (
        OSError,
        RuntimeError,
        EOFError,
        ValueError,
        zipfile.BadZipFile,
        zlib.error,
    ) as error:
        return {
            "passed": False,
            "files": [],
            "errors": [f"cannot compare Release directory: {error}"],
        }


def _load_runtime_source(path, arch):
    try:
        manifest = json.loads(Path(path).read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        raise ValueError(f"cannot read JSON: {error}") from error
    if not isinstance(manifest, dict) or set(manifest) != {
        "schema_version",
        "arch",
        "files",
    }:
        raise ValueError("manifest must contain only schema_version, arch, and files")
    if (
        type(manifest["schema_version"]) is not int
        or manifest["schema_version"] != 1
    ):
        raise ValueError("schema_version must be 1")
    if not isinstance(manifest["arch"], str) or manifest["arch"] != arch:
        raise ValueError(
            f"architecture mismatch: manifest={manifest['arch']!r}, "
            f"bundle={arch!r}"
        )
    files = manifest["files"]
    if not isinstance(files, list):
        raise ValueError("files must be an array")

    runtimes = {}
    for index, item in enumerate(files):
        if not isinstance(item, dict) or set(item) != {"name", "size", "sha256"}:
            raise ValueError(
                f"files[{index}] must contain only name, size, and sha256"
            )
        name = item["name"]
        if (
            not isinstance(name, str)
            or not name
            or PureWindowsPath(name).name != name
            or PurePosixPath(name).name != name
            or not VC_RUNTIME_IMPORT.fullmatch(name)
        ):
            raise ValueError(f"files[{index}].name must be a VC runtime basename")
        if (
            not isinstance(item["size"], int)
            or isinstance(item["size"], bool)
            or item["size"] <= 0
        ):
            raise ValueError(f"files[{index}].size must be a positive integer")
        sha256 = item["sha256"]
        if not isinstance(sha256, str) or not re.fullmatch(
            r"[0-9a-fA-F]{64}", sha256
        ):
            raise ValueError(f"files[{index}].sha256 must contain 64 hex digits")
        key = name.casefold()
        if key in runtimes:
            raise ValueError(f"duplicate VC runtime name: {name}")
        runtimes[key] = {
            "name": name,
            "size": item["size"],
            "sha256": sha256.lower(),
        }
    return runtimes


def validate(bundle, arch, *, compare_to=None, runtime_source=None):
    if arch not in EXPECTED_MACHINES:
        return {
            "bundle": str(Path(bundle)),
            "arch": arch,
            "manifest": False,
            "native_assets": [],
            "pe_files": [],
            "vc_runtime_imports": [],
            "vc_runtime_source": None,
            "optional_delay_imports": [],
            "elf_files": [],
            "unexpected_elf": [],
            "passed": False,
            "errors": [f"unsupported Windows architecture: {arch}"],
        }
    source_errors = []
    if runtime_source is None:
        source = None
    else:
        try:
            source = _load_runtime_source(runtime_source, arch)
        except ValueError as error:
            source = None
            source_errors.append(f"invalid VC runtime source manifest: {error}")
    try:
        with _bundle_entries(bundle) as entries:
            result = _validate_entries(entries, bundle, arch, source)
            if source_errors:
                result["passed"] = False
                result["errors"].extend(source_errors)
            if compare_to is None:
                return result
            if Path(bundle).is_dir():
                if not result["passed"]:
                    result["comparison"] = {
                        "passed": False,
                        "files": [],
                        "errors": [
                            "comparison skipped because payload validation failed"
                        ],
                    }
                else:
                    result["comparison"] = _compare_directory_to_directory(
                        entries, compare_to
                    )
            elif not result["passed"]:
                result["comparison"] = {
                    "passed": False,
                    "files": [],
                    "errors": ["comparison skipped because ZIP validation failed"],
                }
            else:
                result["comparison"] = _compare_zip_to_directory(
                    entries, compare_to, result["native_assets"]
                )
            if not result["comparison"]["passed"]:
                result["passed"] = False
                result["errors"].extend(result["comparison"]["errors"])
            return result
    except (
        OSError,
        RuntimeError,
        EOFError,
        ValueError,
        zipfile.BadZipFile,
        zlib.error,
    ) as error:
        return {
            "bundle": str(Path(bundle)),
            "arch": arch,
            "manifest": False,
            "native_assets": [],
            "pe_files": [],
            "vc_runtime_imports": [],
            "vc_runtime_source": None,
            "optional_delay_imports": [],
            "elf_files": [],
            "unexpected_elf": [],
            "passed": False,
            "errors": [f"cannot inspect bundle: {error}"],
        }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "bundle", type=Path, help="Windows Release directory or portable ZIP"
    )
    parser.add_argument("--arch", choices=sorted(EXPECTED_MACHINES), required=True)
    parser.add_argument(
        "--compare-to",
        type=Path,
        help="compare a portable ZIP or installer payload with its Release directory",
    )
    parser.add_argument(
        "--runtime-source",
        type=Path,
        help=(
            "verify bundled VC runtimes against a trusted JSON manifest "
            "(schema_version, arch, files)"
        ),
    )
    parser.add_argument("--output", type=Path)
    args = parser.parse_args(argv)
    result = validate(
        args.bundle,
        args.arch,
        compare_to=args.compare_to,
        runtime_source=args.runtime_source,
    )
    rendered = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(rendered, encoding="utf-8")
    print(rendered, end="")
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
