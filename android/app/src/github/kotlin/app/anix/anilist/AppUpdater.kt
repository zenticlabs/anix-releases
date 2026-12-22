package app.anix.anilist

import android.app.Activity
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import kotlin.concurrent.thread

// In-app updates (the build shared on GitHub): Dart downloads the APK to
// [updateFile], this checks it and hands it to Android's installer, which
// only accepts it when it's signed with the installed app's key.
class AppUpdater(private val activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "downloadPath" -> result.success(updateFile().absolutePath)
            "install" -> install(call.argument<String>("sha256") ?: "", result)
            else -> result.notImplemented()
        }
    }

    private fun updateFile(): File = File(File(activity.cacheDir, "updates").apply { mkdirs() }, "anix-update.apk")

    // Hashing the whole APK takes long enough to freeze the screen.
    private fun install(sha256: String, result: MethodChannel.Result) {
        thread {
            val file = updateFile()
            val actual = runCatching { sha256Of(file) }.getOrNull()
            activity.runOnUiThread {
                try {
                    val matches = sha256.equals(actual, ignoreCase = true)
                    if (matches) openInstaller(file)
                    result.success(matches)
                } catch (e: Exception) {
                    result.error("install", e.message, null)
                }
            }
        }
    }

    private fun openInstaller(file: File) {
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.updates", file)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        activity.startActivity(intent)
    }

    private fun sha256Of(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val read = input.read(buffer)
                if (read < 0) break
                digest.update(buffer, 0, read)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
