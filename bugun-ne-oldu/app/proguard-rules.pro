# kotlinx.serialization: yedek (dışa aktarma) modelleri
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt
-keepclassmembers @kotlinx.serialization.Serializable class com.magiclumos.bugunneoldu.** {
    *** Companion;
    *** INSTANCE;
    kotlinx.serialization.KSerializer serializer(...);
}
-keep,includedescriptorclasses class com.magiclumos.bugunneoldu.**$$serializer { *; }
