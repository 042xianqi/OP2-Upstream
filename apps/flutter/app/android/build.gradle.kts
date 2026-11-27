// See settings.gradle.kts: Aliyun mirrors are opt-in because a 502 disables the
// repository and Gradle does not retry the canonical ones behind it.
val useAliyunMaven = providers.gradleProperty("operitUseAliyunMaven").orNull == "true"

allprojects {
    buildscript {
        repositories {
            if (useAliyunMaven) {
                maven { url = uri("https://maven.aliyun.com/repository/google") }
                maven { url = uri("https://maven.aliyun.com/repository/gradle-plugin") }
                maven { url = uri("https://maven.aliyun.com/repository/public") }
            }
            google()
            mavenCentral()
        }
    }
    repositories {
        if (useAliyunMaven) {
            maven { url = uri("https://maven.aliyun.com/repository/google") }
            maven { url = uri("https://maven.aliyun.com/repository/public") }
        }
        maven { url = uri("https://jitpack.io") }
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
