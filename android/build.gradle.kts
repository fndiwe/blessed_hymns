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
    pluginManager.withPlugin("com.android.library") {
        extensions.findByName("android")?.let { android ->
            val namespaceProperty = android.javaClass.getMethod("getNamespace")
            val setNamespaceMethod = android.javaClass.getMethod("setNamespace", String::class.java)
            
            if (namespaceProperty.invoke(android) == null) {
                val fallbackNamespace = group.toString().ifBlank { "com.example.${name}" }
                setNamespaceMethod.invoke(android, fallbackNamespace)
            }
        }
    }
}




tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
