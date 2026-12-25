plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.chuvash.chelkhe"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.chuvash.chelkhe"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val localUpdate = System.getenv("CHELKHE_DEVICE_UPDATE") == "1"
    val releaseStore = System.getenv("CHELKHE_RELEASE_STORE")
    val releasePassword = System.getenv("CHELKHE_RELEASE_PASSWORD")
    signingConfigs {
        if (!localUpdate && releaseStore != null && releasePassword != null) {
            create("distribution") {
                storeFile = file(releaseStore)
                storePassword = releasePassword
                keyAlias = "chelkhe"
                keyPassword = releasePassword
                storeType = "pkcs12"
            }
        }
    }
    buildTypes {
        release {
            // Keep Room's reflective WorkDatabase implementation and LiteRT JNI
            // entry points intact. Flutter still compiles Dart in AOT release mode.
            isMinifyEnabled = false
            isShrinkResources = false
            // Opt-in only for in-place updates of older local installations.
            signingConfig = if (localUpdate) signingConfigs.getByName("debug")
                else signingConfigs.findByName("distribution")
        }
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
    implementation("com.google.ai.edge.litertlm:litertlm-android:0.20.1")
}
