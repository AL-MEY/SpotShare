plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.almey.spotshare"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.almey.spotshare"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // AGP 9 désactive resValue par défaut ; requis pour le nom affiché par flavor.
    buildFeatures {
        resValues = true
    }

    flavorDimensions += "default"

    // Un flavor par point d'entrée Dart (lib/main_<flavor>.dart).
    // `app_name` est une ressource string utilisée par le label du manifest.
    // `appLinkHost` est le domaine des liens https qui ouvrent l'app (docs/flavors.md).
    productFlavors {
        create("dev") {
            dimension = "default"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "SpotShare Dev")
            manifestPlaceholders["appLinkHost"] = "spotshare-dev-b6185.web.app"
        }
        create("prod") {
            dimension = "default"
            resValue("string", "app_name", "SpotShare")
            manifestPlaceholders["appLinkHost"] = "spotshare-b7f94.web.app"
        }
    }

    buildTypes {
        release {
            // Signée avec la clé de debug : suffisant hors Play Store.
            signingConfig = signingConfigs.getByName("debug")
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
