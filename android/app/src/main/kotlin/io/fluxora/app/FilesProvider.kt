package io.fluxora.app

import android.database.Cursor
import android.database.MatrixCursor
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract.Document
import android.provider.DocumentsContract.Root
import android.provider.DocumentsProvider
import java.io.File
import java.io.FileNotFoundException

class FilesProvider : DocumentsProvider() {

    companion object {
        private const val DEFAULT_ROOT_ID = "0"

        private val DEFAULT_DOCUMENT_COLUMNS = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_MIME_TYPE,
            Document.COLUMN_FLAGS,
            Document.COLUMN_SIZE,
        )
        private val DEFAULT_ROOT_COLUMNS = arrayOf(
            Root.COLUMN_ROOT_ID,
            Root.COLUMN_FLAGS,
            Root.COLUMN_ICON,
            Root.COLUMN_TITLE,
            Root.COLUMN_SUMMARY,
            Root.COLUMN_DOCUMENT_ID
        )
    }

    override fun onCreate(): Boolean = true

    override fun queryRoots(projection: Array<String>?): Cursor = MatrixCursor(projection ?: DEFAULT_ROOT_COLUMNS).apply {
        newRow().apply {
            add(Root.COLUMN_ROOT_ID, DEFAULT_ROOT_ID)
            add(Root.COLUMN_FLAGS, Root.FLAG_LOCAL_ONLY or Root.FLAG_SUPPORTS_CREATE)
            add(Root.COLUMN_ICON, R.mipmap.ic_launcher)
            add(Root.COLUMN_TITLE, context!!.getString(R.string.fluxora))
            add(Root.COLUMN_SUMMARY, AppLocale.text(context!!, R.string.files_root_summary))
            add(Root.COLUMN_DOCUMENT_ID, "/")
        }
    }

    // Only documents saved explicitly to this root through the system picker
    // belong here. Never enumerate filesDir or resolve an arbitrary absolute ID.
    private fun exports(): File {
        val files = requireNotNull(context).filesDir.canonicalFile
        val dir = File(files, "exports")
        if (dir.canonicalFile != dir || (!dir.isDirectory && !dir.mkdir())) throw FileNotFoundException()
        return dir
    }

    private fun document(id: String, create: Boolean = false): File {
        val root = exports()
        if (id == "/" && !create) return root
        val file = if (!create && File(id).isAbsolute) File(id) else File(root, id)
        if (file.parentFile != root || file.canonicalFile != file || file.name.startsWith(".") ||
            file.name.any { it.isISOControl() || it == '\\' } || (!create && !file.isFile)
        ) throw FileNotFoundException()
        return file
    }

    override fun isChildDocument(parentDocumentId: String, documentId: String): Boolean =
        parentDocumentId == "/" && documentId != "/" && runCatching { document(documentId) }.isSuccess

    override fun queryChildDocuments(
        parentDocumentId: String,
        projection: Array<String>?,
        sortOrder: String?
    ): Cursor {
        if (parentDocumentId != "/") throw FileNotFoundException()
        val result = MatrixCursor(resolveDocumentProjection(projection))
        val entries = exports().listFiles() ?: throw FileNotFoundException()
        entries.forEach { file ->
            if (isChildDocument("/", file.name)) includeFile(result, file, file.name)
        }
        return result
    }

    override fun queryDocument(documentId: String, projection: Array<String>?): Cursor =
        MatrixCursor(resolveDocumentProjection(projection)).apply {
            includeFile(this, document(documentId), documentId)
        }

    override fun createDocument(parentDocumentId: String, mimeType: String, displayName: String): String {
        if (parentDocumentId != "/" || mimeType == Document.MIME_TYPE_DIR ||
            displayName.contains('/') || displayName.isBlank()
        ) throw FileNotFoundException()
        val file = document(displayName, create = true)
        if (!file.createNewFile()) throw FileNotFoundException()
        return file.name
    }

    override fun openDocument(
        documentId: String,
        mode: String,
        signal: CancellationSignal?
    ): ParcelFileDescriptor {
        signal?.throwIfCanceled()
        if (documentId == "/") throw FileNotFoundException()
        // DocumentsProvider enforces the caller's URI read/write grant. Do not
        // resurrect a removed document when a persisted write grant is stale.
        val flags = ParcelFileDescriptor.parseMode(mode) and ParcelFileDescriptor.MODE_CREATE.inv()
        return ParcelFileDescriptor.open(document(documentId), flags)
    }

    private fun includeFile(result: MatrixCursor, file: File, id: String) {
        result.newRow().apply {
            add(Document.COLUMN_DOCUMENT_ID, id)
            add(Document.COLUMN_DISPLAY_NAME, if (id == "/") AppLocale.text(context!!, R.string.files_root_summary) else file.name)
            add(Document.COLUMN_SIZE, file.length())
            add(Document.COLUMN_FLAGS, if (id == "/") Document.FLAG_DIR_SUPPORTS_CREATE else Document.FLAG_SUPPORTS_WRITE)
            add(Document.COLUMN_MIME_TYPE, getDocumentType(file))
        }
    }

    private fun getDocumentType(file: File): String =
        if (file.isDirectory) Document.MIME_TYPE_DIR else "application/octet-stream"

    private fun resolveDocumentProjection(projection: Array<String>?): Array<String> = projection ?: DEFAULT_DOCUMENT_COLUMNS
}
