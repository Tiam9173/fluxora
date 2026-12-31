import hashlib
import io
import re
import struct
import subprocess
import tempfile
import unittest
import zipfile
import zlib
from contextlib import redirect_stderr
from pathlib import Path
from unittest.mock import Mock, patch

from tool import android_signing_policy as policy


ROOT = Path(__file__).resolve().parents[2]
WORKFLOW_PATH = ROOT / ".github" / "workflows" / "build.yaml"
GRADLE_PATH = ROOT / "android" / "app" / "build.gradle.kts"
UNSIGNED_APKSIGNER_STDERR = (
    b"DOES NOT VERIFY\nERROR: Missing META-INF/MANIFEST.MF\n"
)


def _manifest_fixture() -> bytes:
    string_data = b"\x08\x08manifest\0"
    string_data += b"\0" * ((-len(string_data)) % 4)
    pool_size = 32 + len(string_data)
    pool = (
        struct.pack("<HHIIIIII", 0x0001, 28, pool_size, 1, 0, 0x100, 32, 0)
        + struct.pack("<I", 0)
        + string_data
    )
    start = (
        struct.pack("<HHIII", 0x0102, 16, 36, 1, 0)
        + struct.pack("<IIHHHHHH", 0xFFFFFFFF, 0, 20, 20, 0, 0, 0, 0)
    )
    end = (
        struct.pack("<HHIII", 0x0103, 16, 24, 1, 0)
        + struct.pack("<II", 0xFFFFFFFF, 0)
    )
    contents = pool + start + end
    return struct.pack("<HHI", 0x0003, 8, len(contents) + 8) + contents


def _dex_fixture(version: int = 39) -> bytes:
    header_size = 120 if version == 41 else 112
    map_size = 28
    contents = bytearray(header_size + map_size)
    contents[:8] = f"dex\n{version:03d}\0".encode("ascii")
    struct.pack_into("<I", contents, 32, len(contents))
    struct.pack_into("<I", contents, 36, header_size)
    struct.pack_into("<I", contents, 40, 0x12345678)
    struct.pack_into("<I", contents, 52, header_size)
    if version == 41:
        struct.pack_into("<I", contents, 112, len(contents))
        struct.pack_into("<I", contents, 116, 0)
    else:
        struct.pack_into("<II", contents, 104, map_size, header_size)
    struct.pack_into(
        "<IHHIIHHII",
        contents,
        header_size,
        2,
        0x0000,
        0,
        1,
        0,
        0x1000,
        0,
        1,
        header_size,
    )
    contents[12:32] = hashlib.sha1(contents[32:]).digest()
    struct.pack_into("<I", contents, 8, zlib.adler32(contents[12:]) & 0xFFFFFFFF)
    return bytes(contents)


def _make_apk(path: Path, entries: dict[str, bytes] | None = None) -> None:
    contents = {
        "AndroidManifest.xml": _manifest_fixture(),
        "classes.dex": _dex_fixture(),
    }
    if entries:
        contents.update(entries)
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_STORED) as archive:
        for name, data in contents.items():
            archive.writestr(name, data)


def _temporary_directory() -> tempfile.TemporaryDirectory[str]:
    temp_root = ROOT / "build" / "android-signing-test-temp"
    temp_root.mkdir(parents=True, exist_ok=True)
    return tempfile.TemporaryDirectory(dir=temp_root)


def _add_signing_block(path: Path, scheme_id: int) -> None:
    data = bytearray(path.read_bytes())
    eocd_offset = data.rfind(b"PK\x05\x06")
    if eocd_offset < 0:
        raise AssertionError("fixture has no end-of-central-directory record")
    central_directory_offset = struct.unpack_from("<I", data, eocd_offset + 16)[0]
    value = struct.pack("<I", scheme_id) + b"synthetic-signature"
    pair = struct.pack("<Q", len(value)) + value
    block_size = len(pair) + 24
    signing_block = (
        struct.pack("<Q", block_size)
        + pair
        + struct.pack("<Q", block_size)
        + policy._SIGNATURE_BLOCK_MAGIC
    )
    data[central_directory_offset:central_directory_offset] = signing_block
    new_eocd_offset = eocd_offset + len(signing_block)
    struct.pack_into("<I", data, new_eocd_offset + 16, central_directory_offset + len(signing_block))
    path.write_bytes(data)


def _workflow_step(workflow: str, name: str) -> str:
    match = re.search(
        rf"(?ms)^      - name: {re.escape(name)}\n(?P<body>.*?)(?=^      - name: |^  [A-Za-z_][A-Za-z0-9_-]*:\s*$|\Z)",
        workflow,
    )
    if match is None:
        raise AssertionError(f"workflow step not found: {name}")
    return match.group("body")


class AndroidSigningPolicyTest(unittest.TestCase):
    def test_signing_permission_matrix_fails_closed(self) -> None:
        cases = (
            ("push", "refs/heads/main", False, False, "unsigned-validation"),
            ("pull_request", "refs/pull/4/merge", True, True, "unsigned-validation"),
            ("push", "refs/tags/v1.2.3", False, False, "formal"),
            ("push", "refs/tags/V1.2.3", False, False, "unsigned-validation"),
            ("push", "refs/tags/v1.2.3-rc.1", False, False, "formal"),
            ("push", "refs/tags/v1.2.3-RC.1", False, False, "formal"),
            ("push", "refs/tags/v1.2.3-pre.1", False, False, "formal"),
            ("push", "refs/tags/v1.2.3-PRE.1", False, False, "formal"),
            ("push", "refs/tags/v1.2.3-pre5", False, False, "formal"),
            ("push", "refs/tags/v1.2.3-beta.1", False, False, "unsigned-validation"),
            ("push", "refs/tags/vgarbage", False, False, "unsigned-validation"),
            ("push", "refs/tags/v1.2", False, False, "unsigned-validation"),
            ("push", "refs/tags/v1.02.3", False, False, "unsigned-validation"),
            ("push", "refs/tags/v1.2.3-rc", False, False, "unsigned-validation"),
            ("push", "refs/tags/1.2.3", False, False, "unsigned-validation"),
        )
        for event, ref, validation, authorized, expected in cases:
            with self.subTest(event=event, ref=ref, validation=validation, authorized=authorized):
                self.assertEqual(
                    expected,
                    policy.signing_mode(event, ref, validation, authorized),
                )
        for target in ("preview", "android", "all"):
            for validation, authorized, expected in (
                (False, False, "unsigned-validation"),
                (True, False, "unsigned-validation"),
                (False, True, "unsigned-validation"),
                (True, True, "formal"),
            ):
                with self.subTest(
                    target=target,
                    validation=validation,
                    authorized=authorized,
                ):
                    self.assertEqual(
                        expected,
                        policy.signing_mode(
                            "workflow_dispatch",
                            "refs/heads/main",
                            validation,
                            authorized,
                        ),
                    )

    def test_release_tag_validator_preserves_unsigned_tags_and_rejects_malformed_formal_tags(
        self,
    ) -> None:
        for ref, expected in (
            ("refs/tags/v1.2.3", 0),
            ("refs/tags/v1.2.3-RC.1", 0),
            ("refs/tags/v1.2.3-pre5", 0),
            ("refs/tags/v1.19.0-test", 0),
            ("refs/tags/v1.2.3-beta.1", 0),
            ("refs/tags/vgarbage", 1),
            ("refs/tags/v1.2", 1),
            ("refs/tags/v1.02.3", 1),
            ("refs/heads/v1.2.3", 1),
        ):
            stderr = io.StringIO()
            with self.subTest(ref=ref), redirect_stderr(stderr):
                result = policy.main(["validate-release-tag", "--ref", ref])
            self.assertEqual(result, expected)
            if expected:
                self.assertTrue(stderr.getvalue())

    def test_dispatch_defaults_and_all_signing_consumers_share_permission_gate(self) -> None:
        workflow = WORKFLOW_PATH.read_text(encoding="utf-8")
        dispatch = re.search(r"(?ms)^  workflow_dispatch:\n(?P<body>.*?)(?=^env:\s*$)", workflow)
        self.assertIsNotNone(dispatch)
        inputs = dispatch.group("body")
        self.assertRegex(
            inputs,
            r"(?ms)^\s+release_validation:\n(?:(?!^\s{4}\w).*\n)*?\s+default: false$",
        )
        self.assertRegex(
            inputs,
            r"(?ms)^\s+authorize_formal_signing:\n(?:(?!^\s{4}\w).*\n)*?\s+default: false$",
        )

        sign_expression = re.search(r"(?m)^  SHOULD_SIGN: (.+)$", workflow).group(1)
        self.assertIn("github.event_name == 'push'", sign_expression)
        self.assertIn("startsWith(github.ref, 'refs/tags/v')", sign_expression)
        self.assertIn("contains(github.ref_name, '-rc.')", sign_expression)
        self.assertIn("contains(github.ref_name, 'pre')", sign_expression)
        self.assertIn("inputs.release_validation == true", sign_expression)
        self.assertIn("inputs.authorize_formal_signing == true", sign_expression)
        self.assertIn("      - 'v*'", workflow)
        self.assertNotIn("      - 'V*'", workflow)
        tag_validation = _workflow_step(workflow, "Validate formal release tag")
        self.assertIn("tool/android_signing_policy.py validate-release-tag", tag_validation)
        self.assertIn("needs: [ setup ]", workflow)
        setup_job = re.search(r"(?ms)^  setup:\n(?P<body>.*?)(?=^  build:\s*$)", workflow)
        self.assertIsNotNone(setup_job)
        self.assertLess(
            setup_job.group("body").index("Checkout release policy"),
            setup_job.group("body").index("Validate formal release tag"),
        )

        keystore = _workflow_step(workflow, "Setup Keystore (Android)")
        signed_verify = _workflow_step(workflow, "Verify Android APK Signature")
        unsigned_verify = _workflow_step(workflow, "Verify Android validation APK is unsigned")
        alignment = _workflow_step(workflow, "Verify Android APK 16 KiB alignment")
        self.assertIn("matrix.platform == 'android' && env.SHOULD_SIGN == 'true'", keystore)
        self.assertIn("matrix.platform == 'android' && env.SHOULD_SIGN == 'true'", signed_verify)
        self.assertIn("matrix.platform == 'android' && env.SHOULD_SIGN != 'true'", unsigned_verify)
        self.assertIn("verify-apk", signed_verify)
        self.assertIn("--mode formal", signed_verify)
        self.assertIn("--mode unsigned-validation", unsigned_verify)
        self.assertIn("if: matrix.platform == 'android'", alignment)
        self.assertIn('"$ZIPALIGN" -c -P 16 -v 4 "${APK_FILES[0]}"', alignment)
        signing_tool = (ROOT / "tool" / "android_signing_policy.py").read_text(
            encoding="utf-8"
        )
        self.assertIn("apk_status=UNKNOWN", signing_tool)
        for marker in ("AndroidManifest.xml", "classes.dex", "APK Sig Block 42", ".idsig"):
            self.assertIn(marker, signing_tool)
        build = _workflow_step(workflow, "Build Fluxora (Non-Windows)")
        for name in (
            "FLUXORA_ANDROID_KEY_ALIAS",
            "FLUXORA_ANDROID_STORE_PASSWORD",
            "FLUXORA_ANDROID_KEY_PASSWORD",
        ):
            self.assertIn(f"{name}:", build)
            self.assertIn("matrix.platform == 'android' && env.SHOULD_SIGN == 'true'", build)
        self.assertNotIn("android/local.properties", keystore)
        self.assertNotIn("android/local.properties", workflow)
        self.assertIn("inputs.release_validation == true", workflow)
        self.assertIn("&& startsWith(github.ref, 'refs/tags/v')", workflow)
        self.assertIn(
            "inputs.release_validation == true && inputs.authorize_formal_signing == true",
            sign_expression,
        )
        self.assertIn("-signed-validation", workflow)
        self.assertIn("-unsigned-validation", workflow)
        self.assertLess(
            workflow.index("Verify Android APK 16 KiB alignment"),
            workflow.index("Upload Artifacts (Non-Linux)"),
        )
        upload_job = re.search(r"(?ms)^  upload:\n(?P<body>.*)\Z", workflow)
        self.assertIsNotNone(upload_job)
        self.assertRegex(
            upload_job.group("body"),
            r"(?m)^\s+if: github\.event_name == 'push' && startsWith\(github\.ref, 'refs/tags/v'\)$",
        )

    def test_gradle_requires_explicit_release_mode_and_clears_release_signing_for_validation(self) -> None:
        gradle = GRADLE_PATH.read_text(encoding="utf-8")
        self.assertIn("FLUXORA_ANDROID_SIGNING_MODE", gradle)
        self.assertIn("gradle.taskGraph.whenReady", gradle)
        self.assertIn("allTasks.any", gradle)
        self.assertIn("releaseBuildRequested && androidSigningMode == null", gradle)
        self.assertIn("releaseBuildRequested && usesFormalSigning", gradle)
        self.assertIn("FLUXORA_ANDROID_STORE_PASSWORD", gradle)
        self.assertIn("FLUXORA_ANDROID_KEY_ALIAS", gradle)
        self.assertIn("FLUXORA_ANDROID_KEY_PASSWORD", gradle)
        self.assertRegex(
            gradle,
            re.compile(r"signingConfig = if \(usesFormalSigning\).*?else \{\s*null", re.S),
        )
        self.assertRegex(
            gradle,
            re.compile(r"if \(usesFormalSigning\) \{\s*rootProject\.file\(\"local\.properties\"\)", re.S),
        )
        for name, property_name in (
            ("mStorePassword", "storePassword"),
            ("mKeyAlias", "keyAlias"),
            ("mKeyPassword", "keyPassword"),
        ):
            self.assertRegex(
                gradle,
                re.compile(
                    rf"val {name}: String\? = if \(usesFormalSigning\) \{{"
                    rf"\s*\(System\.getenv\(\"FLUXORA_ANDROID_[A-Z_]+\"\)"
                    rf"\s*\?: localProperties\.getProperty\(\"{property_name}\"\)\)"
                    rf".*?\}}\s*else null",
                    re.S,
                ),
            )

    def test_unsigned_apk_has_no_v1_or_v2_v3_signature(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "unsigned.apk"
            _make_apk(apk)
            run = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 1, b"", UNSIGNED_APKSIGNER_STDERR
                )
            )
            self.assertEqual(
                "UNSIGNED_VALID_APK",
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run),
            )
            _make_apk(apk, {"classes.dex": _dex_fixture(41)})
            self.assertEqual(
                "UNSIGNED_VALID_APK",
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run),
            )
            _make_apk(apk, {"classes2.dex": _dex_fixture(41)})
            self.assertEqual(
                "UNSIGNED_VALID_APK",
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run),
            )

            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "signature material"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "INVALID_SIGNATURE")

            for scheme_id in (0x7109871A, 0xF05368C0, 0x1B93AD61):
                with self.subTest(scheme_id=hex(scheme_id)):
                    _make_apk(apk)
                    _add_signing_block(apk, scheme_id)
                    with self.assertRaisesRegex(
                        policy.ApkVerificationError, "signature material"
                    ) as raised:
                        policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
                    self.assertEqual(raised.exception.status, "INVALID_SIGNATURE")

    def test_apksigner_errors_are_not_classified_as_unsigned(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "unsigned.apk"
            _make_apk(apk)
            diagnostics = (
                (1, b"", b"DOES NOT VERIFY\n"),
                (1, b"", b'Exception in thread "main" ApkFormatException\n'),
                (1, b"", b"DOES NOT VERIFY\nERROR: unsupported APK format\n"),
                (2, b"", UNSIGNED_APKSIGNER_STDERR),
                (1, b"unexpected output", UNSIGNED_APKSIGNER_STDERR),
            )
            for returncode, stdout, stderr in diagnostics:
                with self.subTest(returncode=returncode, stdout=stdout, stderr=stderr):
                    run = Mock(
                        return_value=subprocess.CompletedProcess(
                            ["apksigner"], returncode, stdout, stderr
                        )
                    )
                    with self.assertRaisesRegex(
                        policy.ApkVerificationError, "unrecognized diagnostic"
                    ) as raised:
                        policy.verify_apk(
                            apk,
                            "unsigned-validation",
                            "apksigner",
                            run=run,
                        )
                    self.assertEqual(raised.exception.status, "UNKNOWN")

    def test_unsigned_apk_fails_if_apksigner_reports_a_valid_signature(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "unsigned.apk"
            _make_apk(apk)
            _add_signing_block(apk, 0x7109871A)
            run = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 0, b"Signer #1 certificate SHA-256 digest: " + b"0" * 64, b""
                )
            )
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "signed"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "SIGNED_APK")

            _make_apk(apk)
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "unrecognized signature format"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "UNKNOWN")

    def test_formal_apk_must_match_configured_keystore_certificate(self) -> None:
        certificate = b"synthetic test certificate"
        certificate_digest = hashlib.sha256(certificate).hexdigest()
        with _temporary_directory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "signed.apk"
            keystore = root / "synthetic.keystore"
            keystore.write_bytes(b"test fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})

            def successful_run(command: list[str], **kwargs: object) -> subprocess.CompletedProcess[bytes]:
                if command[0] == "apksigner":
                    output = f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n".encode()
                    return subprocess.CompletedProcess(command, 0, output, b"")
                return subprocess.CompletedProcess(command, 0, certificate, b"")

            self.assertEqual(
                "SIGNED_APK",
                policy.verify_apk(
                    apk,
                    "formal",
                    "apksigner",
                    keystore=keystore,
                    key_alias="synthetic",
                    keytool="keytool",
                    store_password="synthetic-only",
                    run=successful_run,
                ),
            )

            def wrong_signer(command: list[str], **kwargs: object) -> subprocess.CompletedProcess[bytes]:
                if command[0] == "apksigner":
                    output = f"Signer #1 certificate SHA-256 digest: {'0' * 64}\n".encode()
                    return subprocess.CompletedProcess(command, 0, output, b"")
                return subprocess.CompletedProcess(command, 0, certificate, b"")

            with self.assertRaisesRegex(ValueError, "does not match") as raised:
                policy.verify_apk(
                    apk,
                    "formal",
                    "apksigner",
                    keystore=keystore,
                    key_alias="synthetic",
                    keytool="keytool",
                    store_password="synthetic-only",
                    run=wrong_signer,
                )
            self.assertIn("1 distinct", str(raised.exception))
            self.assertNotIn(certificate_digest, str(raised.exception))

    def test_formal_apk_accepts_supported_apksigner_certificate_formats(self) -> None:
        certificate = b"synthetic test certificate"
        certificate_digest = hashlib.sha256(certificate).hexdigest()
        colon_digest = ":".join(
            certificate_digest[index : index + 2]
            for index in range(0, len(certificate_digest), 2)
        )
        outputs = (
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n",
            f"V2 Signer: certificate SHA-256 digest: {certificate_digest}\r\n",
            f"Signer (minSdkVersion=28, maxSdkVersion=33) "
            f"certificate SHA-256 digest: {colon_digest.upper()}\n",
            f"Signer (minSdkVersion=35 (dev release=true), maxSdkVersion=2147483647) "
            f"certificate SHA-256 digest: {certificate_digest}\n",
            f"Number of signers: 1\n"
            f"Signer (minSdkVersion=28, maxSdkVersion=32) "
            f"certificate SHA-256 digest: {certificate_digest}\n"
            f"Signer (minSdkVersion=33 (dev release=true), "
            f"maxSdkVersion=2147483647) certificate SHA-256 digest: "
            f"{certificate_digest}\n",
            f"Number of signers: 1\n"
            f"Signer #1 certificate DN: CN=Synthetic\n"
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
            f"Signer #1 public key SHA-256 digest: {'f' * 64}\n"
            f"Source Stamp Signer certificate SHA-256 digest: {'0' * 64}\n",
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n",
            f"Signer (minSdkVersion=28, maxSdkVersion=32) "
            f"certificate SHA-256 digest: {certificate_digest}\n"
            f"Signer (minSdkVersion=28, maxSdkVersion=32) "
            f"certificate SHA-256 digest: {certificate_digest}\n",
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
            f"V2 Signer: certificate SHA-256 digest: {certificate_digest}\n",
        )
        with _temporary_directory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "signed.apk"
            keystore = root / "synthetic.keystore"
            keystore.write_bytes(b"test fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})

            for output in outputs:
                def run(
                    command: list[str], **kwargs: object
                ) -> subprocess.CompletedProcess[bytes]:
                    if command[0] == "apksigner":
                        return subprocess.CompletedProcess(
                            command, 0, output.encode(), b""
                        )
                    return subprocess.CompletedProcess(command, 0, certificate, b"")

                with self.subTest(output=output.splitlines()[0]):
                    self.assertEqual(
                        "SIGNED_APK",
                        policy.verify_apk(
                            apk,
                            "formal",
                            "apksigner",
                            keystore=keystore,
                            key_alias="synthetic",
                            keytool="keytool",
                            store_password="synthetic-only",
                            run=run,
                        ),
                    )

    def test_formal_apk_rejects_missing_or_unrecognized_signer_digests(self) -> None:
        certificate = b"synthetic test certificate"
        certificate_digest = hashlib.sha256(certificate).hexdigest()
        unknown_outputs = (
            b"",
            f"Signer #1 public key SHA-256 digest: {certificate_digest}\n".encode(),
            f"Source Stamp Signer certificate SHA-256 digest: {certificate_digest}\n".encode(),
            f"Signer #1 certificate SHA-256 digest: {'a' * 63}\n".encode(),
            b"Signer #1 certificate SHA-256 digest\n",
            b"Signer #1 certificate SHA-256 digest : " + b"0" * 64 + b"\n",
            b"Signer #1 certificate SHA-256 digest: AA:BB\n",
            f"Unknown Signer certificate SHA-256 digest: {certificate_digest}\n".encode(),
            (
                f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
                f"Unknown Signer certificate SHA-256 digest: {certificate_digest}\n"
            ).encode(),
            (
                f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
                "Signer #2 certificate SHA-256 digest\n"
            ).encode(),
        )
        with _temporary_directory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "signed.apk"
            keystore = root / "synthetic.keystore"
            keystore.write_bytes(b"test fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})

            for output in unknown_outputs:
                def run(
                    command: list[str], **kwargs: object
                ) -> subprocess.CompletedProcess[bytes]:
                    if command[0] == "apksigner":
                        return subprocess.CompletedProcess(command, 0, output, b"")
                    return subprocess.CompletedProcess(command, 0, certificate, b"")

                with self.subTest(output=output[:90]):
                    with self.assertRaises(policy.ApkVerificationError) as raised:
                        policy.verify_apk(
                            apk,
                            "formal",
                            "apksigner",
                            keystore=keystore,
                            key_alias="synthetic",
                            keytool="keytool",
                            store_password="synthetic-only",
                            run=run,
                        )
                    self.assertEqual(raised.exception.status, "UNKNOWN")
                    self.assertNotIn(certificate_digest, str(raised.exception))

            def stderr_only(
                command: list[str], **kwargs: object
            ) -> subprocess.CompletedProcess[bytes]:
                if command[0] == "apksigner":
                    return subprocess.CompletedProcess(
                        command,
                        0,
                        b"",
                        f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n".encode(),
                    )
                return subprocess.CompletedProcess(command, 0, certificate, b"")

            with self.assertRaises(policy.ApkVerificationError) as raised:
                policy.verify_apk(
                    apk,
                    "formal",
                    "apksigner",
                    keystore=keystore,
                    key_alias="synthetic",
                    keytool="keytool",
                    store_password="synthetic-only",
                    run=stderr_only,
                )
            self.assertEqual(raised.exception.status, "UNKNOWN")

    def test_formal_apk_rejects_additional_distinct_signer_digests_in_any_order(self) -> None:
        certificate = b"synthetic test certificate"
        certificate_digest = hashlib.sha256(certificate).hexdigest()
        wrong_digest = "0" * 64
        outputs = (
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n"
            f"V2 Signer: certificate SHA-256 digest: {wrong_digest}\n",
            f"V2 Signer: certificate SHA-256 digest: {wrong_digest}\n"
            f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n",
        )
        with _temporary_directory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "signed.apk"
            keystore = root / "synthetic.keystore"
            keystore.write_bytes(b"test fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})

            for output in outputs:
                def run(
                    command: list[str], **kwargs: object
                ) -> subprocess.CompletedProcess[bytes]:
                    if command[0] == "apksigner":
                        return subprocess.CompletedProcess(
                            command, 0, output.encode(), b""
                        )
                    return subprocess.CompletedProcess(command, 0, certificate, b"")

                with self.assertRaises(policy.ApkVerificationError) as raised:
                    policy.verify_apk(
                        apk,
                        "formal",
                        "apksigner",
                        keystore=keystore,
                        key_alias="synthetic",
                        keytool="keytool",
                        store_password="synthetic-only",
                        run=run,
                    )
                self.assertEqual(raised.exception.status, "INVALID_SIGNATURE")
                self.assertIn("2 distinct", str(raised.exception))
                self.assertNotIn(certificate_digest, str(raised.exception))

    def test_formal_apk_rejects_incomplete_signer_records(self) -> None:
        certificate = b"synthetic independent test certificate"
        expected_digest = hashlib.sha256(certificate).hexdigest()
        expected_hex = expected_digest.encode()
        cases = (
            (
                "v2_declared_two_incomplete",
                b"Number of signers: 2\nV2 Signer: certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "count_two_missing_second",
                b"Number of signers: 2\nSigner #1 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "second_dn_without_digest",
                b"Signer #1 certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner #2 certificate DN: CN=Synthetic",
                "UNKNOWN",
            ),
            (
                "two_second_dn_only",
                b"Number of signers: 2\nSigner #1 certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner #2 certificate DN: CN=Synthetic",
                "UNKNOWN",
            ),
            (
                "only_number_2",
                b"Number of signers: 1\nSigner #2 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "two_distinct_signer_indices_same_digest",
                b"Number of signers: 2\nSigner #1 certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner #2 certificate SHA-256 digest: "
                + expected_hex,
                "INVALID_SIGNATURE",
            ),
            (
                "sdk_second_dn_only",
                b"Number of signers: 1\n"
                b"Signer (minSdkVersion=33 (dev release=true), "
                b"maxSdkVersion=2147483647) certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner (minSdkVersion=33, maxSdkVersion=2147483647) "
                b"certificate DN: CN=Synthetic",
                "UNKNOWN",
            ),
            (
                "conflicting_counts",
                b"Number of signers: 1\nNumber of signers: 2\n"
                b"Signer #1 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "zero_with_digest",
                b"Number of signers: 0\nSigner #1 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "malformed_count",
                b"Number of signers: one\nSigner #1 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "numbered_gap_without_count",
                b"Signer #1 certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner #3 certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
            (
                "one_sdk_range_has_conflicting_records",
                b"Number of signers: 1\n"
                b"Signer (minSdkVersion=28, maxSdkVersion=32) "
                b"certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner (minSdkVersion=28, maxSdkVersion=32) "
                b"certificate SHA-256 digest: "
                + b"0" * 64,
                "UNKNOWN",
            ),
            (
                "complete_sdk_ranges_with_different_identities",
                b"Number of signers: 1\n"
                b"Signer (minSdkVersion=28, maxSdkVersion=32) "
                b"certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner (minSdkVersion=33, maxSdkVersion=2147483647) "
                b"certificate SHA-256 digest: "
                + b"0" * 64,
                "INVALID_SIGNATURE",
            ),
            (
                "valid_record_with_malformed_second_record",
                b"Number of signers: 1\nSigner #1 certificate SHA-256 digest: "
                + expected_hex
                + b"\nSigner #2 certificate SHA-256 digest: AA",
                "UNKNOWN",
            ),
            (
                "v2_record_cannot_satisfy_count_two",
                b"Number of signers: 2\nV2 Signer: certificate SHA-256 digest: "
                + expected_hex,
                "UNKNOWN",
            ),
        )
        with _temporary_directory() as temp_dir:
            root = Path(temp_dir)
            apk = root / "signed.apk"
            keystore = root / "synthetic.keystore"
            keystore.write_bytes(b"synthetic fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})

            for name, output, expected_status in cases:
                def run(
                    command: list[str], **kwargs: object
                ) -> subprocess.CompletedProcess[bytes]:
                    if command[0] == "apksigner":
                        return subprocess.CompletedProcess(command, 0, output, b"")
                    return subprocess.CompletedProcess(command, 0, certificate, b"")

                with self.subTest(case=name):
                    try:
                        result = policy.verify_apk(
                            apk,
                            "formal",
                            "apksigner",
                            keystore=keystore,
                            key_alias="synthetic",
                            keytool="keytool",
                            store_password="synthetic-only",
                            run=run,
                        )
                    except policy.ApkVerificationError as error:
                        result = error.status
                    self.assertEqual(expected_status, result)

    def test_formal_apk_rejects_missing_keystore_or_failed_apksigner(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "signed.apk"
            keystore = Path(temp_dir) / "synthetic.keystore"
            keystore.write_bytes(b"test fixture only")
            _make_apk(apk, {"META-INF/CERT.SF": b"v1"})
            verified = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 0, b"Signer #1 certificate SHA-256 digest: " + b"0" * 64, b""
                )
            )
            with self.assertRaisesRegex(ValueError, "configuration is incomplete"):
                policy.verify_apk(apk, "formal", "apksigner", run=verified)
            failed = Mock(
                return_value=subprocess.CompletedProcess(["apksigner"], 1, b"", b"invalid signature")
            )
            with self.assertRaisesRegex(ValueError, "signature verification failed"):
                policy.verify_apk(
                    apk,
                    "formal",
                    "apksigner",
                    keystore=Path(temp_dir) / "missing",
                    key_alias="synthetic",
                    store_password="synthetic-only",
                    run=failed,
                )
            certificate = b"synthetic test certificate"
            certificate_digest = hashlib.sha256(certificate).hexdigest()

            def failed_keytool(
                command: list[str], **kwargs: object
            ) -> subprocess.CompletedProcess[bytes]:
                if command[0] == "apksigner":
                    return subprocess.CompletedProcess(
                        command,
                        0,
                        f"Signer #1 certificate SHA-256 digest: {certificate_digest}\n".encode(),
                        b"",
                    )
                return subprocess.CompletedProcess(command, 1, b"", b"synthetic failure")

            with self.assertRaisesRegex(ValueError, "certificate could not be exported") as raised:
                policy.verify_apk(
                    apk,
                    "formal",
                    "apksigner",
                    keystore=keystore,
                    key_alias="synthetic",
                    keytool="keytool",
                    store_password="synthetic-only",
                    run=failed_keytool,
                )
            self.assertEqual(raised.exception.status, "INVALID_SIGNATURE")

    def test_corrupt_zip_and_invalid_signing_block_are_rejected(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "corrupt.apk"
            apk.write_bytes(b"not an APK")
            run = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 1, b"", UNSIGNED_APKSIGNER_STDERR
                )
            )
            with self.assertRaisesRegex(policy.ApkVerificationError, "invalid Android structure"):
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)

            _make_apk(apk)
            _add_signing_block(apk, 0x7109871A)
            data = bytearray(apk.read_bytes())
            eocd = data.rfind(b"PK\x05\x06")
            central_directory_offset = struct.unpack_from("<I", data, eocd + 16)[0]
            data[central_directory_offset - 16 : central_directory_offset] = b"APK Sig Block 41"
            apk.write_bytes(data)
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "signing block is malformed"
            ):
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)

    def test_zip_decompression_errors_are_classified_as_corrupted(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "corrupt.apk"
            _make_apk(apk)
            with patch.object(
                policy,
                "_central_directory_offset",
                side_effect=zlib.error("synthetic malformed deflate stream"),
            ):
                with self.assertRaisesRegex(
                    policy.ApkVerificationError, "invalid Android structure"
                ) as raised:
                    policy.verify_apk(
                        apk,
                        "unsigned-validation",
                        "apksigner",
                        run=Mock(),
                    )
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

    def test_unsigned_verification_rejects_missing_or_malformed_android_content(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "invalid.apk"
            run = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 1, b"", UNSIGNED_APKSIGNER_STDERR
                )
            )
            with zipfile.ZipFile(apk, "w") as archive:
                archive.writestr("classes.dex", _dex_fixture())
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            _make_apk(apk)
            _make_apk(apk, {"classes.dex": b"\0" * 112})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ):
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)

            _make_apk(apk, {"AndroidManifest.xml": b"\x03\x00\x08\x00"})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ):
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)

            _make_apk(apk)
            with zipfile.ZipFile(apk, "a") as archive:
                archive.writestr("classes.dex", _dex_fixture())
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ):
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)

            damaged_dex = bytearray(_dex_fixture())
            damaged_dex[-1] ^= 0x01
            _make_apk(apk, {"classes.dex": bytes(damaged_dex)})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            damaged_checksum = bytearray(_dex_fixture())
            damaged_checksum[8] ^= 0x01
            _make_apk(apk, {"classes.dex": bytes(damaged_checksum)})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            damaged_multidex = bytearray(_dex_fixture())
            damaged_multidex[-1] ^= 0x01
            _make_apk(apk, {"classes2.dex": bytes(damaged_multidex)})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            for map_offset in (0, 108, 0xFFFFFFFC):
                damaged_map = bytearray(_dex_fixture())
                struct.pack_into("<I", damaged_map, 52, map_offset)
                _make_apk(apk, {"classes.dex": bytes(damaged_map)})
                with self.assertRaisesRegex(
                    policy.ApkVerificationError, "invalid Android structure"
                ) as raised:
                    policy.verify_apk(
                        apk,
                        "unsigned-validation",
                        "apksigner",
                        run=run,
                    )
                self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            damaged_map_entries = bytearray(_dex_fixture())
            struct.pack_into("<I", damaged_map_entries, 112, 0xFFFFFFFF)
            _make_apk(apk, {"classes.dex": bytes(damaged_map_entries)})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

            damaged_section = bytearray(_dex_fixture())
            struct.pack_into("<II", damaged_section, 56, 1, 0xFFFFFFFF)
            damaged_section[12:32] = hashlib.sha1(damaged_section[32:]).digest()
            struct.pack_into(
                "<I",
                damaged_section,
                8,
                zlib.adler32(damaged_section[12:]) & 0xFFFFFFFF,
            )
            _make_apk(apk, {"classes.dex": bytes(damaged_section)})
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "invalid Android structure"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "CORRUPTED_APK")

    def test_unknown_signing_block_and_external_signature_sidecar_are_not_unsigned(self) -> None:
        with _temporary_directory() as temp_dir:
            apk = Path(temp_dir) / "unknown.apk"
            _make_apk(apk)
            _add_signing_block(apk, 0xDEADBEEF)
            run = Mock(
                return_value=subprocess.CompletedProcess(
                    ["apksigner"], 1, b"", UNSIGNED_APKSIGNER_STDERR
                )
            )
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "unrecognized signing block"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "UNKNOWN")

            _make_apk(apk)
            Path(str(apk) + ".idsig").write_bytes(b"synthetic signature sidecar")
            with self.assertRaisesRegex(
                policy.ApkVerificationError, "external signature sidecar"
            ) as raised:
                policy.verify_apk(apk, "unsigned-validation", "apksigner", run=run)
            self.assertEqual(raised.exception.status, "UNKNOWN")


if __name__ == "__main__":
    unittest.main()
