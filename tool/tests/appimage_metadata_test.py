import hashlib
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verify_appimage import verify_zsync


class AppImageMetadataTest(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.image = Path(self.directory.name) / "Fluxora-1.2.3-x86_64.AppImage"
        self.image.write_bytes(b"isolated AppImage payload fixture")
        self.metadata = Path(str(self.image) + ".zsync")
        self.fields = {
            "zsync": "0.6.2",
            "Filename": self.image.name,
            "URL": self.image.name,
            "Length": str(self.image.stat().st_size),
            "SHA-1": hashlib.sha1(self.image.read_bytes()).hexdigest(),
        }

    def write_metadata(self):
        header = "\n".join(f"{key}: {value}" for key, value in self.fields.items())
        self.metadata.write_bytes(header.encode() + b"\n\n\xff\xfe")

    def test_valid_header_with_binary_block_checksums(self):
        self.write_metadata()
        verify_zsync(self.image)

    def test_missing_metadata_is_rejected(self):
        with self.assertRaises(FileNotFoundError):
            verify_zsync(self.image)

    def test_renamed_or_wrong_variant_metadata_is_rejected(self):
        for field in ["Filename", "URL"]:
            with self.subTest(field=field):
                self.fields[field] = "Fluxora-1.2.3-x86_64-compatible.AppImage"
                self.write_metadata()
                with self.assertRaisesRegex(ValueError, field):
                    verify_zsync(self.image)
                self.fields[field] = self.image.name

    def test_stale_metadata_is_rejected_even_when_size_matches(self):
        self.write_metadata()
        original = self.image.read_bytes()
        self.image.write_bytes(b"X" + original[1:])
        with self.assertRaisesRegex(ValueError, "SHA-1"):
            verify_zsync(self.image)

    def test_truncated_image_is_rejected(self):
        self.write_metadata()
        self.image.write_bytes(b"truncated")
        with self.assertRaisesRegex(ValueError, "Length"):
            verify_zsync(self.image)


if __name__ == "__main__":
    unittest.main()
