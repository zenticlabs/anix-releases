import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key, created once with tool/release/create_keystore.sh.
// key.properties and the keystore stay out of git: back both up, since
// installed apps can only be updated by APKs signed with the same key.
val keystoreProperties =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }
val hasReleaseKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "app.anix.anilist"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs java.time on older Android.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent once installed by others: never change it.
        applicationId = "app.anix.anilist"
        // Lets a local build live beside the store's app on the same phone.
        // Published builds never set it.
        (findProperty("anixIdSuffix") as String?)?.let { applicationIdSuffix = it }
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Plugins bring native libraries for every ABI. Keep only those of the
        // platforms being built: on the others the app would install, not open.
        val platforms = (findProperty("target-platform") as String?)?.split(",")
        if (platforms != null) {
            val otherAbis =
                mapOf(
                    "android-arm" to "armeabi-v7a",
                    "android-arm64" to "arm64-v8a",
                    "android-x64" to "x86_64",
                ).filterKeys { it !in platforms }.values
            ndk { abiFilters.removeAll(otherAbis) }
        }
    }

    // Where the build is published: "github" updates itself; "play" leaves
    // out what Google Play forbids (AppConfig.isPlayStore in Dart).
    flavorDimensions += "store"
    productFlavors {
        create("github") { dimension = "store" }
        create("play") { dimension = "store" }
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without key.properties (a fresh clone) release builds fall back to
            // the debug key so `flutter run --release` still works; such APKs
            // can't update installs signed with the release key.
            signingConfig =
                signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
        }
    }
}

// The icon package ships six fonts and the app draws with two (AppIcons): the
// others take 2 MB (0.8 of the download). `test/code_rules_test.dart` keeps it so.
tasks.withType<Copy>().configureEach {
    if (name.startsWith("copyFlutterAssets")) {
        exclude("**/SolarIconsOutline.ttf", "**/SolarIconsBroken.ttf", "**/SolarIcons*Duotone.ttf")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // FileProvider for in-app updates (MainActivity).
    implementation("androidx.core:core:1.13.1")
    // The store's own update screen (the play flavor's AppUpdater).
    "playImplementation"("com.google.android.play:app-update:2.1.0")
}
