"""Record small, content-safe Git checkpoints during CI builds."""

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys


_SAFE_LABEL = re.compile(r"[A-Za-z0-9][A-Za-z0-9._+-]{0,79}\Z")
_SAFE_SHA = re.compile(r"[0-9a-fA-F]{40,64}\Z")
_SENSITIVE_KEY = re.compile(r"(?:token|secret|password|passwd|credential|dsn|certificate|private)", re.I)


def _git(root, *args):
    result = subprocess.run(
        ["git", "-C", str(root), *args],
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    return result.stdout


def _safe_label(value, label):
    if value is None:
        return None
    if not _SAFE_LABEL.fullmatch(value):
        raise ValueError(f"Invalid {label}; use a short version-like label")
    return value


def _toolchains(values):
    result = {}
    for value in values:
        key, separator, version = value.partition("=")
        if not separator or not _SAFE_LABEL.fullmatch(key):
            raise ValueError("Toolchain metadata must use name=version")
        if _SENSITIVE_KEY.search(key):
            raise ValueError("Sensitive toolchain metadata names are not allowed")
        if not _SAFE_LABEL.fullmatch(version):
            raise ValueError("Toolchain versions must be short labels without paths")
        if key in result:
            raise ValueError(f"Duplicate toolchain metadata key: {key}")
        result[key] = version
    return result


def _tracked_snapshot(root):
    raw = _git(
        root,
        "status",
        "--porcelain=v1",
        "-z",
        "--untracked-files=no",
        "--no-renames",
    )
    files = []
    for entry in raw.split(b"\0"):
        if not entry:
            continue
        if len(entry) < 4 or entry[2:3] != b" ":
            raise ValueError("Git returned an invalid tracked-file status")
        status = entry[:2].decode("ascii", errors="replace")
        relative = entry[3:].decode("utf-8", errors="surrogateescape").replace("\\", "/")
        path = Path(root, *relative.split("/"))
        digest = None
        if path.is_symlink():
            digest = hashlib.sha256(os.fsencode(os.readlink(path))).hexdigest()
        elif path.is_file():
            hasher = hashlib.sha256()
            with path.open("rb") as stream:
                for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                    hasher.update(chunk)
            digest = hasher.hexdigest()
        files.append({"path": relative, "status": status, "sha256": digest})
    return sorted(files, key=lambda item: item["path"])


def _checkpoint_delta(previous, current):
    before = {item["path"]: item for item in previous}
    after = {item["path"]: item for item in current}
    added = sorted(after.keys() - before.keys())
    removed = sorted(before.keys() - after.keys())
    changed = sorted(
        path
        for path in before.keys() & after.keys()
        if (before[path]["status"], before[path]["sha256"])
        != (after[path]["status"], after[path]["sha256"])
    )
    return {"added": added, "removed": removed, "changed": changed}


def record_checkpoint(
    *,
    repo,
    output,
    stage,
    expected_sha=None,
    platform=None,
    arch=None,
    variant=None,
    toolchains=(),
):
    root = Path(_git(repo, "rev-parse", "--show-toplevel").decode().strip())
    revision = _git(root, "rev-parse", "HEAD").decode("ascii").strip()
    if expected_sha is not None and not _SAFE_SHA.fullmatch(expected_sha):
        raise ValueError("Expected SHA must be a 40- to 64-character hexadecimal value")
    if expected_sha is not None and revision.lower() != expected_sha.lower():
        raise ValueError(
            "Checked-out HEAD does not match the expected workflow SHA "
            f"({revision[:12]} != {expected_sha[:12]})"
        )

    stage = _safe_label(stage, "stage")
    platform = _safe_label(platform, "platform")
    arch = _safe_label(arch, "architecture")
    variant = _safe_label(variant, "variant")
    current = _tracked_snapshot(root)

    destination = Path(output)
    if destination.exists():
        try:
            document = json.loads(destination.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as error:
            raise ValueError("Existing provenance output is not valid JSON") from error
        if (
            not isinstance(document, dict)
            or document.get("schema_version") != 1
            or not isinstance(document.get("checkpoints"), list)
        ):
            raise ValueError("Existing provenance output has an unsupported format")
    else:
        document = {"schema_version": 1, "checkpoints": []}

    previous = document["checkpoints"][-1] if document["checkpoints"] else None
    previous_files = previous.get("tracked_changes", []) if isinstance(previous, dict) else []
    checkpoint = {
        "stage": stage,
        "captured_at_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "revision": revision,
        "expected_revision": expected_sha.lower() if expected_sha else None,
        "revision_matches_expected": (
            revision.lower() == expected_sha.lower() if expected_sha else None
        ),
        "platform": platform,
        "architecture": arch,
        "variant": variant,
        "toolchains": _toolchains(toolchains),
        "tracked_change_count": len(current),
        "tracked_changes": current,
        "changes_since_previous": _checkpoint_delta(previous_files, current),
        "previous_stage": previous.get("stage") if isinstance(previous, dict) else None,
    }
    document["checkpoints"].append(checkpoint)

    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = destination.with_name(destination.name + ".tmp")
    try:
        temporary.write_text(
            json.dumps(document, indent=2, ensure_ascii=True) + "\n",
            encoding="utf-8",
        )
        temporary.replace(destination)
    except OSError:
        try:
            temporary.unlink(missing_ok=True)
        except OSError:
            pass
        raise
    return checkpoint


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", default=".", help="Git checkout root (default: current directory)")
    parser.add_argument("--output", required=True, help="JSON output path")
    parser.add_argument("--stage", required=True, help="Short build stage label")
    parser.add_argument("--expected-sha", help="Expected workflow checkout SHA")
    parser.add_argument("--platform", help="Build platform label")
    parser.add_argument("--arch", help="Build architecture label")
    parser.add_argument("--variant", help="Build variant label")
    parser.add_argument(
        "--toolchain",
        action="append",
        default=[],
        metavar="NAME=VERSION",
        help="Safe version label; repeat for multiple toolchains",
    )
    args = parser.parse_args(argv)
    try:
        checkpoint = record_checkpoint(
            repo=args.repo,
            output=args.output,
            stage=args.stage,
            expected_sha=args.expected_sha,
            platform=args.platform,
            arch=args.arch,
            variant=args.variant,
            toolchains=args.toolchain,
        )
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        print(f"build provenance: {error}", file=sys.stderr)
        return 1
    print(
        f"build provenance: stage={checkpoint['stage']} "
        f"tracked_changes={checkpoint['tracked_change_count']} "
        f"revision_match={checkpoint['revision_matches_expected']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
