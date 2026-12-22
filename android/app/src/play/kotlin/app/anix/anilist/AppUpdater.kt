package app.anix.anilist

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// The Play Store build is updated by the store only.
@Suppress("UNUSED_PARAMETER")
class AppUpdater(activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) = result.notImplemented()
}
