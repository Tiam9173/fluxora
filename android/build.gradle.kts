
// Aliyun's Maven mirror makes local builds in mainland China bearable, but it is
// a third-party hop we do not control. On 2026-11-05 it answered HTTP 502 for
// `org/apache/commons/commons-parent/35/...pom`; Gradle does not fall through to
// the next repository on a 5xx — it disables the repository ("disabled due to
// earlier error") and the whole dependency graph fails to resolve, which took
// down the Android amd64 release build while every other platform passed.
// GitHub runners reach Google/Maven Central directly, so CI skips the mirror.
val useAliyunMirror = System.getenv("CI") != "true"

allprojects {
    repositories {
        // Flutter engine artifacts live here; probing Maven Central first can
        // abort resolution on HTTP 429 before Gradle reaches Flutter's repo.
        exclusiveContent {
            forRepository {
                maven("${System.getenv("FLUTTER_STORAGE_BASE_URL") ?: "https://storage.googleapis.com"}/download.flutter.io")
            }
            filter { includeGroup("io.flutter") }
        }
        if (useAliyunMirror) {
            maven("https://maven.aliyun.com/repository/google")
            maven("https://maven.aliyun.com/repository/public")
            maven("https://maven.aliyun.com/repository/gradle-plugin")
        }
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    if (project.projectDir.toPath().root == rootProject.projectDir.toPath().root) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    if (name == "file_picker") {
        pluginManager.withPlugin("com.android.library") {
            // file_picker 8.3.7 pins API 34, while its lifecycle plugin requires API 36.
            extensions.getByType<com.android.build.api.variant.LibraryAndroidComponentsExtension>().finalizeDsl {
                it.compileSdk = 36
            }
        }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
