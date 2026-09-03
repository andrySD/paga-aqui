allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
    // Flutter plugin still depends on z17's AAR; swap it for our fork that
    // verifies Apklis 2.0 signatures (Python json.dumps). See issue #119.
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "com.github.z17-cuba" &&
                requested.name == "ApklisLicenseValidator") {
                useTarget(
                    "com.github.andrySD:ApklisLicenseValidator:4ebbf3b310332dd8da8e5fa148d8a133f8aff5ba",
                )
                because("Issue #119: Apklis 2.0 signs Python json.dumps")
            }
        }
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
