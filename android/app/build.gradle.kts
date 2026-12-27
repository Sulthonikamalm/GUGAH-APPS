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

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "id.gugah"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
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

flutter {
    source = "../.."
}
