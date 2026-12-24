package com.voiddevelopers.keep_links

import android.Manifest
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import androidx.activity.result.contract.ActivityResultContracts
import androidx.annotation.RequiresApi
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Serves `DownloadsStorage` in Dart: the export folder and the ZIP picker. */
class MainActivity : FlutterFragmentActivity() {
    /** One at a time, so two calls never write to the export folder together. */
    private val fileDispatcher = Dispatchers.IO.limitedParallelism(1)

    /** Set while the storage permission dialog is open. */
    private var permissionAnswer: CompletableDeferred<Boolean>? = null

    /** Set while a ZIP file is being picked. */
    private var pickedZip: CompletableDeferred<Uri?>? = null

    private val permissionLauncher =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
            permissionAnswer?.complete(granted)
            permissionAnswer = null
        }

    private val zipPickerLauncher =
        registerForActivityResult(OpenFromDownloads()) { uri -> pickedZip?.complete(uri) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Left over if the app was killed during an import.
        importCopy().delete()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "keep_links/downloads")
            .setMethodCallHandler(::onMethodCall)
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "createExportFolder" -> reply(result) { createExportFolder() }

            "saveExport" -> {
                val fileName = call.argument<String>("fileName")
                val sourcePath = call.argument<String>("sourcePath")
                if (fileName == null || sourcePath == null) {
                    result.error("bad_arguments", "fileName and sourcePath are required", null)
                    return
                }
                reply(result) { saveExport(fileName, File(sourcePath)) }
            }

            "pickZip" -> reply(result) { pickZip() }
            else -> result.notImplemented()
        }
    }

    /** Sends the value of [work], or its failure, to Dart. */
    private fun reply(result: MethodChannel.Result, work: suspend () -> Any?) {
        lifecycleScope.launch {
            try {
                val value = work()
                result.success(if (value is Unit) null else value)
            } catch (e: CancellationException) {
                throw e
            } catch (e: PermissionDeniedException) {
                result.error("permission_denied", e.message, null)
            } catch (e: Exception) {
                result.error("file_error", e.toString(), null)
            }
        }
    }

    // Android 10 and newer write to Downloads through MediaStore, without a permission.
    private fun hasStoragePermission() =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ||
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED

    private suspend fun ensureStoragePermission() {
        if (hasStoragePermission()) return
        // One dialog answers every waiting call.
        val answer = permissionAnswer ?: CompletableDeferred<Boolean>().also {
            permissionAnswer = it
            permissionLauncher.launch(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        }
        if (!answer.await()) throw PermissionDeniedException()
    }

    /** Never asks for the permission: this runs when the app opens. */
    private suspend fun createExportFolder() {
        if (!hasStoragePermission()) return
        withContext(fileDispatcher) { ensureNoMediaFile() }
    }

    private suspend fun saveExport(fileName: String, source: File) {
        ensureStoragePermission()
        withContext(fileDispatcher) {
            // May be missing: skipped or failed at app start, or deleted since.
            ensureNoMediaFile()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                saveWithMediaStore(fileName, source)
            } else {
                val file = File(exportFolder(), fileName)
                try {
                    source.copyTo(file, overwrite = true)
                } catch (e: IOException) {
                    file.delete()
                    throw e
                }
            }
        }
    }

    /** The path of a copy of the picked ZIP, or `null` if the user cancelled. */
    private suspend fun pickZip(): String? {
        check(pickedZip == null) { "The file picker is already open" }
        val picked = CompletableDeferred<Uri?>()
        pickedZip = picked
        try {
            zipPickerLauncher.launch(arrayOf(ZIP_TYPE, "application/x-zip-compressed"))
            val uri = picked.await() ?: return null
            return withContext(fileDispatcher) { copyToCache(uri) }
        } finally {
            pickedZip = null
        }
    }

    /** The export folder as a file path, created if missing. */
    @Suppress("DEPRECATION")
    private fun exportFolder(): File {
        val downloads =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val folder = File(downloads, EXPORT_SUB_FOLDER)
        if (!folder.isDirectory && !folder.mkdirs()) {
            throw IOException("Could not create $folder")
        }
        return folder
    }

    /** Adds `.nomedia`, which also creates the export folder. */
    private fun ensureNoMediaFile() {
        // Only Android 10 can't write to Downloads by file path. Android 11 and newer
        // can, and their MediaStore renames a file name that starts with a dot.
        if (Build.VERSION.SDK_INT == Build.VERSION_CODES.Q) {
            addNoMediaFileWithMediaStore()
        } else {
            createNoMediaFile()
        }
    }

    private fun createNoMediaFile() {
        val noMedia = File(exportFolder(), NO_MEDIA)
        // `createNewFile` returns false, without failing, if the file is already there.
        if (!noMedia.exists()) noMedia.createNewFile()
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun addNoMediaFileWithMediaStore() {
        if (hasNoMediaFile()) return
        val uri = insertDownload(NO_MEDIA, "application/octet-stream", pending = false)
        // A file from an earlier install may be hidden from the query above.
        // MediaStore then renames the new one, which is removed again.
        val name = contentResolver
            .query(uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        if (name != NO_MEDIA) {
            contentResolver.delete(uri, null, null)
            return
        }
        // Writing creates the file itself.
        openForWriting(uri).close()
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun hasNoMediaFile(): Boolean {
        val selection = "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                "${MediaStore.MediaColumns.RELATIVE_PATH} = ?"
        return contentResolver.query(
            MediaStore.Downloads.EXTERNAL_CONTENT_URI,
            arrayOf(MediaStore.MediaColumns._ID),
            selection,
            arrayOf(NO_MEDIA, RELATIVE_PATH),
            null,
        )?.use { it.count > 0 } ?: false
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveWithMediaStore(fileName: String, source: File) {
        val uri = insertDownload(fileName, ZIP_TYPE, pending = true)
        try {
            openForWriting(uri).use { output -> source.inputStream().use { it.copyTo(output) } }
            val done = ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }
            contentResolver.update(uri, done, null, null)
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            throw e
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun insertDownload(fileName: String, mimeType: String, pending: Boolean): Uri {
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(MediaStore.MediaColumns.RELATIVE_PATH, RELATIVE_PATH)
            put(MediaStore.MediaColumns.IS_PENDING, if (pending) 1 else 0)
        }
        return contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("MediaStore did not add $fileName")
    }

    private fun openForWriting(uri: Uri) =
        contentResolver.openOutputStream(uri) ?: throw IOException("Cannot write $uri")

    private fun copyToCache(uri: Uri): String {
        val copy = importCopy()
        val input = contentResolver.openInputStream(uri) ?: throw IOException("Cannot read $uri")
        try {
            input.use { source -> copy.outputStream().use { source.copyTo(it) } }
        } catch (e: IOException) {
            copy.delete()
            throw e
        }
        return copy.path
    }

    /** Where the picked ZIP is copied to. Dart deletes it after the import. */
    private fun importCopy() = File(cacheDir, "import.zip")

    private class PermissionDeniedException : Exception("Storage permission was refused")

    /** The system file picker, starting at Downloads. */
    private class OpenFromDownloads : ActivityResultContracts.OpenDocument() {
        override fun createIntent(context: Context, input: Array<String>): Intent =
            super.createIntent(context, input).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                putExtra(
                    DocumentsContract.EXTRA_INITIAL_URI,
                    DocumentsContract.buildDocumentUri(
                        "com.android.providers.downloads.documents",
                        "downloads",
                    ),
                )
            }
    }

    private companion object {
        const val NO_MEDIA = ".nomedia"
        const val ZIP_TYPE = "application/zip"
        const val EXPORT_SUB_FOLDER = "keep_links/exports"
        const val RELATIVE_PATH = "Download/$EXPORT_SUB_FOLDER/"
    }
}
