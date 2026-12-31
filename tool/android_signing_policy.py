#!/usr/bin/env python3
"""Fail-closed Android build signing policy and APK signature verification."""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import struct
import subprocess
import sys
import zipfile
import zlib
from pathlib import Path
from typing import Callable, Sequence


_SIGNATURE_BLOCK_MAGIC = b"APK Sig Block 42"
_APK_SIGNATURE_SCHEME_IDS = {
    0x7109871A,  # v2
    0xF05368C0,  # v3
    0x1B93AD61,  # v3.1
}
_V1_SIGNATURE_ENTRY = re.compile(
    r"(?i)^META-INF/(?:MANIFEST\.MF|[^/]+\.(?:SF|RSA|DSA|EC))$"
)
_CERTIFICATE_DIGEST_MARKER = re.compile(
    r"certificate\s+SHA-256\s+digest", re.IGNORECASE
)
_CERTIFICATE_DN_MARKER = re.compile(r"certificate\s+DN\b", re.IGNORECASE)
_SIGNER_CERTIFICATE_DIGEST = re.compile(
    r"^\s*certificate\s+SHA-256\s+digest:\s*(\S+)\s*$",
    re.IGNORECASE,
)
_SHA256_DIGEST = re.compile(
    r"(?:[0-9a-f]{64}|(?:[0-9a-f]{2}:){31}[0-9a-f]{2})\Z",
    re.IGNORECASE,
)
_SIGNER_COUNT = re.compile(r"^\s*Number of signers:\s*(\d+)\s*$", re.IGNORECASE)
_SIGNER_COUNT_MARKER = re.compile(r"Number\s+of\s+signers", re.IGNORECASE)
_NUMBERED_SIGNER = re.compile(r"^\s*Signer\s+#(\d+)\b(.*)$", re.IGNORECASE)
_SDK_SIGNER = re.compile(
    r"^\s*Signer\s+\(minSdkVersion=(\d+)"
    r"(?:\s+\(dev release=(true|false)\))?,\s*maxSdkVersion=(\d+)\)(.*)$",
    re.IGNORECASE,
)
_V2_SIGNER = re.compile(r"^\s*V2\s+Signer:?(.*)$", re.IGNORECASE)
_SOURCE_STAMP_SIGNER = re.compile(r"^\s*Source Stamp Signer\b", re.IGNORECASE)
_TRUE_VALUES = {"1", "true", "yes"}
_FORMAL_RELEASE_TAG = re.compile(
    r"v(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)"
    r"(?:-(?:rc\.(?:0|[1-9][0-9]*)|pre(?:\.?(?:0|[1-9][0-9]*))?))?",
    re.IGNORECASE,
)
_DEX_MAGIC = re.compile(rb"^dex\n[0-9]{3}\0$")
_DEX_ENTRY = re.compile(r"^classes(?:[2-9]|[1-9][0-9]+)?\.dex$")
_DEX_MAP_TYPES = {
    0x0000,
    0x0001,
    0x0002,
    0x0003,
    0x0004,
    0x0005,
    0x0006,
    0x0007,
    0x0008,
    0x1000,
    0x1001,
    0x1002,
    0x1003,
    0x2000,
    0x2001,
    0x2002,
    0x2003,
    0x2004,
    0x2005,
    0x2006,
    0xF000,
}
_DEX_HEADER_SECTIONS = {
    0x0001: (56, 4),
    0x0002: (64, 4),
    0x0003: (72, 12),
    0x0004: (80, 8),
    0x0005: (88, 8),
    0x0006: (96, 32),
}
_APK_REQUIRED_ENTRIES = ("AndroidManifest.xml", "classes.dex")
_MAX_MANIFEST_BYTES = 4 * 1024 * 1024


class ApkVerificationError(ValueError):
    def __init__(self, status: str, message: str) -> None:
        super().__init__(message)
        self.status = status


def _signer_certificate_digests(output: bytes) -> tuple[set[str], int]:
    records: dict[tuple[str, ...], set[str]] = {}
    numbered_signers: set[int] = set()
    declared_counts: set[int] = set()
    for line in output.decode("utf-8", errors="replace").splitlines():
        if _SOURCE_STAMP_SIGNER.match(line):
            continue

        count_match = _SIGNER_COUNT.fullmatch(line)
        if count_match is not None:
            declared_counts.add(int(count_match.group(1)))
            continue
        if _SIGNER_COUNT_MARKER.search(line):
            raise ValueError("APK signer count output is malformed")

        numbered_match = _NUMBERED_SIGNER.fullmatch(line)
        sdk_match = _SDK_SIGNER.fullmatch(line)
        v2_match = _V2_SIGNER.fullmatch(line)
        if numbered_match is not None:
            number = int(numbered_match.group(1))
            numbered_signers.add(number)
            key = ("numbered", str(number))
            details = numbered_match.group(2)
        elif sdk_match is not None:
            key = (
                "sdk",
                sdk_match.group(1),
                sdk_match.group(3),
                (sdk_match.group(2) or "false").lower(),
            )
            details = sdk_match.group(4)
        elif v2_match is not None:
            key = ("v2",)
            details = v2_match.group(1)
        else:
            if (
                _CERTIFICATE_DIGEST_MARKER.search(line)
                or _CERTIFICATE_DN_MARKER.search(line)
            ):
                raise ValueError("APK signer certificate digest output is unrecognized")
            continue

        record_digests = records.setdefault(key, set())
        if _CERTIFICATE_DIGEST_MARKER.search(line):
            match = _SIGNER_CERTIFICATE_DIGEST.fullmatch(details)
            if match is None or not _SHA256_DIGEST.fullmatch(match.group(1)):
                raise ValueError("APK signer certificate digest output is malformed")
            record_digests.add(match.group(1).replace(":", "").lower())

    if len(declared_counts) > 1 or (declared_counts and 0 in declared_counts):
        raise ValueError("APK signer count output is inconsistent")
    if any(
        not digests or (key[0] != "v2" and len(digests) != 1)
        for key, digests in records.items()
    ):
        raise ValueError("APK signer certificate records are incomplete or conflicting")

    if numbered_signers:
        if numbered_signers != set(range(1, max(numbered_signers) + 1)):
            raise ValueError("APK signer records are not consecutively numbered")
        if declared_counts and len(numbered_signers) != next(iter(declared_counts)):
            raise ValueError("APK signer count does not match numbered records")
    elif declared_counts and next(iter(declared_counts)) > 1:
        raise ValueError("APK signer count cannot be confirmed from unnumbered records")
    if not records:
        return set(), 0

    digests = {digest for record in records.values() for digest in record}
    return digests, len(numbered_signers)


def _as_bool(value: str | bool | None) -> bool:
    if isinstance(value, bool):
        return value
    return (value or "").strip().lower() in _TRUE_VALUES


def signing_mode(
    event: str,
    ref: str,
    release_validation: str | bool | None,
    authorize_formal_signing: str | bool | None,
) -> str:
    """Return formal signing only for a valid release tag or authorized dispatch."""
    if event == "push" and ref.startswith("refs/tags/v"):
        tag_name = ref.removeprefix("refs/tags/")
        if _FORMAL_RELEASE_TAG.fullmatch(tag_name):
            return "formal"
    if (
        event == "workflow_dispatch"
        and _as_bool(release_validation)
        and _as_bool(authorize_formal_signing)
    ):
        return "formal"
    return "unsigned-validation"


def _central_directory_offset(apk: Path) -> int:
    with zipfile.ZipFile(apk) as archive:
        if archive.testzip() is not None:
            raise ValueError("APK ZIP content failed its CRC check")
        names = archive.namelist()
        if len(names) != len(set(names)):
            raise ValueError("APK contains duplicate ZIP entries")
        for name in names:
            if (
                name.startswith(("/", "\\"))
                or ".." in name.replace("\\", "/").split("/")
            ):
                raise ValueError("APK contains an unsafe ZIP entry path")
        missing = [name for name in _APK_REQUIRED_ENTRIES if name not in names]
        if missing:
            raise ValueError(
                "APK is missing required Android content: " + ", ".join(missing)
            )

        manifest = archive.getinfo("AndroidManifest.xml")
        if manifest.file_size > _MAX_MANIFEST_BYTES:
            raise ValueError("APK AndroidManifest.xml exceeds the size limit")
        if manifest.file_size < 8:
            raise ValueError("APK AndroidManifest.xml is truncated")
        with archive.open(manifest) as stream:
            header = stream.read(8)
        chunk_type, header_size, declared_size = struct.unpack("<HHI", header)
        if chunk_type != 0x0003 or header_size != 8 or declared_size != manifest.file_size:
            raise ValueError("APK AndroidManifest.xml has an invalid binary XML header")
        _validate_binary_xml(archive, manifest.file_size)

        dex_entries = [name for name in names if _DEX_ENTRY.fullmatch(name)]
        for name in dex_entries:
            _validate_dex(archive, archive.getinfo(name))
        return archive.start_dir


def _validate_dex(archive: zipfile.ZipFile, dex: zipfile.ZipInfo) -> None:
    if dex.file_size < 112:
        raise ValueError(f"APK {dex.filename} is truncated")
    with archive.open(dex) as stream:
        header = stream.read(120)
        if len(header) < 112 or not _DEX_MAGIC.fullmatch(header[:8]):
            raise ValueError(f"APK {dex.filename} has an invalid DEX header")
        version = int(header[4:7])
        if version < 35 or version > 41:
            raise ValueError(f"APK {dex.filename} uses an unsupported DEX version")
        expected_header_size = 120 if version == 41 else 112
        if len(header) < expected_header_size:
            raise ValueError(f"APK {dex.filename} is truncated")
        declared_file_size = struct.unpack_from("<I", header, 32)[0]
        declared_header_size = struct.unpack_from("<I", header, 36)[0]
        dex_content_matches = (
            declared_file_size == dex.file_size
            if version < 41
            else (
                declared_file_size >= expected_header_size
                and struct.unpack_from("<I", header, 112)[0] == dex.file_size
                and struct.unpack_from("<I", header, 116)[0] == 0
            )
        )
        if (
            declared_header_size != expected_header_size
            or not dex_content_matches
            or struct.unpack_from("<I", header, 40)[0] != 0x12345678
        ):
            raise ValueError(f"APK {dex.filename} has an invalid DEX header")

        map_offset = struct.unpack_from("<I", header, 52)[0]
        if map_offset < expected_header_size or map_offset % 4:
            raise ValueError(f"APK {dex.filename} has an invalid map offset")
        if version <= 40:
            data_size, data_offset = struct.unpack_from("<II", header, 104)
            if (
                data_size == 0
                or data_size % 4
                or data_offset < expected_header_size
                or data_offset % 4
                or data_offset + data_size != declared_file_size
                or not data_offset <= map_offset < data_offset + data_size
            ):
                raise ValueError(f"APK {dex.filename} has an invalid data section")
        _validate_dex_map(
            stream, dex.file_size, map_offset, header, expected_header_size
        )
        stream.seek(0)
        header = stream.read(expected_header_size)
        signature = hashlib.sha1(header[32:])
        checksum = zlib.adler32(header[12:])
        while chunk := stream.read(1024 * 1024):
            signature.update(chunk)
            checksum = zlib.adler32(chunk, checksum)
        if signature.digest() != header[12:32]:
            raise ValueError(f"APK {dex.filename} has an invalid DEX signature")
        if (checksum & 0xFFFFFFFF) != struct.unpack_from("<I", header, 8)[0]:
            raise ValueError(f"APK {dex.filename} has an invalid DEX checksum")


def _validate_dex_map(
    stream: zipfile.ZipExtFile,
    file_size: int,
    map_offset: int,
    header: bytes,
    header_size: int,
) -> None:
    stream.seek(map_offset)
    raw_count = stream.read(4)
    if len(raw_count) != 4:
        raise ValueError("APK DEX map list is truncated")
    entry_count = struct.unpack("<I", raw_count)[0]
    if entry_count < 2 or entry_count > (file_size - map_offset - 4) // 12:
        raise ValueError("APK DEX map list has an invalid size")

    entries: dict[int, tuple[int, int]] = {}
    previous_offset = -1
    for _ in range(entry_count):
        raw_entry = stream.read(12)
        if len(raw_entry) != 12:
            raise ValueError("APK DEX map entry is truncated")
        item_type, unused, item_count, item_offset = struct.unpack("<HHII", raw_entry)
        if (
            unused != 0
            or item_type not in _DEX_MAP_TYPES
            or item_count == 0
            or item_offset >= file_size
            or item_offset <= previous_offset
            or item_type in entries
        ):
            raise ValueError("APK DEX map entry is invalid")
        previous_offset = item_offset
        entries[item_type] = (item_count, item_offset)

    if entries.get(0x0000) != (1, 0) or entries.get(0x1000) != (1, map_offset):
        raise ValueError("APK DEX map list is missing its header or map entry")
    for item_type, (size_offset, item_size) in _DEX_HEADER_SECTIONS.items():
        item_count, item_offset = struct.unpack_from(
            "<II", header, size_offset
        )
        map_entry = entries.get(item_type)
        if item_count == 0:
            if item_offset != 0 or map_entry is not None:
                raise ValueError("APK DEX header section does not match its map")
            continue
        if (
            item_offset < header_size
            or item_offset % 4
            or item_offset + item_count * item_size > file_size
            or map_entry != (item_count, item_offset)
        ):
            raise ValueError("APK DEX header section does not match its map")
    map_end = map_offset + 4 + entry_count * 12
    next_offset = min(
        (item_offset for _, item_offset in entries.values() if item_offset > map_offset),
        default=file_size,
    )
    if map_end > next_offset:
        raise ValueError("APK DEX map list overlaps another map item")


def _validate_binary_xml(archive: zipfile.ZipFile, file_size: int) -> None:
    """Check compiled Android XML chunk bounds without loading APK payloads."""
    with archive.open("AndroidManifest.xml") as stream:
        data = stream.read()
    if len(data) != file_size:
        raise ValueError("APK AndroidManifest.xml could not be read completely")

    offset = 8
    string_count = None
    has_start_element = False
    has_end_element = False
    while offset < file_size:
        if file_size - offset < 8:
            raise ValueError("APK AndroidManifest.xml has a truncated XML chunk")
        chunk_type, header_size, chunk_size = struct.unpack_from("<HHI", data, offset)
        if (
            header_size < 8
            or chunk_size < header_size
            or offset + chunk_size > file_size
        ):
            raise ValueError("APK AndroidManifest.xml has an invalid XML chunk")
        if chunk_type == 0x0001:
            if header_size < 28:
                raise ValueError("APK AndroidManifest.xml has an invalid string pool")
            string_count = struct.unpack_from("<I", data, offset + 8)[0]
            strings_start = struct.unpack_from("<I", data, offset + 20)[0]
            if strings_start < header_size or strings_start > chunk_size:
                raise ValueError("APK AndroidManifest.xml has an invalid string pool")
        elif chunk_type in {0x0102, 0x0103}:
            if header_size < 16 or chunk_size < 24:
                raise ValueError("APK AndroidManifest.xml has an invalid element chunk")
            if string_count is None:
                raise ValueError(
                    "APK AndroidManifest.xml element precedes its string pool"
                )
            name_index = struct.unpack_from("<I", data, offset + 20)[0]
            if name_index >= string_count:
                raise ValueError("APK AndroidManifest.xml has an invalid element name")
            has_start_element |= chunk_type == 0x0102
            has_end_element |= chunk_type == 0x0103
        offset += chunk_size

    if (
        offset != file_size
        or string_count is None
        or not has_start_element
        or not has_end_element
    ):
        raise ValueError("APK AndroidManifest.xml is missing required XML content")


def _has_v1_signature(apk: Path) -> bool:
    with zipfile.ZipFile(apk) as archive:
        return any(_V1_SIGNATURE_ENTRY.match(name) for name in archive.namelist())


def _signing_block_state(apk: Path, central_directory_offset: int) -> str:
    with apk.open("rb") as stream:
        footer_start = central_directory_offset - 24
        if footer_start < 0:
            return "none"
        stream.seek(footer_start)
        footer_size_bytes = stream.read(8)
        magic = stream.read(16)
        if magic != _SIGNATURE_BLOCK_MAGIC:
            if magic.startswith(b"APK Sig Block"):
                raise ValueError("APK signing block magic is malformed")
            return "none"
        if len(footer_size_bytes) != 8:
            raise ValueError("APK signing block footer is truncated")

        footer_size = struct.unpack("<Q", footer_size_bytes)[0]
        block_start = central_directory_offset - footer_size - 8
        if block_start < 0 or footer_size < 24:
            raise ValueError("APK signing block has invalid bounds")

        stream.seek(block_start)
        leading_size_bytes = stream.read(8)
        if len(leading_size_bytes) != 8 or struct.unpack("<Q", leading_size_bytes)[0] != footer_size:
            raise ValueError("APK signing block size markers do not match")

        remaining = footer_size - 24
        recognized_signature = False
        while remaining:
            if remaining < 8:
                raise ValueError("APK signing block entry is truncated")
            entry_size_bytes = stream.read(8)
            if len(entry_size_bytes) != 8:
                raise ValueError("APK signing block entry is truncated")
            entry_size = struct.unpack("<Q", entry_size_bytes)[0]
            remaining -= 8
            if entry_size < 4 or entry_size > remaining:
                raise ValueError("APK signing block entry has invalid bounds")
            entry = stream.read(entry_size)
            if len(entry) != entry_size:
                raise ValueError("APK signing block entry is truncated")
            if struct.unpack("<I", entry[:4])[0] in _APK_SIGNATURE_SCHEME_IDS:
                recognized_signature = True
            remaining -= entry_size
        return "signature" if recognized_signature else "unknown"


def _run(
    command: Sequence[str],
    *,
    env: dict[str, str] | None = None,
    check: bool = False,
) -> subprocess.CompletedProcess[bytes]:
    return subprocess.run(
        command,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        env=env,
        check=check,
    )


def verify_apk(
    apk: Path,
    mode: str,
    apksigner: str,
    *,
    keystore: Path | None = None,
    key_alias: str | None = None,
    keytool: str | None = None,
    store_password: str | None = None,
    run: Callable[..., subprocess.CompletedProcess[bytes]] = _run,
) -> str:
    """Verify a complete unsigned APK or the configured formal signer."""
    if mode not in {"formal", "unsigned-validation"}:
        raise ValueError("Android signing mode is invalid")
    apk = Path(apk)
    try:
        central_directory_offset = _central_directory_offset(apk)
    except (OSError, EOFError, zipfile.BadZipFile, ValueError, zlib.error) as error:
        raise ApkVerificationError(
            "CORRUPTED_APK",
            "APK is missing, corrupt, or has invalid Android structure",
        ) from error

    sidecars = (Path(str(apk) + ".idsig"), apk.with_suffix(".idsig"))
    if any(path.is_file() for path in sidecars):
        raise ApkVerificationError("UNKNOWN", "APK has an external signature sidecar")

    try:
        has_v1_signature = _has_v1_signature(apk)
        block_state = _signing_block_state(apk, central_directory_offset)
    except (OSError, ValueError) as error:
        raise ApkVerificationError(
            "CORRUPTED_APK",
            "APK signing block is malformed",
        ) from error
    if block_state == "unknown" and not has_v1_signature:
        raise ApkVerificationError(
            "UNKNOWN",
            "APK contains an unrecognized signing block",
        )
    has_signature_material = has_v1_signature or block_state == "signature"

    try:
        signed_result = run(
            [apksigner, "verify", "--verbose", "--print-certs", str(apk)]
        )
    except OSError as error:
        raise ApkVerificationError(
            "UNKNOWN",
            "APK signature verifier could not be started",
        ) from error

    if mode == "unsigned-validation":
        if signed_result.returncode == 0:
            if has_signature_material:
                raise ApkVerificationError("SIGNED_APK", "Validation APK is signed")
            raise ApkVerificationError(
                "UNKNOWN",
                "APK verifier accepted an unrecognized signature format",
            )
        if has_signature_material:
            raise ApkVerificationError(
                "INVALID_SIGNATURE",
                "Validation APK contains invalid signature material",
            )
        # Accept only apksigner's precise unsigned diagnostic after ZIP checks.
        if (
            signed_result.returncode != 1
            or signed_result.stdout
            or signed_result.stderr.decode("utf-8", errors="replace").splitlines()
            != ["DOES NOT VERIFY", "ERROR: Missing META-INF/MANIFEST.MF"]
        ):
            raise ApkVerificationError(
                "UNKNOWN",
                "APK signature verifier returned an unrecognized diagnostic",
            )
        return "UNSIGNED_VALID_APK"

    if signed_result.returncode != 0:
        raise ApkVerificationError(
            "INVALID_SIGNATURE",
            "Formal APK signature verification failed",
        )
    if not has_signature_material:
        raise ApkVerificationError(
            "UNKNOWN",
            "Formal APK contains no recognized v1, v2, or v3 signature",
        )
    if keystore is None or key_alias is None or not store_password:
        raise ApkVerificationError(
            "INVALID_SIGNATURE",
            "Formal APK signer identity configuration is incomplete",
        )
    if not key_alias or not Path(keystore).is_file():
        raise ApkVerificationError(
            "INVALID_SIGNATURE",
            "Formal APK signer identity configuration is incomplete",
        )

    keytool_path = keytool or shutil.which("keytool")
    if keytool_path is None:
        raise ApkVerificationError(
            "UNKNOWN",
            "Java keytool is unavailable for signer identity verification",
        )
    keytool_env = dict(os.environ)
    keytool_env["ANDROID_STORE_PASSWORD"] = store_password
    certificate_result = run(
        [
            keytool_path,
            "-exportcert",
            "-keystore",
            str(keystore),
            "-alias",
            key_alias,
            "-storepass:env",
            "ANDROID_STORE_PASSWORD",
        ],
        env=keytool_env,
    )
    if certificate_result.returncode != 0 or not certificate_result.stdout:
        raise ApkVerificationError(
            "INVALID_SIGNATURE",
            "Configured Android keystore certificate could not be exported",
        )
    expected_digest = hashlib.sha256(certificate_result.stdout).hexdigest()
    try:
        actual_digests, numbered_signer_count = _signer_certificate_digests(
            signed_result.stdout
        )
    except ValueError as error:
        raise ApkVerificationError(
            "UNKNOWN",
            "APK signer certificate digest output is incomplete or unrecognized",
        ) from error
    if not actual_digests:
        raise ApkVerificationError(
            "UNKNOWN",
            "APK signer certificate digest was not reported",
        )
    if numbered_signer_count > 1 or actual_digests != {expected_digest}:
        raise ApkVerificationError(
            "INVALID_SIGNATURE",
            "APK signer does not match the configured Android keystore "
            f"({numbered_signer_count} numbered signer(s), "
            f"{len(actual_digests)} distinct certificate digest(s) found)",
        )
    return "SIGNED_APK"


def _resolve_command(args: argparse.Namespace) -> int:
    mode = signing_mode(
        args.event,
        args.ref,
        args.release_validation,
        args.authorize_formal_signing,
    )
    print(f"should_sign={'true' if mode == 'formal' else 'false'}")
    print(f"android_signing_mode={mode}")
    return 0


def _validate_tag_command(args: argparse.Namespace) -> int:
    tag_name = args.ref.removeprefix("refs/tags/")
    if not args.ref.startswith("refs/tags/"):
        print("Expected a ref under refs/tags/.", file=sys.stderr)
        return 1
    if _FORMAL_RELEASE_TAG.fullmatch(tag_name):
        return 0

    normalized_tag_name = tag_name.lower()
    would_enable_formal_signing = (
        "-" not in tag_name
        or "-rc." in normalized_tag_name
        or "pre" in normalized_tag_name
    )
    if would_enable_formal_signing:
        print(
            "Invalid formal release tag; expected vMAJOR.MINOR.PATCH with an "
            "optional -rc.N or -preN suffix.",
            file=sys.stderr,
        )
        return 1
    return 0


def _verify_command(args: argparse.Namespace) -> int:
    try:
        status = verify_apk(
            Path(args.apk),
            args.mode,
            args.apksigner,
            keystore=Path(args.keystore) if args.keystore else None,
            key_alias=args.key_alias,
            keytool=args.keytool,
            store_password=os.environ.get("ANDROID_STORE_PASSWORD"),
        )
    except ApkVerificationError as error:
        print(
            f"apk_status={error.status}\nAndroid APK verification failed: {error}",
            file=sys.stderr,
        )
        return 1
    except (OSError, ValueError) as error:
        print(
            f"apk_status=UNKNOWN\nAndroid APK verification failed: {error}",
            file=sys.stderr,
        )
        return 1
    print(f"apk_status={status}")
    return 0


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    resolve_parser = subparsers.add_parser("resolve")
    resolve_parser.add_argument("--event", required=True)
    resolve_parser.add_argument("--ref", required=True)
    resolve_parser.add_argument("--release-validation", default="false")
    resolve_parser.add_argument("--authorize-formal-signing", default="false")
    resolve_parser.set_defaults(handler=_resolve_command)

    validate_tag_parser = subparsers.add_parser("validate-release-tag")
    validate_tag_parser.add_argument("--ref", required=True)
    validate_tag_parser.set_defaults(handler=_validate_tag_command)

    verify_parser = subparsers.add_parser("verify-apk")
    verify_parser.add_argument("--mode", required=True)
    verify_parser.add_argument("--apk", required=True)
    verify_parser.add_argument("--apksigner", required=True)
    verify_parser.add_argument("--keystore")
    verify_parser.add_argument("--key-alias")
    verify_parser.add_argument("--keytool")
    verify_parser.set_defaults(handler=_verify_command)
    args = parser.parse_args(argv)
    return args.handler(args)


if __name__ == "__main__":
    raise SystemExit(main())
