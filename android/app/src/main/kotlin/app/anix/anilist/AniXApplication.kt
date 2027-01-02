package app.anix.anilist

import android.app.Application
import android.content.pm.ApplicationInfo
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterJNI

/**
 * Keeps Flutter from ever describing the screen for accessibility services.
 * Android turns that on for any of them, even a launcher's that only locks the
 * screen, and it costs every frame. So screen readers find nothing in AniX;
 * text size and reduced motion come another way and still work. Debug builds
 * keep it, for the tools that read the screen through it.
 */
class AniXApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        if (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0) return
        // Before the first engine, the one of background work included.
        FlutterInjector.setInstance(
            FlutterInjector.Builder().setFlutterJNIFactory(SilentJNIFactory()).build(),
        )
    }

    private class SilentJNIFactory : FlutterJNI.Factory() {
        override fun provideFlutterJNI(): FlutterJNI = SilentJNI()
    }

    private class SilentJNI : FlutterJNI() {
        override fun setSemanticsEnabled(enabled: Boolean) = Unit
    }
}
