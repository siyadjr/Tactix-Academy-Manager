# Flutter Embedding & Plugin Rules
-dontwarn io.flutter.plugin.**
-dontwarn android.**
-if class * implements io.flutter.embedding.engine.plugins.FlutterPlugin
-keep,allowshrinking,allowobfuscation class <1>
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Local Notifications (Gson model serialization)
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }

# General Serialization & Reflection Attributes (Gson / R8 full mode)
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
