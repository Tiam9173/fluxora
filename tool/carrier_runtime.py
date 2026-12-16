"""Stage Aether for setup.dart. No run-time downloads.

Set FLUXORA_CARRIER_CACHE to reuse a verified archive cache for offline builds.
For a fresh build without these components, use FLUXORA_SKIP_CARRIERS=1.
"""
import hashlib
import io
import os
from pathlib import Path
import stat
import struct
import subprocess
import sys
import tarfile
import tempfile
import urllib.request
import zipfile

VERSION = "v2.5.0"
RELEASE = f"https://github.com/CluvexStudio/Aether/releases/download/{VERSION}"
# SHA256SUMS.txt from the release at 88393a60b4976f334446ce59f125fa7426fa4ec7.
ARCHIVES = {
    "windows/amd64": ("windows-x86_64.zip", "5e1200abf0c4ad0ed26677d4af8622b08aa4adb8005abd9bd28ed1e03102ed0e"),
    "linux/amd64": ("linux-x86_64.tar.gz", "9568f2a608bc8807edd8e9730199905748b45cf4751d460570fa99045db74ca3"),
    "linux/arm64": ("linux-arm64.tar.gz", "5ec83bc752b77d5413e6699ec1e4b734d6ceeded238be911a2dbd08f314cb679"),
    "macos/amd64": ("macos-x86_64.tar.gz", "0658c11e825fa57c08476575c26ac6b8b612f9e122e863ff79dc4351796b69a4"),
    "macos/arm64": ("macos-arm64.tar.gz", "5fc34b2d784584434363870ed80532a73c075f9cb8408613cf664ebf42816158"),
    "android/amd64": ("android-x86_64.tar.gz", "5e821701ff77fb083f36101e3a7ed8417a38c407e204e5ff4b270c08221652df"),
    "android/arm64": ("android-arm64.tar.gz", "24e5ada7cab528da4c876c6686c3b67f3500a70e4a146139f18a620800c12c5f"),
    "android/arm": ("android-armv7.tar.gz", "15b30531c8357da2181f693cd4d5cc99f17db03b1b8c0f1f3493b41e73ea4581"),
}
ABI = {"arm64": "arm64-v8a", "arm": "armeabi-v7a", "amd64": "x86_64"}
PROGRAMS = ("aether", "psiphon-tunnel-core", "lyrebird")
LICENSES = (
    "aether-LICENSE.txt", "THIRD-PARTY-NOTICES.txt",
    "psiphon-tunnel-core-LICENSE.txt", "psiphon-tunnel-core-THIRD-PARTY-NOTICES.txt",
    "lyrebird-LICENSE.txt", "lyrebird-LICENSE-GPL3.txt", "lyrebird-THIRD-PARTY-NOTICES.txt",
)

# Exactly the revisions selected by Aether's pt-build.sh and psiphon-build.sh.
SOURCES = {
    "lyrebird": (
        "https://proxy.golang.org/gitlab.torproject.org/tpo/anti-censorship/"
        "pluggable-transports/lyrebird/@v/v0.0.0-20260312101154-fc105a03c0e0.zip",
        "e460a90a67c8831d5e8f70b652b39cba0bc05190412c7034bbb8c90fb1b9baff",
        "./cmd/lyrebird", "readonly",
    ),
    "psiphon-tunnel-core": (
        "https://codeload.github.com/CluvexStudio/psiphon-tunnel-core/zip/"
        "83aa73b9b982e7421e00117f5b0c5aceb5dda452",
        "132a46f68ef70a99fbe19603268138b4822c345f18290c4f6fbb6ccb852dfc02",
        "./ConsoleClient", "vendor",
    ),
}


def fetch(cache, name, url, digest):
    path = cache / name
    if path.exists():
        data = path.read_bytes()
    else:
        with urllib.request.urlopen(url, timeout=120) as response:
            if not response.url.startswith("https://"):
                raise ValueError("Insecure carrier archive redirect")
            data = response.read(32 << 20)
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"SHA-256 mismatch for {name}")
    if not path.exists():
        cache.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    return data


def release_files(archive, windows):
    # Do not extract arbitrary paths, scripts, symlinks or other archive entries.
    suffix = ".exe" if windows else ""
    files = {}
    for name in PROGRAMS:
        path = ("" if name == "aether" else "pt/") + name + suffix
        files[name] = read_member(archive, path)
    for name in LICENSES:
        files[name] = read_member(archive, "LICENSES/" + name)
    return files


def read_member(archive, name):
    if isinstance(archive, zipfile.ZipFile):
        entry = archive.getinfo(name)
        if entry.is_dir() or stat.S_ISLNK(entry.external_attr >> 16):
            raise ValueError(f"Unsafe ZIP entry: {name}")
        return archive.read(entry)
    entry = archive.getmember(name)
    if not entry.isfile():
        raise ValueError(f"Unsafe tar entry: {name}")
    with archive.extractfile(entry) as member:
        return member.read()


def extract_source(archive, dest):
    # Extract into a fresh directory, never following paths from a project tree.
    module = min((n for n in archive.namelist() if n.endswith("/go.mod")), key=len)
    root = module.removesuffix("go.mod")
    for info in archive.infolist():
        # ZipInfo normalizes backslashes and trims NUL suffixes on Windows.
        name = info.orig_filename
        if name != info.filename:
            raise ValueError("Ambiguous transport source entry")
        if not name.startswith(root) or "\\" in name or ":" in name or stat.S_ISLNK(info.external_attr >> 16):
            raise ValueError("Unexpected transport source entry")
        if info.is_dir():
            continue
        parts = name[len(root):].split("/")
        if any(part in ("", ".", "..") for part in parts):
            raise ValueError("Invalid transport source path")
        target = dest.joinpath(*parts)
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("xb") as stream:
            stream.write(archive.read(info))


def build_transport(cache, name, arch):
    # The release's two Go transports target 4 KiB. Relink for Android 64-bit
    # with the same sources, Go toolchain and API level, and the project's NDK.
    url, digest, package, mode = SOURCES[name]
    data = fetch(cache, f"{name}-{VERSION}.zip", url, digest)
    triple = "aarch64" if arch == "arm64" else "x86_64"
    bin_dir = next((Path(os.environ["ANDROID_NDK"]) / "toolchains/llvm/prebuilt").glob("*/bin"))
    cc = bin_dir / (f"{triple}-linux-android29-clang" + (".cmd" if os.name == "nt" else ""))
    env = dict(os.environ, GOOS="android", GOARCH=arch, CGO_ENABLED="1", CC=str(cc),
               GOENV="off", GOFLAGS="", GOWORK="off", GOTOOLCHAIN="go1.26.11")
    with tempfile.TemporaryDirectory(prefix="carrier-") as tmp:
        src = Path(tmp) / "src"
        out = Path(tmp) / name
        with zipfile.ZipFile(io.BytesIO(data)) as archive:
            extract_source(archive, src)
        subprocess.run([
            "go", "build", f"-mod={mode}", "-buildmode=pie", "-trimpath", "-buildvcs=false",
            "-ldflags=-s -w -checklinkname=0 -extldflags=-Wl,-z,max-page-size=16384",
            "-o", str(out), package,
        ], check=True, cwd=src, env=env)
        return out.read_bytes()


def check_android(data, arch):
    is64 = arch != "arm"
    machine = {"amd64": 62, "arm64": 183, "arm": 40}[arch]
    if (data[:6] != b"\x7fELF" + bytes((2 if is64 else 1, 1))
            or struct.unpack_from("<HH", data, 16) != (3, machine)):
        raise ValueError(f"Expected {arch} Android PIE executable")
    if not is64:
        return
    offset, = struct.unpack_from("<Q", data, 32)
    step, count = struct.unpack_from("<HH", data, 54)
    loads = 0
    for index in range(count):
        fields = struct.unpack_from("<IIQQQQQQ", data, offset + index * step)
        if fields[0] == 1:  # PT_LOAD
            loads += 1
            if fields[-1] < 16384 or (fields[2] - fields[3]) % 16384:
                raise ValueError("Android executable requires 16 KiB alignment")
    if not loads:
        raise ValueError("Missing PT_LOAD segments")


def stage(target, arch, root, cache):
    suffix, digest = ARCHIVES[f"{target}/{arch}"]
    name = f"aether-{suffix}"
    data = fetch(cache, name, f"{RELEASE}/{name}", digest)
    windows = target == "windows"
    stream = io.BytesIO(data)
    with (zipfile.ZipFile(stream) if windows else tarfile.open(fileobj=stream, mode="r:gz")) as archive:
        files = release_files(archive, windows)

    folder = root / target / "carrier"
    licenses = folder / "LICENSES"
    if target == "android":
        folder = root / target / ABI[arch]
        licenses = root / "carrier-assets" / "carrier" / ABI[arch] / "LICENSES"
        for program in PROGRAMS:
            if arch != "arm" and program != "aether":
                files[program] = build_transport(cache, program, arch)
            check_android(files[program], arch)

    for program in PROGRAMS:
        filename = program + (".exe" if windows else "")
        if target == "android":
            filename = f"lib{program}.so"
        install(folder / filename, files[program], 0o755)
    for notice in LICENSES:
        install(licenses / notice, files[notice], 0o644)
    if target == "android":
        install(root / "carrier-assets/carrier/NOTICE", (Path(__file__).resolve().parents[1] / "NOTICE").read_bytes(), 0o644)


def install(path, data, mode):
    if not data or any(p.is_symlink() for p in path.parents):
        raise ValueError(f"Invalid carrier output: {path}")
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    os.chmod(tmp.name, mode)
    os.replace(tmp.name, path)


def verify_apk(apk, root, arch):
    arches = ABI if arch == "universal" else [arch]
    with zipfile.ZipFile(apk) as archive:
        for cpu in arches:
            abi = ABI[cpu]
            core = archive.read(f"lib/{abi}/libclash.so")
            for program in PROGRAMS:
                filename = f"lib{program}.so"
                data = archive.read(f"lib/{abi}/{filename}")
                check_android(data, cpu)
                if data != (root / "android" / abi / filename).read_bytes():
                    raise ValueError(f"{abi}/{filename} was modified during packaging")
                if hashlib.sha256(data).hexdigest().encode() not in core:
                    raise ValueError(f"Missing core digest for {abi}/{filename}")
            for notice in LICENSES:
                path = f"carrier/{abi}/LICENSES/{notice}"
                if archive.read(f"assets/{path}") != (root / "carrier-assets" / path).read_bytes():
                    raise ValueError(f"Wrong packaged notice: {path}")


if __name__ == "__main__":
    if sys.argv[1] == "--verify-apk":
        verify_apk(sys.argv[2], Path("libclash"), sys.argv[3])
    else:
        stage(sys.argv[1], sys.argv[2], Path(sys.argv[3]),
              Path(os.environ.get("FLUXORA_CARRIER_CACHE", "build/carrier-cache")))
