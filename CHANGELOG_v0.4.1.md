# The Attendant v0.4.1 — Android build fixes

- Replaced the unsupported AudioServer linear-volume call with Godot 4.3's decibel API and mute handling.
- Defined a local handle material in the exit builder instead of referencing a variable scoped to the furniture builder.
- Added an Android ARM64 debug export preset.
- Updated GitHub Actions to copy the Godot CI image's preinstalled Android export templates and editor settings into the Actions user's home directory before exporting.

This is a CI/debug build configuration. The APK must still pass the GitHub Actions build and be installed/tested on a device before it can be called verified.
