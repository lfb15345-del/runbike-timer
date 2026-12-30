import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// リリース署名用の鍵情報を key.properties から読み込む（鍵ファイル自体はgit管理外）
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.runbike.runbike_app"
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
        applicationId = "com.runbike.runbike_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // key.properties があれば正式なリリース鍵で署名、なければデバッグ鍵にフォールバック
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    // 中国直接配布の軽い版（今どきのスマホ＝arm64 だけ）を作るときは、ほかのCPU用の部品を入れない。
    // Flutter は --target-platform android-arm64 を付けても、プラグインの小さな部品を全CPU分入れてしまう。
    // そのままだと古い32ビットのスマホにも「入って」しまい、起動した瞬間に落ちるため。
    // 使い方: flutter build apk --target-platform android-arm64 -P rb-only-arm64=true
    // （ふつうのビルド・Google Play 用・華為用はこの指定をしないので、何も変わらない）
    if (project.findProperty("rb-only-arm64")?.toString() == "true") {
        packaging {
            jniLibs {
                excludes += setOf("**/armeabi-v7a/**", "**/x86_64/**", "**/x86/**")
            }
        }
    }

    // 直接配布のAPK（中国向け）だけ、新しい版が出たかを確かめるためにネットを使う許可を足す
    // （src/direct/AndroidManifest.xml を重ねる）。
    // 使い方: flutter build apk -P rb-direct-apk=true （tool/build_china_direct.ps1 が付ける）
    // ふつうのビルド・Google Play 用・華為用はこの指定をしないので、今までどおりネットを使わない。
    if (project.findProperty("rb-direct-apk")?.toString() == "true") {
        sourceSets.getByName("release").manifest.srcFile("src/direct/AndroidManifest.xml")
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Google Play の紹介リンク（?referrer=utm_source=bigshifu 等）を自動で受け取る公式部品
    implementation("com.android.installreferrer:installreferrer:2.2")
}
