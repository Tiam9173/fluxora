"""Read-only release inventory; never launches, installs or rewrites a package.

MB means 1,000,000 bytes. Opaque installers are measured as downloads; supply
their original --bundle separately to measure the installed payload. ZIP/APK
and DEB contents can be inventoried without extracting or executing them.
"""

import argparse
from collections import defaultdict
import glob
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tarfile
import zipfile


def digest(stream):
    value = hashlib.sha256()
    while chunk := stream.read(1024 * 1024):
        value.update(chunk)
    return value.hexdigest()


def category(name):
    name = "/" + name.lower().replace("\\", "/").lstrip("/")
    if "flutter_assets/assets/data/" in name:
        return "offline_data"
    if "flutter_assets/assets/images/" in name:
        return "images"
    if "flutter_assets/" in name and ("font" in name or name.endswith((".ttf", ".otf"))):
        return "fonts"
    if "fluxoracore" in name or "fluxoradevcore" in name or name.endswith("/libclash.so"):
        return "core"
    if name.endswith(("/app.so", "/libapp.so")) or ("/app.framework/" in name and name.endswith("/app")):
        return "dart_aot"
    if name.endswith(("flutter_windows.dll", "libflutter.so")) or ("/fluttermacos.framework/" in name and name.endswith("/fluttermacos")):
        return "flutter_engine"
    if name.endswith((".dll", ".so", ".dylib")):
        return "native_libraries"
    return "other"


def entry(name, size, sha=None, packed=None, kind="file"):
    return dict(path=name.replace("\\", "/"), bytes=size,
                sha256=sha, compressed_bytes=packed, kind=kind)


def directory_entries(root):
    entries = []
    for current, dirs, files in os.walk(root, followlinks=False):
        for name in sorted(dirs + files):
            path = Path(current, name)
            relative = path.relative_to(root).as_posix()
            if path.is_symlink():
                # Framework symlinks must not count the same native library twice.
                target = os.fsencode(os.readlink(path))
                entries.append(
                    entry(
                        relative,
                        len(target),
                        hashlib.sha256(target).hexdigest(),
                        kind="symlink",
                    )
                )
            elif path.is_file():
                with path.open("rb") as stream:
                    entries.append(entry(relative, path.stat().st_size, digest(stream)))
    return entries


def zip_entries(path):
    entries = []
    with zipfile.ZipFile(path) as archive:
        for item in archive.infolist():
            if not item.is_dir():
                with archive.open(item) as stream:
                    entries.append(entry(item.filename, item.file_size,
                                         digest(stream), item.compress_size))
    return entries


def tar_entries(stream):
    entries = []
    with tarfile.open(fileobj=stream, mode="r|*") as archive:
        for item in archive:
            if item.isfile():
                with archive.extractfile(item) as content:
                    entries.append(entry(item.name, item.size, digest(content)))
            elif item.issym() or item.islnk():
                entries.append(entry(item.name, 0, kind="link"))
    return entries


def deb_entries(path):
    if shutil.which("dpkg-deb"):
        # Handles the host's supported compression formats, including zstd on
        # Python versions whose tarfile only supports gzip/bzip2/xz.
        with subprocess.Popen(["dpkg-deb", "--fsys-tarfile", str(path)],
                              stdout=subprocess.PIPE) as process:
            entries = tar_entries(process.stdout)
            # Drain tar padding so closing the pipe cannot interrupt dpkg-deb.
            while process.stdout.read(1024 * 1024):
                pass
            process.stdout.close()
            if process.wait() != 0:
                raise ValueError("dpkg-deb could not read the payload")
            return entries
    with path.open("rb") as stream:
        if stream.read(8) != b"!<arch>\n":
            raise ValueError("Invalid DEB ar header")
        while header := stream.read(60):
            if len(header) != 60 or header[58:] != b"`\n":
                raise ValueError("Invalid DEB ar member")
            name = header[:16].decode("ascii").strip().rstrip("/")
            size = int(header[48:58])
            if name.startswith("data.tar"):
                return tar_entries(stream)
            stream.seek(size + size % 2, 1)
    raise ValueError("Missing DEB data.tar payload")


def inventory(entries):
    total = sum(e["bytes"] for e in entries)
    groups = defaultdict(int)
    hashes = defaultdict(list)
    for e in entries:
        groups[category(e["path"])] += e["bytes"]
        if e["sha256"] and e["bytes"] >= 4096:
            hashes[(e["sha256"], e["bytes"])].append(e["path"])
    return dict(
        payload_bytes=total,
        file_count=len(entries),
        file_manifest_complete=True,
        file_manifest=sorted(entries, key=lambda e: e["path"]),
        categories={k: dict(bytes=v, percent=round(v * 100 / total, 3) if total else 0)
                    for k, v in sorted(groups.items(), key=lambda p: -p[1])},
        categories_complete=True,
        largest_files=sorted(entries, key=lambda e: -e["bytes"])[:50],
        duplicates=[dict(bytes=size, paths=names)
                    for (_, size), names in hashes.items() if len(names) > 1],
        development_files=[e["path"] for e in entries
                           if e["path"].lower().endswith((".pdb", ".a", ".lib", ".exp", ".obj", ".ilk", ".symbols"))
                           or ".dsym/" in e["path"].lower()
                           or e["path"].endswith("kernel_blob.bin")],
    )


def artifact_format(path):
    path = Path(path)
    if path.is_dir():
        return "bundle"
    lower_name = path.name.lower()
    for suffix in (".tar.gz", ".tar.xz", ".tar.zst", ".tar.bz2"):
        if lower_name.endswith(suffix):
            return suffix[1:]
    return path.suffix.lower().lstrip(".") or None


def measure(path, build_mode=None, build_variant=None):
    path = Path(path)
    result = dict(name=path.name, format=artifact_format(path))
    if build_mode:
        result["build_mode"] = build_mode
    if build_variant:
        result["build_variant"] = build_variant
    if path.is_dir():
        return dict(result, kind="bundle", **inventory(directory_entries(path)))
    if path.stat().st_size == 0:
        raise ValueError(f"Empty package: {path}")
    with path.open("rb") as stream:
        result.update(kind="package", download_bytes=path.stat().st_size, sha256=digest(stream))
    if zipfile.is_zipfile(path):
        result.update(inventory(zip_entries(path)))
    elif path.suffix.lower() == ".deb":
        result.update(inventory(deb_entries(path)))
    else:
        result.update(payload_bytes=None,
                      payload_status="NOT_MEASURED: supply the original build bundle; installer is not executed")
    return result


def compare_reports(before, after):
    """Compare compatible inventory reports while preserving unknown coverage."""

    def artifact_map(report, side):
        result = {}
        for item in report.get("artifacts", []):
            if not isinstance(item, dict):
                raise ValueError(f"{side} inventory contains a non-object artifact")
            name = item.get("name")
            if not isinstance(name, str) or not name:
                raise ValueError(f"{side} inventory contains an artifact without a name")
            if name in result:
                raise ValueError(f"{side} inventory contains duplicate artifact name: {name}")
            result[name] = item
        return result

    def metadata_value(report, artifact, key):
        artifact_value = artifact.get(key)
        if isinstance(artifact_value, str) and artifact_value:
            return artifact_value.lower()
        report_value = report.get(key)
        if isinstance(report_value, str) and report_value:
            return report_value.lower()
        return None

    def variant_markers(report, artifact):
        # Labels from older inventories use a "-compatible" suffix. A present
        # label without that suffix follows the existing ordinary-build naming
        # convention; inventories without a label leave the variant unknown.
        text = " ".join(
            str(value or "").lower()
            for value in (report.get("label"), artifact.get("name"))
        )
        explicit_variant = metadata_value(report, artifact, "build_variant")
        if explicit_variant is not None:
            variant = (
                explicit_variant
                if explicit_variant in ("ordinary", "compatible")
                else None
            )
        elif report.get("label"):
            variant = (
                "compatible"
                if re.search(r"(^|[-_.\s])compatible($|[-_.\s])", text)
                else "ordinary"
            )
        else:
            variant = None
        detected_modes = {
            value
            for value in ("debug", "profile", "release")
            if re.search(rf"(^|[-_.\s]){value}($|[-_.\s])", text)
        }
        explicit_mode = metadata_value(report, artifact, "build_mode")
        if explicit_mode is not None:
            mode = (
                explicit_mode
                if explicit_mode in ("debug", "profile", "release")
                else None
            )
        elif len(detected_modes) == 1:
            mode = next(iter(detected_modes))
        else:
            mode = None
        return variant, mode

    def report_variant(report):
        explicit = metadata_value(report, {}, "build_variant")
        if explicit is not None:
            return explicit if explicit in ("ordinary", "compatible") else None
        label = report.get("label")
        if not isinstance(label, str) or not label:
            return None
        return (
            "compatible"
            if re.search(r"(^|[-_.\s])compatible($|[-_.\s])", label.lower())
            else "ordinary"
        )

    def detected_format(artifact):
        value = artifact.get("format")
        if isinstance(value, str) and value:
            return value.lower()
        if artifact.get("kind") == "bundle":
            return "bundle"
        name = artifact.get("name")
        if isinstance(name, str):
            lower_name = name.lower()
            for suffix in (".tar.gz", ".tar.xz", ".tar.zst", ".tar.bz2"):
                if lower_name.endswith(suffix):
                    return suffix[1:]
            suffix = Path(lower_name).suffix
            if suffix:
                return suffix[1:]
        return None

    def file_map(item):
        manifest = item.get("file_manifest")
        complete = item.get("file_manifest_complete") is True and isinstance(manifest, list)
        if isinstance(manifest, list):
            source = manifest
        else:
            # Older inventories only retain the Top 50. Keep them useful for
            # observed candidates, but never present that subset as complete.
            source = item.get("largest_files", [])
            complete = False
        declared_count = item.get("file_count")
        if (
            complete
            and isinstance(declared_count, int)
            and not isinstance(declared_count, bool)
            and declared_count != len(source)
        ):
            complete = False
        result = {}
        for file in source:
            if not isinstance(file, dict) or not isinstance(file.get("path"), str):
                return {}, False
            path = file["path"]
            if path in result:
                # Duplicate archive entries can share a path. A path-keyed
                # comparison cannot describe them faithfully, so expose no
                # fabricated complete change set.
                return {}, False
            result[path] = file
        return result, complete

    before_artifact_list = before.get("artifacts")
    after_artifact_list = after.get("artifacts")
    if not isinstance(before_artifact_list, list) or not isinstance(after_artifact_list, list):
        raise ValueError("Both inventories must contain an artifacts list")
    before_artifacts = artifact_map(before, "before")
    after_artifacts = artifact_map(after, "after")
    before_platform = before.get("platform")
    after_platform = after.get("platform")
    report_compatible = (
        isinstance(before_platform, str)
        and bool(before_platform)
        and before_platform == after_platform
    )
    report_reason = None
    if not report_compatible:
        report_reason = (
            "platform/architecture is missing from one inventory"
            if not before_platform or not after_platform
            else f"platform/architecture mismatch: {before_platform} != {after_platform}"
        )
    if not report_reason:
        old_variant = report_variant(before)
        new_variant = report_variant(after)
        if old_variant and new_variant and old_variant != new_variant:
            report_compatible = False
            report_reason = "compatible and ordinary build inventories cannot be compared"

    artifact_diffs = []
    for name in sorted(set(before_artifacts) | set(after_artifacts)):
        old = before_artifacts.get(name)
        new = after_artifacts.get(name)
        if not report_compatible:
            artifact_diffs.append(
                dict(
                    name=name,
                    comparison_status="incomparable",
                    incomparable_reason=report_reason,
                    before_kind=(old or {}).get("kind"),
                    after_kind=(new or {}).get("kind"),
                    before_format=detected_format(old) if old else None,
                    after_format=detected_format(new) if new else None,
                    before_build_mode=variant_markers(before, old)[1] if old else None,
                    after_build_mode=variant_markers(after, new)[1] if new else None,
                    before_build_variant=variant_markers(before, old)[0] if old else None,
                    after_build_variant=variant_markers(after, new)[0] if new else None,
                    before_download_bytes=(old or {}).get("download_bytes"),
                    after_download_bytes=(new or {}).get("download_bytes"),
                    download_delta_bytes=None,
                    before_payload_bytes=(old or {}).get("payload_bytes"),
                    after_payload_bytes=(new or {}).get("payload_bytes"),
                    payload_delta_bytes=None,
                    category_deltas={},
                    added_files=[],
                    removed_files=[],
                    changed_files=[],
                    file_changes_complete=False,
                )
            )
            continue
        if old is None or new is None:
            artifact_diffs.append(
                dict(
                    name=name,
                    comparison_status="only_after" if old is None else "only_before",
                    before_format=detected_format(old) if old else None,
                    after_format=detected_format(new) if new else None,
                    before_build_mode=variant_markers(before, old)[1] if old else None,
                    after_build_mode=variant_markers(after, new)[1] if new else None,
                    before_build_variant=variant_markers(before, old)[0] if old else None,
                    after_build_variant=variant_markers(after, new)[0] if new else None,
                    before_download_bytes=(old or {}).get("download_bytes"),
                    after_download_bytes=(new or {}).get("download_bytes"),
                    download_delta_bytes=None,
                    before_payload_bytes=(old or {}).get("payload_bytes"),
                    after_payload_bytes=(new or {}).get("payload_bytes"),
                    payload_delta_bytes=None,
                    category_deltas={},
                    added_files=[],
                    removed_files=[],
                    changed_files=[],
                    file_changes_complete=False,
                    before_duplicate_count=(len(old["duplicates"]) if old and isinstance(old.get("duplicates"), list) else None),
                    after_duplicate_count=(len(new["duplicates"]) if new and isinstance(new.get("duplicates"), list) else None),
                )
            )
            continue

        if not report_compatible:
            reason = report_reason
        elif not old.get("kind") or not new.get("kind"):
            reason = "artifact kind is missing from one or both inventories"
        elif old.get("kind") != new.get("kind"):
            reason = f"artifact kind mismatch: {old.get('kind')} != {new.get('kind')}"
        else:
            old_format = detected_format(old)
            new_format = detected_format(new)
            old_variant, old_mode = variant_markers(before, old)
            new_variant, new_mode = variant_markers(after, new)
            if old_format is None or new_format is None:
                reason = "artifact format is missing from one or both inventories"
            elif old_format != new_format:
                reason = f"artifact format mismatch: {old_format} != {new_format}"
            elif old_variant is None or new_variant is None:
                reason = "build variant is missing from one or both inventories"
            elif old_variant != new_variant:
                reason = "compatible and ordinary builds cannot be compared"
            elif old_mode is None or new_mode is None:
                reason = "build mode is missing from one or both inventories"
            elif old_mode != new_mode:
                reason = f"build mode mismatch: {old_mode} != {new_mode}"
            else:
                reason = None
        if reason is not None:
            artifact_diffs.append(
                dict(
                    name=name,
                    comparison_status="incomparable",
                    incomparable_reason=reason,
                    before_kind=old.get("kind"),
                    after_kind=new.get("kind"),
                    before_format=detected_format(old),
                    after_format=detected_format(new),
                    before_build_mode=variant_markers(before, old)[1],
                    after_build_mode=variant_markers(after, new)[1],
                    before_build_variant=variant_markers(before, old)[0],
                    after_build_variant=variant_markers(after, new)[0],
                    before_download_bytes=old.get("download_bytes"),
                    after_download_bytes=new.get("download_bytes"),
                    download_delta_bytes=None,
                    before_payload_bytes=old.get("payload_bytes"),
                    after_payload_bytes=new.get("payload_bytes"),
                    payload_delta_bytes=None,
                    category_deltas={},
                    added_files=[],
                    removed_files=[],
                    changed_files=[],
                    file_changes_complete=False,
                    before_duplicate_count=(len(old["duplicates"]) if isinstance(old.get("duplicates"), list) else None),
                    after_duplicate_count=(len(new["duplicates"]) if isinstance(new.get("duplicates"), list) else None),
                )
            )
            continue

        old_categories = old.get("categories")
        new_categories = new.get("categories")
        if not isinstance(old_categories, dict):
            old_categories = {}
        if not isinstance(new_categories, dict):
            new_categories = {}
        category_diffs = {}
        for category_name in sorted(set(old_categories) | set(new_categories)):
            old_value = old_categories.get(category_name)
            new_value = new_categories.get(category_name)
            old_bytes = (
                old_value.get("bytes")
                if isinstance(old_value, dict)
                else (0 if old.get("categories_complete") is True else None)
            )
            new_bytes = (
                new_value.get("bytes")
                if isinstance(new_value, dict)
                else (0 if new.get("categories_complete") is True else None)
            )
            delta = (
                new_bytes - old_bytes
                if isinstance(old_bytes, (int, float))
                and isinstance(new_bytes, (int, float))
                else None
            )
            category_diffs[category_name] = dict(
                before_bytes=old_bytes,
                after_bytes=new_bytes,
                delta_bytes=delta,
            )

        old_files, old_files_complete = file_map(old)
        new_files, new_files_complete = file_map(new)
        file_changes_complete = old_files_complete and new_files_complete
        added_candidates = [
            dict(path=path, **{
                key: value
                for key, value in new_files[path].items()
                if key != "path"
            })
            for path in sorted(set(new_files) - set(old_files))
        ]
        removed_candidates = [
            dict(path=path, **{
                key: value
                for key, value in old_files[path].items()
                if key != "path"
            })
            for path in sorted(set(old_files) - set(new_files))
        ]
        changed = []
        for path in sorted(set(old_files) & set(new_files)):
            old_entry = old_files[path]
            new_entry = new_files[path]
            if (
                old_entry.get("sha256") != new_entry.get("sha256")
                or old_entry.get("bytes") != new_entry.get("bytes")
            ):
                changed.append(
                    dict(
                        path=path,
                        before_bytes=old_entry.get("bytes"),
                        after_bytes=new_entry.get("bytes"),
                        delta_bytes=(
                            new_entry["bytes"] - old_entry["bytes"]
                            if isinstance(old_entry.get("bytes"), (int, float))
                            and isinstance(new_entry.get("bytes"), (int, float))
                            else None
                        ),
                        before_sha256=old_entry.get("sha256"),
                        after_sha256=new_entry.get("sha256"),
                    )
                )

        download_before = old.get("download_bytes")
        download_after = new.get("download_bytes")
        payload_before = old.get("payload_bytes")
        payload_after = new.get("payload_bytes")
        old_duplicates = old.get("duplicates")
        new_duplicates = new.get("duplicates")
        artifact_diffs.append(
            dict(
                name=name,
                comparison_status="compared",
                before_format=detected_format(old),
                after_format=detected_format(new),
                before_build_mode=variant_markers(before, old)[1],
                after_build_mode=variant_markers(after, new)[1],
                before_build_variant=variant_markers(before, old)[0],
                after_build_variant=variant_markers(after, new)[0],
                before_download_bytes=download_before,
                after_download_bytes=download_after,
                download_delta_bytes=(
                    download_after - download_before
                    if isinstance(download_before, (int, float))
                    and isinstance(download_after, (int, float))
                    else None
                ),
                before_payload_bytes=payload_before,
                after_payload_bytes=payload_after,
                payload_delta_bytes=(
                    payload_after - payload_before
                    if isinstance(payload_before, (int, float))
                    and isinstance(payload_after, (int, float))
                    else None
                ),
                category_deltas=category_diffs,
                added_files=(
                    sorted(added_candidates, key=lambda item: -(item.get("bytes") or 0))
                    if file_changes_complete
                    else []
                ),
                removed_files=(
                    sorted(removed_candidates, key=lambda item: -(item.get("bytes") or 0))
                    if file_changes_complete
                    else []
                ),
                changed_files=sorted(
                    changed, key=lambda item: -abs(item.get("delta_bytes") or 0)
                ),
                added_file_candidates=(
                    sorted(added_candidates, key=lambda item: -(item.get("bytes") or 0))
                    if not file_changes_complete
                    else []
                ),
                removed_file_candidates=(
                    sorted(removed_candidates, key=lambda item: -(item.get("bytes") or 0))
                    if not file_changes_complete
                    else []
                ),
                file_changes_complete=file_changes_complete,
                before_duplicate_count=(len(old_duplicates) if isinstance(old_duplicates, list) else None),
                after_duplicate_count=(len(new_duplicates) if isinstance(new_duplicates, list) else None),
            )
        )
    comparable_artifacts = [
        item for item in artifact_diffs if item["comparison_status"] == "compared"
    ]
    has_incomplete_comparison = any(
        item["comparison_status"] != "compared"
        or item.get("file_changes_complete") is False
        for item in artifact_diffs
    )
    if not report_compatible or not comparable_artifacts:
        comparison_status = "incomparable"
        comparison_reason = (
            report_reason
            or "no compatible artifact pairs are available"
        )
    elif has_incomplete_comparison:
        comparison_status = "partial"
        comparison_reason = None
    else:
        comparison_status = "compared"
        comparison_reason = None
    return dict(
        schema_version=1,
        unit="bytes",
        comparison_status=comparison_status,
        incomparable_reason=comparison_reason,
        platform_before=before_platform,
        platform_after=after_platform,
        before_revision=before.get("workspace_revision"),
        after_revision=after.get("workspace_revision"),
        artifacts=artifact_diffs,
    )


def _format_bytes(value):
    if value is None:
        return "n/a"
    return f"{value / 1_000_000:.3f} MB"


def markdown_summary(comparison):
    lines = [
        "# Release size comparison",
        "",
        f"- Before revision: `{comparison.get('before_revision') or 'unknown'}`",
        f"- After revision: `{comparison.get('after_revision') or 'unknown'}`",
        "",
        "| Artifact | Download before | Download after | Delta | Payload before | Payload after |",
        "| --- | ---: | ---: | ---: | ---: | ---: |",
    ]
    for artifact in comparison.get("artifacts", []):
        lines.append(
            "| {name} | {before} | {after} | {delta} | {payload_before} | {payload_after} |".format(
                name=artifact["name"] + (
                    f" [{artifact['comparison_status']}]"
                    if artifact.get("comparison_status") != "compared"
                    else ""
                ),
                before=_format_bytes(artifact.get("before_download_bytes")),
                after=_format_bytes(artifact.get("after_download_bytes")),
                delta=_format_bytes(artifact.get("download_delta_bytes")),
                payload_before=_format_bytes(artifact.get("before_payload_bytes")),
                payload_after=_format_bytes(artifact.get("after_payload_bytes")),
            )
        )
    for artifact in comparison.get("artifacts", []):
        lines.extend(["", f"## {artifact['name']}", ""])
        if artifact.get("comparison_status") not in (None, "compared"):
            lines.append(f"Status: `{artifact['comparison_status']}`")
            if artifact.get("incomparable_reason"):
                lines.append(f"Reason: {artifact['incomparable_reason']}")
            continue
        if artifact.get("file_changes_complete") is False:
            lines.append(
                "File changes are partial: one or both inventories lack a complete file manifest."
            )
        category_deltas = artifact.get("category_deltas", {})
        if category_deltas:
            lines.extend(
                [
                    "| Category | Before | After | Delta |",
                    "| --- | ---: | ---: | ---: |",
                ]
            )
            for name, values in category_deltas.items():
                lines.append(
                    "| {name} | {before} | {after} | {delta} |".format(
                        name=name,
                        before=_format_bytes(values["before_bytes"]),
                        after=_format_bytes(values["after_bytes"]),
                        delta=_format_bytes(values["delta_bytes"]),
                    )
                )
        for title, key in (
            ("Added files", "added_files"),
            ("Removed files", "removed_files"),
            ("Added file candidates (partial)", "added_file_candidates"),
            ("Removed file candidates (partial)", "removed_file_candidates"),
            ("Changed files", "changed_files"),
        ):
            files = artifact.get(key, [])
            if not files:
                continue
            lines.extend(["", f"### {title}", ""])
            for item in files[:20]:
                delta = item.get("delta_bytes")
                suffix = f" ({_format_bytes(delta)})" if delta is not None else ""
                lines.append(f"- `{item['path']}`{suffix}")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--platform")
    parser.add_argument("--label", help="Build version, SHA, or explicit experiment name")
    parser.add_argument("--build-mode", choices=("debug", "profile", "release"))
    parser.add_argument(
        "--build-variant",
        choices=("ordinary", "compatible"),
        help="Explicitly identify ordinary or compatibility build output",
    )
    parser.add_argument("--artifact", action="append", default=[], help="Package path or glob")
    parser.add_argument("--bundle", action="append", default=[], help="Build bundle path or glob")
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument(
        "--compare",
        nargs=2,
        metavar=("BEFORE", "AFTER"),
        help="Compare two inventory JSON files instead of measuring artifacts",
    )
    parser.add_argument(
        "--markdown",
        type=Path,
        help="Write a Markdown summary when --compare is used",
    )
    args = parser.parse_args()
    if args.compare:
        if args.artifact or args.bundle:
            parser.error("--compare cannot be combined with --artifact or --bundle")
        before_path, after_path = map(Path, args.compare)
        before = json.loads(before_path.read_text(encoding="utf-8"))
        after = json.loads(after_path.read_text(encoding="utf-8"))
        comparison = compare_reports(before, after)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(
            json.dumps(comparison, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        if args.markdown:
            args.markdown.parent.mkdir(parents=True, exist_ok=True)
            args.markdown.write_text(markdown_summary(comparison), encoding="utf-8")
        print(f"Compared inventories: {args.output}")
        return
    if not args.platform or not args.label:
        parser.error("--platform and --label are required unless --compare is used")
    paths = sorted({p for pattern in args.artifact + args.bundle for p in glob.glob(pattern)})
    if not paths:
        parser.error("No artifacts or bundles matched; no zero-byte success report will be produced")
    revision = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    dirty = bool(subprocess.run(["git", "diff", "HEAD", "--name-only"], capture_output=True, text=True, check=True).stdout.strip())
    result = dict(platform=args.platform, label=args.label, workspace_revision=revision,
                  workspace_has_tracked_changes=dirty, unit="bytes",
                  build_mode=args.build_mode, build_variant=args.build_variant,
                  artifacts=[
                      measure(p, args.build_mode, args.build_variant) for p in paths
                  ])
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Measured {len(paths)} packages/bundles: {args.output}")


if __name__ == "__main__":
    main()
