plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}
android {
    namespace = "id.sehatkita.app"
    compileSdk = 35
    ndkVersion = flutter.ndkVersion
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }
    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }
    defaultConfig { applicationId = "id.sehatkita.app"; minSdk = 23; targetSdk = 35; versionCode = 1; versionName = "1.0.0" }

    buildTypes {
        getByName("release") {
            // Signing debug hanya untuk APK sideload lokal; gunakan kunci rilis terpisah untuk publikasi.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
flutter { source = "../.." }
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
