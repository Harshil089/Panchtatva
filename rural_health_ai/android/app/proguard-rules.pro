-keep class net.sqlcipher.** { *; }
-dontwarn net.sqlcipher.**
-keep class org.sqlite.database.** { *; }
-dontwarn org.sqlite.database.**

-keep class ai.onnxruntime.** { *; }
-dontwarn ai.onnxruntime.**

-keep class com.ruralhealth.ai.LlmEngine { *; }
-keep class com.ruralhealth.ai.MainActivity { *; }
-keep class com.ruralhealth.ai.** { *; }
-keepclasseswithmembernames class * {
    native <methods>;
}

-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.engine.plugins.** { *; }
-keep class riverpod.** { *; }
-keep class androidx.lifecycle.** { *; }

-keep class com.tundralabs.fluttertts.** { *; }
-dontwarn com.tundralabs.fluttertts.**

-keep class com.csdcorp.speech_to_text.** { *; }
-dontwarn com.csdcorp.speech_to_text.**

-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.internal.mlkit_vision_text_common.**

-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugin.common.** { *; }

-keepattributes Signature
-keepattributes *Annotation*
