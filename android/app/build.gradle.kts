plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.hassan.forkcast"
    compileSdk = 37 // Health Connect needs it
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true // scheduled reminders
    }

    defaultConfig {
        applicationId = "com.hassan.forkcast"
        minSdk = 26 // Health Connect's client
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // One set of sounds for both phones.
    sourceSets.getByName("main").assets.srcDir("../../ios/Runner/Sounds")

    buildTypes {
        release {
            // TODO: a release key before the Play Store. The debug key lets `flutter run --release` work.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // The bundled model: works offline, and without Google Play services.
    implementation("com.google.mlkit:text-recognition:16.0.1")
}

flutter {
    source = "../.."
}
