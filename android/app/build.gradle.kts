import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties().apply {
    rootProject.file("local.properties").takeIf { it.exists() }?.inputStream()?.use { load(it) }
}

val mStoreFile = file("keystore.jks")
val mStorePassword: String? = localProperties.getProperty("storePassword")?.takeIf { it.isNotBlank() }
val mKeyAlias: String? = localProperties.getProperty("keyAlias")?.takeIf { it.isNotBlank() }
val mKeyPassword: String? = localProperties.getProperty("keyPassword")?.takeIf { it.isNotBlank() }

val isReleaseBuild = gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
if (isReleaseBuild && (!mStoreFile.exists() || mStoreFile.length() == 0L || mStorePassword == null || mKeyAlias == null || mKeyPassword == null)) {
    throw GradleException("Android Release Signing Error: KEYSTORE, KEY_ALIAS, STORE_PASSWORD, or KEY_PASSWORD configurations are missing. Fallback to debug signing is strictly prohibited.")
}

// Flutter plugins in this project still use the legacy AGP DSL.
@Suppress("DEPRECATION_ERROR")
android {
    namespace = "io.fluxora.app"
    compileSdk = 37
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.fluxora.app"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = mStoreFile
            storePassword = mStorePassword ?: ""
            keyAlias = mKeyAlias ?: ""
            keyPassword = mKeyPassword ?: ""
        }
    }

    buildTypes {
        debug {
            isMinifyEnabled = false
            applicationIdSuffix = ".debug"
        }
        release {
            isMinifyEnabled = true
            isDebuggable = false
            signingConfig = signingConfigs.getByName("release")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    androidResources {
        // Keep the Flutter debug kernel directly mappable by Android.
        noCompress.add("kernel_blob.bin")
    }

    testOptions.unitTests.isIncludeAndroidResources = true
    testOptions.unitTests.all {
        it.systemProperty("robolectric.dependency.repo.url", "https://repo.maven.apache.org/maven2")
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
            // Executable PIEs are verified byte-for-byte by Core before launch.
            keepDebugSymbols += setOf(
                "**/libaether.so", "**/liblyrebird.so", "**/libpsiphon-tunnel-core.so"
            )
        }
    }

    applicationVariants.all {
        outputs.all {
            (this as? com.android.build.gradle.internal.api.ApkVariantOutputImpl)?.versionCodeOverride = flutter.versionCode
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

// Robolectric packages Android resources; Flutter adds assets to that same input.
tasks.configureEach {
    if (name.startsWith("package") && name.endsWith("UnitTestForUnitTest")) {
        val variant = name.removePrefix("package").removeSuffix("UnitTestForUnitTest")
        dependsOn("copyFlutterAssets$variant")
    }
}

dependencies {
    implementation(project(":core"))
    implementation("com.google.code.gson:gson:2.10.1")
    implementation("com.android.tools.smali:smali-dexlib2:3.0.9") {
        exclude(group = "com.google.guava", module = "guava")
    }
    implementation("androidx.core:core-splashscreen:1.0.1")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.16.1")
}

configurations.all {
    resolutionStrategy {
        eachDependency {
            if (requested.group == "androidx.datastore") useVersion("1.1.2")
        }
    }
}
