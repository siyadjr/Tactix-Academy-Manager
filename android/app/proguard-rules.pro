# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }
-keep class io.flutter.package__** { *; }

# Generated Plugin Registrant
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Google Sign In & Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Local Notifications & WorkManager
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Sqflite
-keep class com.tekartik.sqflite.** { *; }

# General Serialization & Reflection
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
