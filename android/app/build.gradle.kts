plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val firebaseConfigured = file("google-services.json").isFile
if (firebaseConfigured) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
    apply(plugin = "com.google.firebase.firebase-perf")
}

val configuredApplicationId =
    providers
        .gradleProperty("LOOKTA_APPLICATION_ID")
        .orElse(providers.environmentVariable("LOOKTA_APPLICATION_ID"))
        .getOrElse("dev.lookta.lookta")
val configuredAppHost =
    providers
        .gradleProperty("LOOKTA_APP_HOST")
        .orElse(providers.environmentVariable("LOOKTA_APP_HOST"))
        // The public origin this deployment actually serves, and the one
        // `config/app_config.json` names as `LOOKTA_SITE_URL`. The two have to
        // agree: Android verifies App Links against this host, and the app
        // only unwraps an inbound `https://` URI whose host matches the site.
        .getOrElse("lookta.almou.sa")

android {
    namespace = "dev.lookta.lookta"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = configuredApplicationId
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appHost"] = configuredAppHost
        manifestPlaceholders["appLinksAutoVerify"] = "true"
    }

    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Lookta Dev")
            manifestPlaceholders["appHost"] = "dev.$configuredAppHost"
            manifestPlaceholders["appLinksAutoVerify"] = "false"
        }
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            resValue("string", "app_name", "Lookta Staging")
            manifestPlaceholders["appHost"] = "staging.$configuredAppHost"
            manifestPlaceholders["appLinksAutoVerify"] = "false"
        }
        create("production") {
            dimension = "environment"
            resValue("string", "app_name", "Lookta")
        }
    }

    buildTypes {
        release {
            // CI supplies the production signing configuration before release.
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

if (!firebaseConfigured) {
    logger.lifecycle(
        "Firebase Android configuration is absent; telemetry remains disabled.",
    )
}
