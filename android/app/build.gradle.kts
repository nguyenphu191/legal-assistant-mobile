import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// đọc file local.properties
val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) {
        file.inputStream().use { load(it) }
    }
}

fun getLocalProperty(key: String, defaultValue: String = ""): String {
    return localProperties.getProperty(key, defaultValue)
}

android {
    namespace = "com.example.legal_assistant_mobile"
    compileSdk = getLocalProperty("flutter.compileSdkVersion", "34").toInt()
    ndkVersion = getLocalProperty("flutter.ndkVersion", "25.1.8937393")

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.legal_assistant_mobile"

        minSdk = flutter.minSdkVersion
        targetSdk = getLocalProperty("flutter.targetSdkVersion", "34").toInt()
        versionCode = getLocalProperty("flutter.versionCode", "1").toInt()
        versionName = getLocalProperty("flutter.versionName", "1.0")

        multiDexEnabled = true
    }

    buildTypes {
        release {
            // TODO: Add your own release signing config
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
