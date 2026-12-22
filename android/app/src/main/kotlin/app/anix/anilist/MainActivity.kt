package app.anix.anilist

import android.Manifest
import android.annotation.SuppressLint
import android.app.LocaleManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.LocaleList
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "app.anix.anilist/app_locale")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> result.success(appLocale())
                    "set" -> result.success(setAppLocale(call.arguments as? String ?: ""))
                    else -> result.notImplemented()
                }
            }
        MethodChannel(messenger, "app.anix.anilist/battery")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isUnrestricted" -> result.success(isBatteryUnrestricted())
                    "request" -> result.success(requestBatteryUnrestricted())
                    else -> result.notImplemented()
                }
            }
        MethodChannel(messenger, "app.anix.anilist/app_update")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "installed" -> result.success(installedVersion())
                    else -> AppUpdater(this).handle(call, result)
                }
            }
    }

    // Android 13+ per-app language (Settings > Apps > AniX > Language).
    // "" = follow the system, a BCP-47 tag otherwise, null when the platform
    // has no per-app language.
    private fun appLocale(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return null
        val locales = getSystemService(LocaleManager::class.java).applicationLocales
        return if (locales.isEmpty) "" else locales[0].toLanguageTag()
    }

    private fun setAppLocale(tag: String): Boolean? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return null
        getSystemService(LocaleManager::class.java).applicationLocales =
            if (tag.isEmpty()) LocaleList.getEmptyLocaleList()
            else LocaleList.forLanguageTags(tag)
        return true
    }

    // Battery optimization can hold the background inbox check and, on some
    // phones, drop scheduled alerts; an exempt app gets them on time.
    private fun isBatteryUnrestricted(): Boolean =
        getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)

    private fun canAskDirectly(): Boolean =
        packageManager.getPackageInfo(packageName, PackageManager.GET_PERMISSIONS)
            .requestedPermissions
            ?.contains(Manifest.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS) == true

    @SuppressLint("BatteryLife")
    private fun requestBatteryUnrestricted(): Boolean {
        if (isBatteryUnrestricted()) return true
        val direct = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
            .setData(Uri.parse("package:$packageName"))
        val list = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        // The Play build doesn't hold the permission [direct] needs.
        for (intent in if (canAskDirectly()) listOf(direct, list) else listOf(list)) {
            try {
                startActivity(intent)
                return false
            } catch (_: Exception) {
            }
        }
        return false
    }

    private fun installedVersion(): Map<String, Any?> {
        val info = packageManager.getPackageInfo(packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }
        return mapOf("versionCode" to code, "versionName" to info.versionName)
    }
}
