import org.jetbrains.kotlin.gradle.tasks.KotlinJvmCompile
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.gradle.api.tasks.compile.JavaCompile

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

subprojects {
    val project = this
    if (project.state.executed) {
        fixProject(project)
    } else {
        project.afterEvaluate {
            fixProject(project)
        }
    }
}

fun fixProject(project: Project) {
    if (project.hasProperty("android")) {
        val android = project.extensions.getByName("android")
        if (android is com.android.build.gradle.BaseExtension) {
            // Fix namespace error for AGP 8+
            if (android.namespace == null) {
                try {
                    android.namespace = project.group.toString().ifEmpty { "com.wadanegassa.softplayer" }
                } catch (e: Exception) {}
            }
            
            // Fix JVM target inconsistency (Java side)
            try {
                android.compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            } catch (e: Exception) {}
        }
    }
    
    // Fix JVM target for all Java compilation tasks (more robust)
    project.tasks.withType(JavaCompile::class.java).configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }
    
    // Fix JVM target inconsistency (Kotlin side) - handle all Kotlin compilation tasks
    project.tasks.withType(KotlinJvmCompile::class.java).configureEach {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
