# ML Kit creates these by name. Its own rule keeps the classes but not their
# constructors, and the release app then crashes when it reads a label.
-keep class * implements com.google.firebase.components.ComponentRegistrar { <init>(); }
