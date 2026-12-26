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
    header = entry.read(0, 64)
    if len(header) < 64 or header[:2] != b"MZ":
        return None
    pe_offset = struct.unpack_from("<I", header, 0x3C)[0]
    if pe_offset + 6 > entry.size:
        return None
    pe_header = entry.read(pe_offset, 6)
    if len(pe_header) != 6 or pe_header[:4] != b"PE\0\0":
        return None
    return struct.unpack_from("<H", pe_header, 4)[0]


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


def _validate_entries(entries, bundle, arch):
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


def validate(bundle, arch, *, compare_to=None):
    if arch not in EXPECTED_MACHINES:
        return {
            "bundle": str(Path(bundle)),
            "arch": arch,
            "manifest": False,
            "native_assets": [],
            "elf_files": [],
            "unexpected_elf": [],
            "passed": False,
            "errors": [f"unsupported Windows architecture: {arch}"],
        }
    try:
        with _bundle_entries(bundle) as entries:
            result = _validate_entries(entries, bundle, arch)
            if compare_to is None:
                return result
            if Path(bundle).is_dir():
                result["comparison"] = {
                    "passed": False,
                    "files": [],
                    "errors": ["--compare-to is only supported for a ZIP bundle"],
                }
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
        help="compare key files in a portable ZIP with its Release directory",
    )
    parser.add_argument("--output", type=Path)
    args = parser.parse_args(argv)
    result = validate(args.bundle, args.arch, compare_to=args.compare_to)
    rendered = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(rendered, encoding="utf-8")
    print(rendered, end="")
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
