import hashlib
import io
from pathlib import Path
import stat
import struct
import sys
import tempfile
import unittest
import zipfile
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import carrier_runtime as carrier


def arm64_pie(alignment=16384):
    data = bytearray(120)
    data[:6] = b"\x7fELF\x02\x01"
    struct.pack_into("<HH", data, 16, 3, 183)
    struct.pack_into("<Q", data, 32, 64)
    struct.pack_into("<HH", data, 54, 56, 1)
    struct.pack_into("<IIQQQQQQ", data, 64, 1, 5, 0, 0, 0, 120, 120, alignment)
    return bytes(data)


class CarrierRuntimeTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)

    def test_cached_archive_must_match_release_digest_before_extraction(self):
        name = "aether-" + carrier.ARCHIVES["windows/amd64"][0]
        (self.root / name).write_bytes(b"wrong release")
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            carrier.stage("windows", "amd64", self.root, self.root)
        self.assertFalse((self.root / "windows").exists())

    def test_windows_only_stages_the_three_executables_and_licenses(self):
        data = io.BytesIO()
        with zipfile.ZipFile(data, "w") as archive:
            for name in carrier.PROGRAMS:
                prefix = "" if name == "aether" else "pt/"
                archive.writestr(f"{prefix}{name}.exe", name)
            for name in carrier.LICENSES:
                archive.writestr("LICENSES/" + name, name)
            archive.writestr("run-aether.bat", "ignored")
            archive.writestr("../unexpected.exe", "ignored")
        with patch.object(carrier, "fetch", return_value=data.getvalue()):
            carrier.stage("windows", "amd64", self.root, self.root)
        output = self.root / "windows/carrier"
        self.assertEqual({p.name for p in output.iterdir()}, {
            "aether.exe", "lyrebird.exe", "psiphon-tunnel-core.exe", "LICENSES",
        })
        for name in carrier.LICENSES:
            self.assertEqual((output / "LICENSES" / name).read_bytes(), name.encode())
        self.assertFalse((self.root / "windows/unexpected.exe").exists())

    def test_source_zip_rejects_path_traversal_and_symlinks(self):
        for name in ["src/../escape", "src/absolute\\path", "src/link"]:
            with self.subTest(name=name), zipfile.ZipFile(io.BytesIO(), "w") as archive:
                archive.writestr("src/go.mod", "module fixture")
                info = zipfile.ZipInfo(name)
                if name.endswith("/link"):
                    info.external_attr = stat.S_IFLNK << 16
                archive.writestr(info, "../escape")
                with self.assertRaises(ValueError):
                    carrier.extract_source(archive, self.root / name.split("/")[-1].replace("\\", "_"))
                self.assertFalse((self.root / "escape").is_file())

    def test_android_64_rejects_4k_and_wrong_architecture(self):
        carrier.check_android(arm64_pie(), "arm64")
        with self.assertRaisesRegex(ValueError, "16 KiB"):
            carrier.check_android(arm64_pie(4096), "arm64")
        with self.assertRaisesRegex(ValueError, "amd64"):
            carrier.check_android(arm64_pie(), "amd64")

    def test_packaged_executable_and_embedded_digest_must_match(self):
        apk = self.root / "app.apk"
        payload = arm64_pie()
        digest = hashlib.sha256(payload).hexdigest().encode()
        for core, packaged, error in [
            (digest, payload, None),
            (digest, payload + b"stripped", "modified"),
            (b"stale", payload, "digest"),
        ]:
            with zipfile.ZipFile(apk, "w") as archive:
                archive.writestr("lib/arm64-v8a/libclash.so", core)
                for name in carrier.PROGRAMS:
                    so = f"lib{name}.so"
                    carrier.install(self.root / "android/arm64-v8a" / so, payload, 0o755)
                    archive.writestr("lib/arm64-v8a/" + so, packaged)
                for name in carrier.LICENSES:
                    path = f"carrier/arm64-v8a/LICENSES/{name}"
                    carrier.install(self.root / "carrier-assets" / path, name.encode(), 0o644)
                    archive.writestr("assets/" + path, name)
            if error:
                with self.assertRaisesRegex(ValueError, error):
                    carrier.verify_apk(apk, self.root, "arm64")
            else:
                carrier.verify_apk(apk, self.root, "arm64")
