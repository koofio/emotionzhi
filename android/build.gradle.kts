allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    afterEvaluate {
        if (project.plugins.hasPlugin("com.android.library")) {
            project.extensions.findByType<com.android.build.gradle.LibraryExtension>()?.let { android ->
                if (android.namespace == null) {
                    println("Setting namespace for ${project.name}")
                    android.namespace = "com.example.${project.name.replace("-", "_")}"
                }
                // 统一 compileSdkVersion
                if (project.name == "flutter_pcm_player") {
                    android.compileSdk = 34 // 使用更通用的 SDK 版本
                }
            }
        }
    }
}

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
