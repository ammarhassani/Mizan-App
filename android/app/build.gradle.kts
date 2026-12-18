import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.mizanapp.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.mizanapp.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // android/key.properties is the owner's, git-ignored; see key.properties.example.
        val keyProps = rootProject.file("key.properties")
        if (keyProps.exists()) {
            create("release") {
                val p = Properties().apply { keyProps.inputStream().use { load(it) } }
                val keys = listOf("storePassword", "keyPassword", "keyAlias", "storeFile")
                val missing = keys.filter { p.getProperty(it).isNullOrBlank() }
                if (missing.isNotEmpty()) error("android/key.properties is missing ${missing.joinToString(", ")}")
                storeFile = file(p.getProperty("storeFile"))
                storePassword = p.getProperty("storePassword")
                keyAlias = p.getProperty("keyAlias")
                keyPassword = p.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            val releaseKey = signingConfigs.findByName("release")
            if (releaseKey != null) {
                signingConfig = releaseKey
            } else {
                signingConfig = signingConfigs.getByName("debug")
                gradle.taskGraph.whenReady {
                    if (hasTask(":app:bundleRelease") || hasTask(":app:assembleRelease")) {
                        logger.warn("WARNING: android/key.properties not found; signing the release build with the DEBUG key. Not for the store.")
                    }
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // The widgets' snapshot parser runs on the JVM: android.jar's org.json is a stub there.
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20250517")
}

flutter {
    source = "../.."
}
