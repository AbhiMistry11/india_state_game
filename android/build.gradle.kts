// File: android/build.gradle.kts

// Top-level build file where you can add configuration options common to all sub-projects/modules.

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Google Services plugin for Firebase
        classpath("com.google.gms:google-services:4.4.2")
        // Add other classpaths if needed (for example, Hilt or Crashlytics)
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 👇 Custom build directory configuration (you provided this)
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// 👇 Make sure app module is evaluated before subprojects
subprojects {
    project.evaluationDependsOn(":app")
}

// 👇 Clean task to delete build directory
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
