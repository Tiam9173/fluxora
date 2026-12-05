"""Run the actual LocalBinder body against controlled Binder replies on the JVM.

This checks service side effects without starting Android, Flutter, or a VPN.
Android Binder driver/device validation remains a separate check.
"""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[2]


def kotlin_toolchain():
    cache = Path(os.environ.get("GRADLE_USER_HOME", Path.home() / ".gradle"))
    modules = cache / "caches/modules-2/files-2.1"
    compilers = sorted(
        (modules / "org.jetbrains.kotlin/kotlin-compiler-embeddable").glob("*/*/*.pom"),
        reverse=True,
    )
    java = shutil.which("java")
    if not java or not compilers:
        return None
    ns = {"m": "http://maven.apache.org/POM/4.0.0"}
    for pom in compilers:
        compiler = next(pom.parent.glob("*.jar"), None)
        # Gradle may place the POM and JAR in different content-hash folders.
        compiler = compiler or next(pom.parent.parent.glob("*/*.jar"), None)
        if not compiler:
            continue
        jars = [compiler]
        for dependency in ET.parse(pom).findall("m:dependencies/m:dependency", ns):
            group = dependency.findtext("m:groupId", namespaces=ns)
            artifact = dependency.findtext("m:artifactId", namespaces=ns)
            version = dependency.findtext("m:version", namespaces=ns)
            jar = next((modules / group / artifact / version).glob("*/*.jar"), None)
            if jar is None:
                break
            jars.append(jar)
        else:
            annotations = next((modules / "org.jetbrains/annotations").glob("*/*/*.jar"), None)
            if annotations:
                jars.append(annotations)
            return java, os.pathsep.join(map(str, jars))
    return None


class AndroidVpnBinderTest(unittest.TestCase):
    def test_unrecognized_and_failed_transactions_do_not_stop_vpn(self):
        toolchain = kotlin_toolchain()
        if toolchain is None:
            self.skipTest("A cached Kotlin compiler and Java are required for this isolated JVM test")
        source = (ROOT / "android/app/src/main/kotlin/io/fluxora/app/services/FluxoraVpnService.kt").read_text(encoding="utf-8")
        start = source.index("    inner class LocalBinder : Binder() {")
        end = source.index("\n    override fun onBind", start)
        binder = source[start:end]
        harness = """
class Parcel
open class Binder {
    protected open fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean =
        when (code) { 1 -> true; 2 -> error("stub IPC failure"); else -> false }
    fun transact(code: Int) = onTransact(code, Parcel(), null, 0)
}
class TilePlugin { var stops = 0; fun handleStop() { stops++ } }
object GlobalState {
    val tile = TilePlugin()
    fun getCurrentTilePlugin(): TilePlugin? = tile
}
object Log { fun e(tag: String, message: String) = Unit }
class FluxoraVpnService {
    companion object { const val TAG = "test" }
""" + binder + """
}
fun main() {
    val service = FluxoraVpnService()
    val binder = service.LocalBinder()
    check(binder.getService() === service)
    check(binder.transact(1))
    check(!binder.transact(777))
    check(GlobalState.tile.stops == 0) { "Unsupported Binder transaction stopped VPN" }
    check(!binder.transact(2))
    check(GlobalState.tile.stops == 0) { "Failed Binder transaction stopped VPN" }
    println("PASS: Binder replies preserve VPN state")
}
"""
        java, classpath = toolchain
        with tempfile.TemporaryDirectory(prefix="fluxora_binder_test_") as folder:
            root = Path(folder)
            kt = root / "BinderRegression.kt"
            kt.write_text(harness, encoding="utf-8")
            output = root / "classes"
            compile_result = subprocess.run(
                [java, "-cp", classpath, "org.jetbrains.kotlin.cli.jvm.K2JVMCompiler",
                 "-no-stdlib", "-no-reflect", "-classpath", classpath,
                 "-jvm-target", "17", "-d", str(output), str(kt)],
                capture_output=True, text=True, timeout=60,
            )
            self.assertEqual(compile_result.returncode, 0, compile_result.stdout + compile_result.stderr)
            run = subprocess.run(
                [java, "-cp", str(output) + os.pathsep + classpath, "BinderRegressionKt"],
                capture_output=True, text=True, timeout=15,
            )
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            self.assertIn("PASS: Binder replies preserve VPN state", run.stdout)


if __name__ == "__main__":
    unittest.main()
