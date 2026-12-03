pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        // Aliyun mirrors return 502/404 under load. Gradle disables a repository
        // after such a failure and does not fall through to the next one, so
        // listing them first broke CI even though google()/mavenCentral() were
        // present. Keep them opt-in for restricted networks via
        // -PoperitUseAliyunMaven=true, and default to the canonical repositories.
        if (providers.gradleProperty("operitUseAliyunMaven").orNull == "true") {
            maven { url = uri("https://maven.aliyun.com/repository/google") }
            maven { url = uri("https://maven.aliyun.com/repository/gradle-plugin") }
            maven { url = uri("https://maven.aliyun.com/repository/public") }
        }
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("com.android.library") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    id("dev.rikka.tools.refine") version "4.4.0" apply false
    id("dev.rikka.tools.materialthemebuilder") version "1.5.1" apply false
}

include(":app")
include(":accessibilityCompanion")
project(":accessibilityCompanion").projectDir = file("../../../../tools/android-accessibility")
include(":windowServer")
project(":windowServer").projectDir = file("../../../../tools/android-ui-server")
include(":embeddedShizuku")
project(":embeddedShizuku").projectDir = file("../../../../tools/android-shizuku")
