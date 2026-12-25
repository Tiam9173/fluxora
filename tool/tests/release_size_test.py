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
    def test_inventory_keeps_the_largest_fifty_files(self):
        entries = [
            size.entry(f"file-{index}", index + 1, "digest")
            for index in range(60)
        ]
        report = size.inventory(entries)
        self.assertEqual(len(report["largest_files"]), 50)
        self.assertEqual(len(report["file_manifest"]), 60)
        self.assertTrue(report["file_manifest_complete"])
        self.assertEqual(report["largest_files"][0]["bytes"], 60)
        self.assertEqual(report["largest_files"][-1]["bytes"], 11)

    def test_compare_reports_tracks_categories_and_file_changes(self):
        before = {
            "platform": "windows-x64",
            "label": "before-Release",
            "workspace_revision": "before",
            "artifacts": [
                {
                    "name": "bundle",
                    "kind": "bundle",
                    "download_bytes": 100,
                    "payload_bytes": 120,
                    "categories": {"core": {"bytes": 80}},
                    "categories_complete": True,
                    "file_manifest_complete": True,
                    "file_manifest": [
                        {"path": "old.bin", "bytes": 80, "sha256": "old"},
                        {"path": "same.bin", "bytes": 40, "sha256": "same"},
                    ],
                    "duplicates": [],
                }
            ],
        }
        after = {
            "platform": "windows-x64",
            "label": "after-Release",
            "workspace_revision": "after",
            "artifacts": [
                {
                    "name": "bundle",
                    "kind": "bundle",
                    "download_bytes": 90,
                    "payload_bytes": 110,
                    "categories": {"core": {"bytes": 70}, "fonts": {"bytes": 10}},
                    "categories_complete": True,
                    "file_manifest_complete": True,
                    "file_manifest": [
                        {"path": "new.bin", "bytes": 70, "sha256": "new"},
                        {"path": "same.bin", "bytes": 40, "sha256": "changed"},
                    ],
                    "duplicates": [{"bytes": 10, "paths": ["a", "b"]}],
                }
            ],
        }
        report = size.compare_reports(before, after)
        artifact = report["artifacts"][0]
        self.assertEqual(report["comparison_status"], "compared")
        self.assertEqual(artifact["comparison_status"], "compared")
        self.assertEqual(artifact["download_delta_bytes"], -10)
        self.assertEqual(artifact["category_deltas"]["core"]["delta_bytes"], -10)
        self.assertEqual(artifact["category_deltas"]["fonts"]["after_bytes"], 10)
        self.assertEqual([item["path"] for item in artifact["added_files"]], ["new.bin"])
        self.assertEqual(
            [item["path"] for item in artifact["removed_files"]], ["old.bin"]
        )
        self.assertEqual([item["path"] for item in artifact["changed_files"]], ["same.bin"])
        self.assertEqual(artifact["after_duplicate_count"], 1)
        self.assertTrue(artifact["file_changes_complete"])
        self.assertIn("bundle", size.markdown_summary(report))

    def test_compare_uses_complete_manifest_beyond_top_fifty(self):
        files_before = [
            {"path": f"file-{index}", "bytes": 1000 - index, "sha256": f"old-{index}"}
            for index in range(60)
        ]
        files_after = [dict(item) for item in files_before]
        files_after[55] = {"path": "file-55", "bytes": 45, "sha256": "new-55"}
        before = self._report(files_before)
        after = self._report(files_after)
        result = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual([item["path"] for item in result["changed_files"]], ["file-55"])
        self.assertTrue(result["file_changes_complete"])

    def test_legacy_top_fifty_inventory_reports_candidates_not_complete_changes(self):
        before = self._report(
            [{"path": f"old-{index}", "bytes": 100 - index, "sha256": str(index)}
             for index in range(50)]
        )
        after = self._report(
            [{"path": f"new-{index}", "bytes": 100 - index, "sha256": str(index)}
             for index in range(50)]
        )
        for report in (before, after):
            artifact = report["artifacts"][0]
            artifact.pop("file_manifest")
            artifact.pop("file_manifest_complete")
        result = size.compare_reports(before, after)["artifacts"][0]
        self.assertFalse(result["file_changes_complete"])
        self.assertEqual(result["added_files"], [])
        self.assertEqual(len(result["added_file_candidates"]), 50)
        self.assertIn("partial", size.markdown_summary(size.compare_reports(before, after)))

    def test_manifest_count_mismatch_is_partial_even_when_flagged_complete(self):
        before = self._report([{"path": "old.bin", "bytes": 10, "sha256": "old"}])
        after = self._report([{"path": "new.bin", "bytes": 20, "sha256": "new"}])
        before["artifacts"][0]["file_count"] = 20
        after["artifacts"][0]["file_count"] = 1
        result = size.compare_reports(before, after)["artifacts"][0]
        self.assertFalse(result["file_changes_complete"])
        self.assertEqual(result["added_files"], [])
        self.assertEqual(result["removed_files"], [])
        self.assertEqual(result["added_file_candidates"][0]["path"], "new.bin")
        comparison = size.compare_reports(before, after)
        self.assertEqual(comparison["comparison_status"], "partial")

    def test_all_incompatible_artifacts_make_report_incomparable(self):
        before = self._report([{"path": "same", "bytes": 10, "sha256": "old"}])
        after = self._report([{"path": "same", "bytes": 20, "sha256": "new"}])
        before["label"] = "debug"
        after["label"] = "release"

        result = size.compare_reports(before, after)

        self.assertEqual(result["comparison_status"], "incomparable")
        self.assertEqual(result["artifacts"][0]["comparison_status"], "incomparable")

    def test_mixed_artifact_compatibility_makes_report_partial(self):
        before = self._report([{"path": "same", "bytes": 10, "sha256": "old"}])
        after = self._report([{"path": "same", "bytes": 20, "sha256": "new"}])
        compatible_before = dict(before["artifacts"][0], name="compatible.zip")
        compatible_after = dict(after["artifacts"][0], name="compatible.zip")
        incompatible_before = dict(before["artifacts"][0], name="debug.zip")
        incompatible_after = dict(after["artifacts"][0], name="release.zip")
        before["artifacts"] = [compatible_before, incompatible_before]
        after["artifacts"] = [compatible_after, incompatible_after]

        result = size.compare_reports(before, after)

        self.assertEqual(result["comparison_status"], "partial")
        self.assertEqual(
            {item["comparison_status"] for item in result["artifacts"]},
            {"compared", "only_before", "only_after"},
        )

    def test_same_length_symlink_target_change_is_detected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            first = root / "first"
            second = root / "second"
            first.mkdir()
            second.mkdir()
            link_first = first / "App.framework" / "App"
            link_second = second / "App.framework" / "App"
            link_first.parent.mkdir(parents=True)
            link_second.parent.mkdir(parents=True)
            try:
                link_first.symlink_to("Versions/A/App")
                link_second.symlink_to("Versions/B/App")
            except OSError as error:
                self.skipTest(f"Symlink creation unavailable: {error}")

            before = size.measure(first)
            after = size.measure(second)
            for report in (before, after):
                report["name"] = "bundle"
                report["build_mode"] = "release"
                report["build_variant"] = "ordinary"
            old_target = before["file_manifest"][0]
            new_target = after["file_manifest"][0]
            self.assertEqual(old_target["bytes"], new_target["bytes"])
            self.assertNotEqual(old_target["sha256"], new_target["sha256"])

            result = size.compare_reports(
                {"platform": "macos-arm64", "artifacts": [before]},
                {"platform": "macos-arm64", "artifacts": [after]},
            )

            self.assertEqual(result["comparison_status"], "compared")
            self.assertEqual(
                [item["path"] for item in result["artifacts"][0]["changed_files"]],
                ["App.framework/App"],
            )

    def test_cross_platform_and_cross_architecture_are_not_compared(self):
        for after_platform in ("windows-arm64", "android-arm64"):
            before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
            after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
            after["platform"] = after_platform
            result = size.compare_reports(before, after)
            self.assertEqual(result["comparison_status"], "incomparable")
            self.assertIsNone(result["artifacts"][0]["payload_delta_bytes"])
            self.assertEqual(result["artifacts"][0]["changed_files"], [])

    def test_debug_and_release_artifacts_are_not_compared(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        before["label"] = "before-debug"
        after["label"] = "after-release"
        artifact = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(artifact["comparison_status"], "incomparable")
        self.assertIn("build mode mismatch", artifact["incomparable_reason"])
        self.assertIsNone(artifact["download_delta_bytes"])

    def test_compatible_and_ordinary_reports_are_not_compared(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        before["label"] = "before"
        after["label"] = "after-compatible"
        result = size.compare_reports(before, after)
        self.assertEqual(result["comparison_status"], "incomparable")
        self.assertIsNone(result["artifacts"][0]["download_delta_bytes"])

    def test_missing_build_mode_does_not_produce_size_deltas(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        before["label"] = "baseline"
        after["label"] = "candidate"
        artifact = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(artifact["comparison_status"], "incomparable")
        self.assertIn("build mode is missing", artifact["incomparable_reason"])
        self.assertIsNone(artifact["payload_delta_bytes"])

    def test_artifact_kind_mismatch_and_duplicate_names_are_rejected(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        after["artifacts"][0]["kind"] = "package"
        result = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(result["comparison_status"], "incomparable")
        self.assertIn("kind mismatch", result["incomparable_reason"])
        before["artifacts"].append(dict(before["artifacts"][0]))
        with self.assertRaisesRegex(ValueError, "duplicate artifact name"):
            size.compare_reports(before, after)

    def test_artifact_format_mismatch_is_not_compared(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        for report in (before, after):
            report["artifacts"][0].update(name="distribution", kind="package")
        before["artifacts"][0]["format"] = "exe"
        after["artifacts"][0]["format"] = "zip"
        artifact = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(artifact["comparison_status"], "incomparable")
        self.assertIn("format mismatch", artifact["incomparable_reason"])
        self.assertIsNone(artifact["download_delta_bytes"])

    def test_missing_legacy_fields_remain_unknown(self):
        before = {"platform": "windows-x64", "artifacts": [{"name": "bundle"}]}
        after = {"platform": "windows-x64", "artifacts": [{"name": "bundle"}]}
        result = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(result["comparison_status"], "incomparable")
        self.assertIn("kind is missing", result["incomparable_reason"])
        self.assertIsNone(result["download_delta_bytes"])
        self.assertIsNone(result["payload_delta_bytes"])
        self.assertIsNone(result["before_duplicate_count"])
        self.assertTrue(all(
            values["delta_bytes"] is None
            for values in result["category_deltas"].values()
        ))
        self.assertFalse(result["file_changes_complete"])

    def test_duplicate_paths_make_manifest_changes_partial(self):
        before = self._report([
            {"path": "same.bin", "bytes": 10, "sha256": "old"},
            {"path": "same.bin", "bytes": 20, "sha256": "duplicate"},
        ])
        after = self._report([
            {"path": "same.bin", "bytes": 30, "sha256": "new"},
        ])
        artifact = size.compare_reports(before, after)["artifacts"][0]
        self.assertFalse(artifact["file_changes_complete"])
        self.assertEqual(artifact["added_files"], [])
        self.assertEqual(artifact["removed_files"], [])
        self.assertEqual(artifact["changed_files"], [])

    def test_unknown_file_sizes_do_not_produce_fabricated_deltas(self):
        before = self._report([{"path": "same.bin", "sha256": "old"}])
        after = self._report([{"path": "same.bin", "bytes": 12, "sha256": "new"}])
        changed = size.compare_reports(before, after)["artifacts"][0]["changed_files"]
        self.assertEqual(len(changed), 1)
        self.assertIsNone(changed[0]["delta_bytes"])

    def test_renamed_artifact_is_not_reported_as_a_size_comparison(self):
        before = self._report([{"path": "a", "bytes": 10, "sha256": "a"}])
        after = self._report([{"path": "a", "bytes": 20, "sha256": "b"}])
        after["artifacts"][0]["name"] = "bundle-renamed"
        result = size.compare_reports(before, after)
        self.assertEqual(
            [item["comparison_status"] for item in result["artifacts"]],
            ["only_before", "only_after"],
        )
        self.assertTrue(all(item["payload_delta_bytes"] is None for item in result["artifacts"]))

    @staticmethod
    def _report(files):
        return {
            "platform": "windows-x64",
            "label": "release-build-a",
            "workspace_revision": "fixture",
            "artifacts": [
                {
                    "name": "bundle",
                    "kind": "bundle",
                    "download_bytes": 100,
                    "payload_bytes": sum(item.get("bytes") or 0 for item in files),
                    "categories": {},
                    "categories_complete": True,
                    "file_manifest_complete": True,
                    "file_manifest": files,
                    "largest_files": sorted(
                        files, key=lambda item: -(item.get("bytes") or 0)
                    )[:50],
                    "duplicates": [],
                }
            ],
        }

    def test_apk_measures_compressed_and_unpacked_bytes_separately(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "fixture.apk")
            data = b"fixture" * 4096
            with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr("lib/arm64-v8a/libclash.so", data)
                archive.writestr("assets/flutter_assets/assets/data/GeoSite.dat", data)
            report = size.measure(path)
            self.assertEqual(report["format"], "apk")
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
            self.assertEqual(report["format"], "bundle")
            self.assertEqual(report["payload_bytes"], 12)
            self.assertEqual(len(report["development_files"]), 2)
            self.assertTrue((root / "app.pdb").exists())

    def test_opaque_installer_does_not_invent_an_installed_size(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory, "setup.exe")
            path.write_bytes(b"MZ-fixture")
            report = size.measure(
                path,
                build_mode="release",
                build_variant="compatible",
            )
            self.assertEqual(report["format"], "exe")
            self.assertEqual(report["build_mode"], "release")
            self.assertEqual(report["build_variant"], "compatible")
            self.assertIsNone(report["payload_bytes"])
            self.assertEqual(report["download_bytes"], 10)
            path.write_bytes(b"")
            with self.assertRaises(ValueError):
                size.measure(path)

    def test_opaque_installer_comparison_keeps_payload_unknown(self):
        before = self._report([{"path": "unused", "bytes": 1, "sha256": "a"}])
        after = self._report([{"path": "unused", "bytes": 2, "sha256": "b"}])
        for report in (before, after):
            report["artifacts"][0].update(
                name="setup.exe",
                kind="package",
                format="exe",
                payload_bytes=None,
            )
        before["artifacts"][0]["download_bytes"] = 100
        after["artifacts"][0]["download_bytes"] = 120
        artifact = size.compare_reports(before, after)["artifacts"][0]
        self.assertEqual(artifact["comparison_status"], "compared")
        self.assertEqual(artifact["download_delta_bytes"], 20)
        self.assertIsNone(artifact["payload_delta_bytes"])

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
            self.assertEqual(report["format"], "deb")
            self.assertEqual(report["payload_bytes"], 12)
            self.assertEqual(report["categories"]["core"]["bytes"], 12)
            self.assertEqual(list(Path(directory).iterdir()), [path])


if __name__ == "__main__":
    unittest.main()
