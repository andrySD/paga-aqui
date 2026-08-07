plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.asddev.paga_aqui"
    // flutter_secure_storage requires compileSdk 37+.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.asddev.paga_aqui"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Mapsforge MapFile needs random-access; keep .map uncompressed in the APK.
    androidResources {
        noCompress += "map"
    }
}

flutter {
    source = "../.."
}

dependencies {
    val mapsforgeVersion = "0.29.0"
    implementation("com.github.mapsforge.mapsforge:mapsforge-core:$mapsforgeVersion")
    implementation("com.github.mapsforge.mapsforge:mapsforge-map:$mapsforgeVersion")
    implementation("com.github.mapsforge.mapsforge:mapsforge-map-reader:$mapsforgeVersion")
    implementation("com.github.mapsforge.mapsforge:mapsforge-themes:$mapsforgeVersion")
    implementation("com.github.mapsforge.mapsforge:mapsforge-map-android:$mapsforgeVersion")
    implementation("com.caverock:androidsvg:1.4")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    testImplementation("junit:junit:4.13.2")
}
