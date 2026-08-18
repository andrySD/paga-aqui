import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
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
        // apklis_license_validator declares minSdk 26.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
        }
        create("prod") {
            dimension = "environment"
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            proguardFiles("proguard-rules.pro")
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
