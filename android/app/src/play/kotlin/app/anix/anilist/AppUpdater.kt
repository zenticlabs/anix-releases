package app.anix.anilist

import android.app.Activity
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// The Play Store build is updated by the store only: this asks it whether
// there is a newer version and opens its own update screen over the app. A
// copy the store didn't install gets an error, which Dart takes as "none".
class AppUpdater(private val activity: Activity) {
    private val manager by lazy { AppUpdateManagerFactory.create(activity) }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "storeVersion" -> withInfo(result) { info ->
                result.success(if (info.canUpdate()) info.availableVersionCode() else null)
            }
            "openStoreUpdate" -> withInfo(result) { info -> open(info, result) }
            else -> result.notImplemented()
        }
    }

    private fun withInfo(result: MethodChannel.Result, use: (AppUpdateInfo) -> Unit) {
        manager.appUpdateInfo
            .addOnSuccessListener { use(it) }
            .addOnFailureListener { result.error("store", it.message, null) }
    }

    // One already begun and left halfway counts too.
    private fun AppUpdateInfo.canUpdate(): Boolean =
        when (updateAvailability()) {
            UpdateAvailability.UPDATE_AVAILABLE -> isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)
            UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS -> true
            else -> false
        }

    // True once accepted (the store then restarts the app), false when refused.
    private fun open(info: AppUpdateInfo, result: MethodChannel.Result) {
        if (!info.canUpdate()) {
            result.error("store", "No update to open", null)
            return
        }
        val options = AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE).build()
        manager.startUpdateFlow(info, activity, options)
            .addOnSuccessListener { result.success(it == Activity.RESULT_OK) }
            .addOnFailureListener { result.error("store", it.message, null) }
    }
}
