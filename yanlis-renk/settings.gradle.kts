pluginManagement {
    repositories {
        google()
        // Maven Central'ın Google Cloud aynası (Central istek sınırına takıldığında)
        maven("https://maven-central.storage-download.googleapis.com/maven2/")
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositories {
        google()
        // Maven Central'ın Google Cloud aynası (Central istek sınırına takıldığında)
        maven("https://maven-central.storage-download.googleapis.com/maven2/")
        mavenCentral()
    }
}
rootProject.name = "YanlisRenk"
include(":logic", ":core", ":android", ":desktop", ":server")
