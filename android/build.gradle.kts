// android/build.gradle.kts (project-level)
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // versi plugin google services bisa di-update sesuai rilis terbaru
        classpath("com.google.gms:google-services:4.4.1")
    }
}

plugins {
    // (opsional) plugin gradle versi Kotlin DSL untuk project-level jika dipakai
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Jika file Anda sudah punya layout buildDir custom, biarkan saja
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
