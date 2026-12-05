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
                entries.append(entry(relative, len(os.fsencode(os.readlink(path))), kind="symlink"))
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
        categories={k: dict(bytes=v, percent=round(v * 100 / total, 3) if total else 0)
                    for k, v in sorted(groups.items(), key=lambda p: -p[1])},
        largest_files=sorted(entries, key=lambda e: -e["bytes"])[:30],
        duplicates=[dict(bytes=size, paths=names)
                    for (_, size), names in hashes.items() if len(names) > 1],
        development_files=[e["path"] for e in entries
                           if e["path"].lower().endswith((".pdb", ".a", ".lib", ".exp", ".obj", ".ilk", ".symbols"))
                           or ".dsym/" in e["path"].lower()
                           or e["path"].endswith("kernel_blob.bin")],
    )


def measure(path):
    path = Path(path)
    result = dict(name=path.name)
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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--platform", required=True)
    parser.add_argument("--label", required=True, help="Build version, SHA, or explicit experiment name")
    parser.add_argument("--artifact", action="append", default=[], help="Package path or glob")
    parser.add_argument("--bundle", action="append", default=[], help="Build bundle path or glob")
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    paths = sorted({p for pattern in args.artifact + args.bundle for p in glob.glob(pattern)})
    if not paths:
        parser.error("No artifacts or bundles matched; no zero-byte success report will be produced")
    revision = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    dirty = bool(subprocess.run(["git", "diff", "--name-only"], capture_output=True, text=True, check=True).stdout.strip())
    result = dict(platform=args.platform, label=args.label, workspace_revision=revision,
                  workspace_has_tracked_changes=dirty, unit="bytes", artifacts=[measure(p) for p in paths])
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Measured {len(paths)} packages/bundles: {args.output}")


if __name__ == "__main__":
    main()
