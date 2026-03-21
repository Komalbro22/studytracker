# Keep Google AutoValue for OpenTelemetry/Supabase related libraries
-dontwarn com.google.auto.value.**
-keep class com.google.auto.value.** { *; }

# Keep OpenTelemetry classes if they are being tree-shaken but required
-dontwarn io.opentelemetry.**
-keep class io.opentelemetry.** { *; }
