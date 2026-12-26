import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import record_build_provenance as provenance


def git(root, *args):
    return subprocess.run(
        ["git", "-C", str(root), *args],
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    ).stdout.decode("utf-8").strip()


def init_repo(root):
    git(root, "init", "-q")
    git(root, "config", "user.email", "test@example.invalid")
    git(root, "config", "user.name", "Provenance Test")
    (root / "tracked.txt").write_text("original\n", encoding="utf-8")
    git(root, "add", "tracked.txt")
    git(root, "commit", "-qm", "initial")


class BuildProvenanceTest(unittest.TestCase):
    def test_records_clean_snapshot_without_untracked_paths_or_absolute_paths(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            output = Path(directory) / "nested" / "build-provenance.json"
            (root / "untracked.txt").write_text("ignore me", encoding="utf-8")

            checkpoint = provenance.record_checkpoint(
                repo=root,
                output=output,
                stage="checkout",
                expected_sha=git(root, "rev-parse", "HEAD"),
                platform="windows",
                arch="x64",
                variant="normal",
                toolchains=["flutter=3.47.4", "go=go1.25.14"],
            )

            self.assertTrue(output.is_file())
            self.assertEqual(checkpoint["tracked_change_count"], 0)
            self.assertEqual(checkpoint["changes_since_previous"]["added"], [])
            text = output.read_text(encoding="utf-8")
            self.assertNotIn(str(root), text)
            self.assertNotIn("untracked.txt", text)
            self.assertNotIn("original", text)
            self.assertTrue(checkpoint["revision_matches_expected"])
            self.assertEqual(checkpoint["toolchains"]["go"], "go1.25.14")

    def test_records_modified_added_deleted_and_stage_deltas_without_contents(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            output = Path(directory) / "provenance.json"

            (root / "tracked.txt").write_text("changed-one\n", encoding="utf-8")
            (root / "to-delete.txt").write_text("temporary\n", encoding="utf-8")
            git(root, "add", "to-delete.txt")
            git(root, "commit", "-qm", "add a tracked file")
            (root / "tracked.txt").write_text("changed-two\n", encoding="utf-8")
            (root / "new.txt").write_text("private-looking content", encoding="utf-8")
            git(root, "add", "new.txt")
            (root / "to-delete.txt").unlink()

            first = provenance.record_checkpoint(
                repo=root,
                output=output,
                stage="after-core",
                platform="windows",
                arch="x64",
            )
            first_by_path = {item["path"]: item for item in first["tracked_changes"]}
            self.assertIsNone(first_by_path["to-delete.txt"]["sha256"])
            self.assertEqual(first_by_path["to-delete.txt"]["status"], " D")
            (root / "tracked.txt").write_text("changed-three\n", encoding="utf-8")
            git(root, "reset", "-q", "HEAD", "--", "new.txt")
            git(root, "restore", "--", "to-delete.txt")
            second = provenance.record_checkpoint(
                repo=root,
                output=output,
                stage="after-package",
                platform="windows",
                arch="x64",
            )

            document = json.loads(output.read_text(encoding="utf-8"))
            self.assertEqual(len(document["checkpoints"]), 2)
            self.assertEqual(first["tracked_change_count"], 3)
            self.assertEqual(second["previous_stage"], "after-core")
            self.assertEqual(second["changes_since_previous"]["changed"], ["tracked.txt"])
            self.assertEqual(
                second["changes_since_previous"]["removed"],
                ["new.txt", "to-delete.txt"],
            )
            self.assertEqual(second["changes_since_previous"]["added"], [])
            text = output.read_text(encoding="utf-8")
            self.assertNotIn("private-looking content", text)
            self.assertNotIn(str(root), text)

    def test_revision_mismatch_fails_before_recording_checkpoint(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            output = Path(directory) / "provenance.json"

            with self.assertRaisesRegex(ValueError, "does not match"):
                provenance.record_checkpoint(
                    repo=root,
                    output=output,
                    stage="checkout",
                    expected_sha="0" * 40,
                )

            self.assertFalse(output.exists())

    def test_hashes_tracked_symlink_target_without_reading_target_file(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            outside = Path(directory) / "private.txt"
            outside.write_text("sensitive target contents", encoding="utf-8")
            local_target = root / "target.txt"
            local_target.write_text("tracked target", encoding="utf-8")
            link = root / "tracked-link"
            try:
                os.symlink("target.txt", link)
            except OSError as error:
                self.skipTest(f"symlink creation is unavailable: {error}")
            git(root, "add", "tracked-link")
            git(root, "commit", "-qm", "add tracked symlink")
            link.unlink()
            os.symlink(outside, link)
            output = Path(directory) / "provenance.json"

            checkpoint = provenance.record_checkpoint(
                repo=root,
                output=output,
                stage="symlink",
            )

            item = next(
                item
                for item in checkpoint["tracked_changes"]
                if item["path"] == "tracked-link"
            )
            expected = hashlib.sha256(os.fsencode(os.readlink(link))).hexdigest()
            self.assertEqual(item["sha256"], expected)
            self.assertNotEqual(
                item["sha256"],
                hashlib.sha256(outside.read_bytes()).hexdigest(),
            )
            text = output.read_text(encoding="utf-8")
            self.assertNotIn("sensitive target contents", text)
            self.assertNotIn(str(outside), text)

    def test_rejects_sensitive_or_path_like_toolchain_values(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            output = Path(directory) / "provenance.json"

            with self.assertRaisesRegex(ValueError, "Sensitive"):
                provenance.record_checkpoint(
                    repo=root,
                    output=output,
                    stage="checkout",
                    toolchains=["github_token=abc"],
                )
            with self.assertRaisesRegex(ValueError, "short labels"):
                provenance.record_checkpoint(
                    repo=root,
                    output=output,
                    stage="checkout",
                    toolchains=["flutter=C:/private/tool"],
                )
            self.assertFalse(output.exists())

    def test_rejects_invalid_existing_document_without_overwriting(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "repo"
            root.mkdir()
            init_repo(root)
            output = Path(directory) / "provenance.json"
            output.write_text("{not json", encoding="utf-8")

            with self.assertRaisesRegex(ValueError, "not valid JSON"):
                provenance.record_checkpoint(
                    repo=root,
                    output=output,
                    stage="checkout",
                )

            self.assertEqual(output.read_text(encoding="utf-8"), "{not json")


if __name__ == "__main__":
    unittest.main()
