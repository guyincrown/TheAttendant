# THE ATTENDANT

An original offline, first-person psychological survival horror project built with Godot 4.

## Current build
This repository contains an early playable prototype:
- Procedurally assembled abandoned interior
- Original generated grunge texture maps
- First-person movement and mouse/touch look
- Basic mobile movement controls
- The Attendant prototype character
- Stalking, observing, searching and hunting AI states
- Offline runtime; no network calls or analytics

This is a prototype foundation, not the completed episodic game. The entity model is a blockout and will be replaced with a custom sculpt, rig, detailed materials and animation set.

## Open the project
1. Install Godot 4.3 or a compatible Godot 4.x release.
2. Open `project.godot` in Godot.
3. Press F6/F5 to run the project.

## Android export
1. Install Godot export templates matching your Godot editor version.
2. Install Android SDK and Java (JDK) as required by the Godot Android export documentation.
3. In Godot, configure the Android SDK paths under Editor Settings.
4. Add an Android export preset and set package name to `com.guyincrown.theattendant`.
5. Set the export filename to `TheAttendant.apk`.
6. For local testing, create a release/debug signing keystore and sign the APK. Keep private signing keys out of Git.

## Termux note
Termux can clone the repository and manage source files, but it does not replace the Godot editor, export templates, Android SDK or signing setup. The simplest reliable APK export path is Godot on a desktop computer. Android-based editor/export workflows depend on device support and are not guaranteed.

## Safety and installation
The project requests no internet permission and contains no ads, trackers, analytics or hidden payloads. A clean build reduces avoidable security concerns, but no developer can guarantee that Android Play Protect will never warn about a newly sideloaded APK. Use a consistent signing certificate for future builds.
