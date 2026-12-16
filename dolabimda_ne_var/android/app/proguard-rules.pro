# ML Kit (cihaz içi görüntü analizi) ve flutter_local_notifications için koruma kuralları.
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature
# Flutter Play Store split (kullanılmıyor)
-dontwarn com.google.android.play.core.**
