import io
from pathlib import Path
import sys
import tarfile
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import measure_release_size as size


class ReleaseSizeTest(unittest.TestCase):
    def test_apk_measures_compressed_and_unpacked_bytes_separately(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "fixture.apk")
            data = b"fixture" * 4096
            with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr("lib/arm64-v8a/libclash.so", data)
                archive.writestr("assets/flutter_assets/assets/data/GeoSite.dat", data)
            report = size.measure(path)
            self.assertEqual(report["payload_bytes"], len(data) * 2)
            self.assertEqual(report["download_bytes"], path.stat().st_size)
            self.assertLess(report["download_bytes"], report["payload_bytes"])
            self.assertEqual(len(report["duplicates"]), 1)
            self.assertEqual(report["categories"]["core"]["percent"], 50)
            self.assertEqual(report["categories"]["offline_data"]["percent"], 50)

    def test_bundle_detects_symbol_leaks_without_removing_files(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "app.pdb").write_bytes(b"symbols")
            (root / "Flutter.framework.dSYM").mkdir()
            (root / "Flutter.framework.dSYM" / "symbols").write_bytes(b"dwarf")
            report = size.measure(root)
            self.assertEqual(report["payload_bytes"], 12)
            self.assertEqual(len(report["development_files"]), 2)
            self.assertTrue((root / "app.pdb").exists())

    def test_opaque_installer_does_not_invent_an_installed_size(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "setup.exe")
            path.write_bytes(b"MZ-fixture")
            report = size.measure(path)
            self.assertIsNone(report["payload_bytes"])
            self.assertEqual(report["download_bytes"], 10)
            path.write_bytes(b"")
            with self.assertRaises(ValueError):
                size.measure(path)

    def test_framework_symlinks_do_not_duplicate_the_binary(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            version = root / "App.framework" / "Versions" / "A"
            version.mkdir(parents=True)
            binary = version / "App"
            binary.write_bytes(b"aot fixture")
            link = root / "App.framework" / "App"
            try:
                link.symlink_to("Versions/A/App")
            except OSError as error:
                self.skipTest(f"Symlink creation unavailable: {error}")
            report = size.measure(root)
            self.assertEqual(report["categories"]["dart_aot"]["bytes"],
                             len(b"aot fixture") + len("Versions/A/App"))
            self.assertEqual(report["duplicates"], [])

    def test_deb_reads_data_payload_without_extracting_postinst(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "fixture.deb")
            payload = io.BytesIO()
            with tarfile.open(fileobj=payload, mode="w:xz") as archive:
                item = tarfile.TarInfo("./usr/share/Fluxora/FluxoraCore")
                item.size = 12
                archive.addfile(item, io.BytesIO(b"core-fixture"))
            with path.open("wb") as stream:
                stream.write(b"!<arch>\n")
                for name, data in [("debian-binary", b"2.0\n"), ("data.tar.xz", payload.getvalue())]:
                    stream.write(f"{name + '/':<16}{0:<12}{0:<6}{0:<6}{'100644':<8}{len(data):<10}`\n".encode())
                    stream.write(data)
                    if len(data) % 2:
                        stream.write(b"\n")
            with patch.object(size.shutil, "which", return_value=None):
                report = size.measure(path)
            self.assertEqual(report["payload_bytes"], 12)
            self.assertEqual(report["categories"]["core"]["bytes"], 12)
            self.assertEqual(list(Path(directory).iterdir()), [path])


if __name__ == "__main__":
    unittest.main()
