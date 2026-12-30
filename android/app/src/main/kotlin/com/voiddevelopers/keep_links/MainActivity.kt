package com.voiddevelopers.keep_links

import android.Manifest
import android.content.ComponentName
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

class MainActivity : FlutterFragmentActivity() {
    private val fileDispatcher = Dispatchers.IO.limitedParallelism(1)

    private var permissionAnswer: CompletableDeferred<Boolean>? = null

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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "keep_links/downloads")
            .setMethodCallHandler(::onMethodCall)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "keep_links/skin")
            .setMethodCallHandler(::onSkinCall)
    }

    private var pendingIconSkin: String? = null

    private fun onSkinCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "setSkin") {
            result.notImplemented()
            return
        }
        val skin = call.argument<String>("skin")
        if (skin == null) {
            result.error("bad_arguments", "skin is required", null)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setSplashScreenTheme(launchThemeFor(skin))
        }
        pendingIconSkin = skin
        result.success(null)
    }

    override fun onStop() {
        super.onStop()
        val skin = pendingIconSkin ?: return
        pendingIconSkin = null
        showLauncherIcon(skin)
    }

    private fun showLauncherIcon(skin: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val chosen = if (skin in LAUNCHER_ALIASES) skin else "peach"
        setAliasEnabled(chosen, true)
        LAUNCHER_ALIASES.keys.filter { it != chosen }.forEach { setAliasEnabled(it, false) }
    }

    private fun setAliasEnabled(skin: String, enabled: Boolean) {
        val alias = LAUNCHER_ALIASES[skin] ?: return
        val component = ComponentName(this, "com.voiddevelopers.keep_links.$alias")
        val state = if (enabled) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } else {
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        }
        if (packageManager.getComponentEnabledSetting(component) == state) return
        packageManager.setComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
    }

    private fun launchThemeFor(skin: String) = when (skin) {
        "sage" -> R.style.LaunchTheme_Sage
        "lavender" -> R.style.LaunchTheme_Lavender
        "ocean" -> R.style.LaunchTheme_Ocean
        "rose" -> R.style.LaunchTheme_Rose
        else -> R.style.LaunchTheme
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

    private fun hasStoragePermission() =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ||
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED

    private suspend fun ensureStoragePermission() {
        if (hasStoragePermission()) return
        val answer = permissionAnswer ?: CompletableDeferred<Boolean>().also {
            permissionAnswer = it
            permissionLauncher.launch(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        }
        if (!answer.await()) throw PermissionDeniedException()
    }

    private suspend fun createExportFolder() {
        if (!hasStoragePermission()) return
        withContext(fileDispatcher) { ensureNoMediaFile() }
    }

    private suspend fun saveExport(fileName: String, source: File) {
        ensureStoragePermission()
        withContext(fileDispatcher) {
            ensureNoMediaFile()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                saveWithMediaStore(fileName, source)
            } else {
                val file = File(legacyExportFolder(), fileName)
                try {
                    source.copyTo(file, overwrite = true)
                } catch (e: IOException) {
                    file.delete()
                    throw e
                }
            }
        }
    }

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

    @Suppress("DEPRECATION")
    private fun legacyExportFolder(): File {
        val downloads =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val folder = File(downloads, EXPORT_SUB_FOLDER)
        if (!folder.isDirectory && !folder.mkdirs()) {
            throw IOException("Could not create $folder")
        }
        return folder
    }

    private fun ensureNoMediaFile() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            addNoMediaFile()
        } else {
            addLegacyNoMediaFile()
        }
    }

    private fun addLegacyNoMediaFile() {
        val noMedia = File(legacyExportFolder(), NO_MEDIA)
        if (!noMedia.exists() && !noMedia.createNewFile()) {
            throw IOException("Could not create $noMedia")
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun addNoMediaFile() {
        if (hasNoMediaFile()) return
        val uri = insertDownload(NO_MEDIA, "application/octet-stream", pending = false)
        val name = contentResolver
            .query(uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        if (name != NO_MEDIA) {
            contentResolver.delete(uri, null, null)
            return
        }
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
        val copy = File(cacheDir, "import.zip")
        val input = contentResolver.openInputStream(uri) ?: throw IOException("Cannot read $uri")
        input.use { source -> copy.outputStream().use { source.copyTo(it) } }
        return copy.path
    }

    private class PermissionDeniedException : Exception("Storage permission was refused")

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
        val LAUNCHER_ALIASES = mapOf(
            "peach" to "LauncherPeach",
            "sage" to "LauncherSage",
            "lavender" to "LauncherLavender",
            "ocean" to "LauncherOcean",
            "rose" to "LauncherRose",
        )
        const val NO_MEDIA = ".nomedia"
        const val ZIP_TYPE = "application/zip"
        const val EXPORT_SUB_FOLDER = "keep_links/exports"
        const val RELATIVE_PATH = "Download/$EXPORT_SUB_FOLDER/"
    }
}
