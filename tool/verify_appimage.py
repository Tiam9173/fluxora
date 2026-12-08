"""Check release AppImage runtime/update metadata without starting Fluxora."""

import argparse
import hashlib
import os
from pathlib import Path
import subprocess


def verify_zsync(image: Path) -> None:
    metadata = Path(str(image) + ".zsync")
    with metadata.open("rb") as stream:
        header = stream.read(4096).split(b"\n\n", 1)[0].decode("utf-8")
    fields = dict(line.split(": ", 1) for line in header.splitlines() if ": " in line)
    expected = {
        "Filename": image.name,
        "URL": image.name,
        "Length": str(image.stat().st_size),
    }
    digest = hashlib.sha1()
    with image.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    expected["SHA-1"] = digest.hexdigest()
    for key, value in expected.items():
        if fields.get(key) != value:
            raise ValueError(f"{metadata.name}: {key} does not match the AppImage")


def verify_image(image: Path, channel: str, compatible: bool) -> None:
    suffix = f"x86_64{'-compatible' if compatible else ''}.AppImage"
    if not image.name.startswith("Fluxora-") or not image.name.endswith("-" + suffix):
        raise ValueError(f"Unexpected AppImage name: {image.name}")
    if "-linux-" in image.name:
        raise ValueError(f"Legacy AppImage name: {image.name}")
    image = image.resolve(strict=True)
    for option, marker in [("-l", "INTERP"), ("-d", "(NEEDED)")]:
        info = subprocess.check_output(
            ["readelf", option, str(image)], text=True, timeout=15,
        )
        if marker in info:
            raise ValueError(f"{image.name}: runtime requires host libraries")
    # This runtime variable takes precedence over --appimage-updateinformation.
    # Never let a packaging check enter AppRun and start the real application.
    environment = dict(os.environ)
    environment.pop("APPIMAGE_EXTRACT_AND_RUN", None)
    information = subprocess.check_output(
        [str(image), "--appimage-updateinformation"],
        text=True, timeout=15, env=environment,
    ).strip()
    release = "latest" if channel == "stable" else "latest-pre"
    expected = f"gh-releases-zsync|Tiam9173|fluxora|{release}|Fluxora-*-{suffix}.zsync"
    if information != expected:
        raise ValueError(f"{image.name}: incorrect update channel or package variant")
    verify_zsync(image)
    print(f"Verified static runtime and update metadata: {image.name}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("images", nargs="+", type=Path)
    parser.add_argument("--channel", choices=["stable", "pre"], required=True)
    parser.add_argument("--compatible", action="store_true")
    args = parser.parse_args()
    for image in args.images:
        verify_image(image, args.channel, args.compatible)


if __name__ == "__main__":
    main()
