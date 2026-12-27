import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    // Plugin Flutter harus dipasang setelah plugin Android dan Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "id.gugah"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "id.gugah"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        // Pustaka native dikompresi supaya APK tetap di bawah batas 15 MB.
        jniLibs.useLegacyPackaging = true
        // Hanya dibaca kotlin-reflect dan debugger coroutines, yang tidak dipakai di sini.
        resources.excludes += setOf("kotlin/**", "DebugProbesKt.bin", "META-INF/*.version")
    }

    lint {
        // Pelanggarnya hanya local.properties, yang selalu ditulis ulang oleh Flutter.
        disable += "PropertyEscape"
    }

    buildTypes {
        release {
            // Kunci debug cukup karena aplikasi dipasang langsung, tidak lewat Play Store.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Versi yang sudah dibawa Flutter, sehingga bobot aplikasi tidak bertambah.
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.1")
    testImplementation("junit:junit:4.13.2")
}
