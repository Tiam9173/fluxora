package io.fluxora.app

import android.app.Application
import android.content.pm.ProviderInfo
import android.os.CancellationSignal
import android.os.OperationCanceledException
import android.provider.DocumentsContract.Document
import java.io.File
import java.io.FileNotFoundException
import java.nio.file.Files
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28, 34], manifest = Config.NONE, application = Application::class)
class FilesProviderTest {
    private val provider = FilesProvider()
    private val app get() = RuntimeEnvironment.getApplication()

    @Before fun setup() {
        provider.attachInfo(app, ProviderInfo().apply {
            authority = "io.fluxora.app.files"
            exported = true
            grantUriPermissions = true
            readPermission = "android.permission.MANAGE_DOCUMENTS"
            writePermission = readPermission
        })
    }

    @Test fun onlyExplicitDocumentsAreVisibleAndNoDeleteIsAdvertised() {
        val privateFile = File(app.filesDir, "config.yaml").apply { writeText("private") }
        val name = provider.createDocument("/", "text/plain", "report.txt")
        val saved = File(app.filesDir, "exports/$name").apply { writeText("export") }
        provider.queryChildDocuments("/", null, sortOrder = null).use {
            assertEquals(1, it.count)
            assertTrue(it.moveToFirst())
            assertEquals(name, it.getString(it.getColumnIndexOrThrow(Document.COLUMN_DOCUMENT_ID)))
            val flags = it.getInt(it.getColumnIndexOrThrow(Document.COLUMN_FLAGS))
            assertEquals(0, flags and Document.FLAG_SUPPORTS_DELETE)
            assertTrue(flags and Document.FLAG_SUPPORTS_WRITE != 0)
        }
        assertTrue(provider.isChildDocument("/", saved.absolutePath))
        provider.queryDocument(saved.absolutePath, arrayOf(Document.COLUMN_SIZE)).use {
            assertTrue(it.moveToFirst())
            assertEquals(6L, it.getLong(0))
        }
        for (id in listOf(privateFile.path, "../config.yaml", "dir/sub", app.cacheDir.path)) {
            assertFalse(provider.isChildDocument("/", id))
            assertThrows(FileNotFoundException::class.java) { provider.openDocument(id, "w", null) }
            assertThrows(FileNotFoundException::class.java) { provider.queryDocument(id, null) }
        }
        assertEquals("private", privateFile.readText())
        assertThrows(FileNotFoundException::class.java) { provider.createDocument("/", "text/plain", name) }
        assertEquals("export", saved.readText())
        assertThrows(OperationCanceledException::class.java) {
            provider.openDocument(name, "r", CancellationSignal().apply { cancel() })
        }
        Files.delete(saved.toPath())
        assertThrows(FileNotFoundException::class.java) { provider.openDocument(name, "w", null) }
        assertFalse(saved.exists())
    }

    @Test fun directoryAndHiddenDocumentsAreNotExported() {
        val directory = File(app.filesDir, "exports").apply { mkdirs() }
        File(directory, ".internal").writeText("test")
        File(directory, "nested").mkdir()
        provider.queryChildDocuments("/", null, sortOrder = null).use { assertEquals(0, it.count) }
        for (id in listOf("nested", ".internal", "/", "../private")) {
            assertThrows(FileNotFoundException::class.java) { provider.openDocument(id, "r", null) }
            assertThrows(FileNotFoundException::class.java) { provider.createDocument("/", "text/plain", id) }
        }
    }
}
