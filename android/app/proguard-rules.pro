# Keep classes used by Flutter
-keep class io.flutter.** { *; }

# Keep classes used by the Android framework
-keep class androidx.** { *; }

# Keep classes for Flutter plugins
-keep class io.flutter.plugins.** { *; }

# Add any additional rules for your app here
# Keep Play Core classes
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**
