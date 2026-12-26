"""Validate Windows bundles without launching them.

The check follows Flutter's NativeAssetsManifest.json and verifies that each
Windows native asset is present beside the executable with the expected PE
architecture.  It also rejects Android ELF libraries accidentally copied into
the Windows bundle while allowing Flutter's normal data/app.so AOT library.
"""

import argparse
import json
from pathlib import Path, PurePosixPath
from pathlib import PureWindowsPath
import struct
import sys
import zipfile


EXPECTED_MACHINES = {"x64": 0x8664, "arm64": 0xAA64}
MANIFEST_PATH = "data/flutter_assets/NativeAssetsManifest.json"
SQLITE_ASSET_ID = "package:sqlite3/src/ffi/libsqlite3.g.dart"
SQLITE_ASSET_PATH = "sqlite3.dll"


def _normalise(path):
    return PurePosixPath(str(path).replace("\\", "/").lstrip("/")).as_posix()


def _bundle_entries(bundle):
    bundle = Path(bundle)
    if bundle.is_dir():
        entries = {}
        for path in bundle.rglob("*"):
            if path.is_file():
                relative = _normalise(path.relative_to(bundle))
                if relative in entries:
                    raise ValueError(f"Duplicate bundle path: {relative}")
                entries[relative] = path.read_bytes()
        return entries
    if bundle.is_file() and zipfile.is_zipfile(bundle):
        with zipfile.ZipFile(bundle) as archive:
            entries = {}
            for item in archive.infolist():
                if item.is_dir():
                    continue
                relative = _normalise(item.filename)
                if relative in entries:
                    raise ValueError(f"Duplicate bundle path: {relative}")
                entries[relative] = archive.read(item)
            return entries
    raise ValueError(f"Expected a directory or ZIP bundle: {bundle}")


def _pe_machine(data):
    if len(data) < 64 or data[:2] != b"MZ":
        return None
    pe_offset = struct.unpack_from("<I", data, 0x3C)[0]
    if pe_offset < 0 or pe_offset + 6 > len(data):
        return None
    if data[pe_offset : pe_offset + 4] != b"PE\0\0":
        return None
    return struct.unpack_from("<H", data, pe_offset + 4)[0]


def _native_assets(manifest, arch):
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
        if kind == "absolute":
            # Packaged absolute assets are installed beside the executable.
            # Reject paths that could escape the bundle or embed a build path.
            windows_path = PureWindowsPath(value)
            portable_path = value.replace("\\", "/")
            relative_path = PurePosixPath(portable_path)
            if (
                not value
                or portable_path.startswith("/")
                or windows_path.is_absolute()
                or windows_path.root
                or windows_path.drive
                or relative_path.is_absolute()
                or ".." in relative_path.parts
            ):
                raise ValueError(f"Invalid bundled asset path for {asset_id}")
            assets.append(
                {
                    "id": asset_id,
                    "kind": kind,
                    "path": _normalise(value),
                }
            )
        elif kind in {"system", "process", "executable"}:
            # These link modes are intentionally resolved by the OS or already
            # linked into the executable/process, so they have no bundle file.
            assets.append({"id": asset_id, "kind": kind, "path": value})
        else:
            raise ValueError(f"Unsupported native asset location for {asset_id}")
    return sorted(assets, key=lambda asset: (asset["kind"], asset["id"]))


def validate(bundle, arch):
    entries = _bundle_entries(bundle)
    errors = []
    manifest = None
    manifest_entry = entries.get(MANIFEST_PATH)
    if manifest_entry is None:
        errors.append(f"missing {MANIFEST_PATH}")
    else:
        try:
            manifest = json.loads(manifest_entry.decode("utf-8"))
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
        data = entries.get(relative)
        result.update(present=data is not None)
        if data is None:
            errors.append(f"missing native asset: {relative}")
        else:
            machine = _pe_machine(data)
            result["pe_machine"] = f"0x{machine:04x}" if machine is not None else None
            if machine != expected_machine:
                errors.append(
                    f"wrong PE architecture for {relative}: "
                    f"{result['pe_machine'] or 'not a PE'}; expected 0x{expected_machine:04x}"
                )
        native_results.append(result)

    elf_paths = [
        path for path, data in entries.items() if data.startswith(b"\x7fELF")
    ]
    unexpected_elf = [
        path for path in elf_paths if path.lower() != "data/app.so"
    ]
    if unexpected_elf:
        errors.append(
            "unexpected ELF files in Windows bundle: "
            + ", ".join(sorted(unexpected_elf))
        )
    if "data/app.so" not in entries:
        errors.append("missing Flutter AOT library: data/app.so")
    elif not entries["data/app.so"].startswith(b"\x7fELF"):
        errors.append("data/app.so is not an ELF Flutter AOT library")

    return {
        "bundle": str(Path(bundle)),
        "arch": arch,
        "manifest": MANIFEST_PATH in entries,
        "native_assets": native_results,
        "elf_files": sorted(elf_paths),
        "unexpected_elf": sorted(unexpected_elf),
        "passed": not errors,
        "errors": errors,
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="Windows Release directory or portable ZIP")
    parser.add_argument("--arch", choices=sorted(EXPECTED_MACHINES), required=True)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args(argv)
    result = validate(args.bundle, args.arch)
    rendered = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(rendered, encoding="utf-8")
    print(rendered, end="")
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
