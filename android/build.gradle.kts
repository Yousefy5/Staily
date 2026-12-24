allprojects {
    repositories {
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

// flutter_litert's own android/build.gradle hardcodes Java 11 for its
// compileDebugJavaWithJavac task but leaves its Kotlin target unset, so
// Kotlin silently mirrors whatever JDK runs Gradle (this machine's JDK 25),
// producing "Inconsistent JVM Target Compatibility Between Java and Kotlin
// Tasks". Scoped to only ":flutter_litert" - same pattern as the earlier
// tflite_flutter fix, retargeted to this plugin's own Java version (11).
project(":flutter_litert") {
    plugins.withId("org.jetbrains.kotlin.android") {
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
