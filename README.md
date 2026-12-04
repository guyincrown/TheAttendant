# THE ATTENDANT — Episode 01 Foundation (v0.2)

An original, offline-first, first-person psychological horror game for Android, built with Godot 4.

## What is in this build

### Playable systems
- First-person CharacterBody3D controller with gravity and collision.
- Mouse look on desktop and right-side touch look on mobile.
- On-screen mobile movement controls plus interaction and flashlight buttons.
- Functional flashlight toggle.
- Camera ray interaction system with an on-screen interaction prompt.
- Brass key pickup and locked exit door.
- Episode objective progression and completion state.
- Procedurally assembled interior with collision-enabled walls and furniture.
- Ambient room-tone audio loop generated specifically for this project.
- The Attendant with dormant, stalking, observing, hunting and searching states.
- Basic line-of-sight awareness and last-known-player-position search behaviour.

### Environment and art
- Original generated plaster and concrete texture maps retained from the first prototype.
- Dim institutional lighting, fog, reception desk, filing cabinets, waiting seats, notice board, door frame and architectural partitions.
- Character remains a procedural blockout. It is not yet a sculpted, rigged, animated production character.

### Current limitations — clearly stated
- This is a playable systems foundation, not a finished commercial-quality episode.
- The Attendant currently uses procedural box geometry and does not yet have a rig, skeletal animations, facial animation or final 3D sculpt.
- AI uses direct movement and line-of-sight; full navigation/pathfinding, sound investigation and robust obstacle avoidance are future work.
- The episode currently has one key-and-exit objective. Additional puzzles, story scenes, scripted encounters and a full ending sequence are not yet implemented.
- The generated room tone is an original ambience layer; dedicated footsteps, creature sounds, music and voice acting are not included yet.
- This project has not been run through the Godot editor or exported to an Android APK in this environment. Test it in Godot 4.3+ and report any editor errors before treating it as verified.

## Open and run
1. Install Godot 4.3 or a compatible Godot 4.x release.
2. Extract the project folder.
3. Open `project.godot` in Godot.
4. Run the main scene (F6) or project (F5).

Desktop controls:
- WASD / arrow keys: move
- Mouse: look
- E: interact
- F: toggle flashlight
- Escape: release mouse

Mobile controls:
- Left-side directional buttons: move
- Drag on the right side: look
- USE: interact
- LIGHT: toggle flashlight

## Android export
1. Install export templates matching the Godot editor version.
2. Configure Android SDK and JDK paths in Godot Editor Settings.
3. Create an Android export preset.
4. Package identifier: `com.guyincrown.theattendant`.
5. Output filename: `TheAttendant.apk`.
6. Sign builds with a consistent key. Never commit keystores or passwords.

Termux can manage source files and Git, but does not replace Godot's editor, export templates, Android SDK or signing configuration. APK export is most reliable from a supported desktop Godot setup.

## Offline and security
- The game has no network calls, analytics, ads or third-party tracking.
- No internet permission is configured by this project.
- Keep signing keys private.
- Play Protect warnings cannot be guaranteed away for sideloaded apps.

## v0.3 mobile-control patch

- Adds visible, custom-drawn touch controls for movement, interaction and flashlight.
- Separates the right-side look gesture from the lower-right action buttons so pressing USE/LIGHT does not also rotate the camera.
- Keeps keyboard/mouse controls available for desktop testing.

This is still an in-development Episode 01 foundation, not a finished release APK. The project has not been run through the Godot editor/export pipeline in this environment; open it in Godot 4.3+ and test the controls on-device before treating the build as verified.
