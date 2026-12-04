# THE ATTENDANT — v0.4 Complete Foundation

An offline-first first-person horror project for Godot 4.3+. Android target: `com.guyincrown.theattendant`.

## Included in this build
- Boot flow with original title screen, Continue/New Game, Credits and animated loading progress.
- Pause overlay with resume, settings and return-to-menu.
- Persistent local settings (`user://the_attendant_settings.cfg`): look sensitivity, master volume, control size, control opacity, graphics preset selection and subtitles toggle.
- Touch control customization mode: enable it in Settings, then drag each on-screen control to reposition it. Positions are saved locally. Reset Control Layout clears saved positions.
- Existing first-person room, flashlight, interaction ray, brass key/exit objective, ambient loop and Attendant state-machine foundation retained.
- Settings and progress are local; no online service, telemetry, ads or internet permission is added.

## Controls
Desktop: WASD / arrows, mouse look, E interact, F flashlight, Esc pause.
Mobile: left movement pad, right-side drag to look, USE and LIGHT buttons. Enable control customization in Settings to drag buttons.

## Important development status
This is a substantially expanded development foundation, **not a finished commercial-quality Episode 1**. The current entity remains procedural blockout geometry and has no final rigged animation set. AI is still direct-movement/line-of-sight rather than full NavigationAgent3D pathfinding. The episode still has the key-and-exit objective rather than a complete multi-scene narrative with scripted finale. The settings graphics selector is saved as a preference but does not yet switch rendering pipelines. The Continue and New Game entries currently start the episode from its opening state; full checkpoint persistence is not implemented.

The project has not been executed in Godot in this environment because the Godot executable/export toolchain is unavailable here. Open with Godot 4.3+ and test before release. Do not advertise this ZIP as a tested APK.

## Android export
Install matching Godot export templates, Android SDK and JDK. Configure Android export in Godot, use package ID `com.guyincrown.theattendant`, and export as `TheAttendant.apk`. Keep signing keystore/password private and out of Git. Sideloaded builds may still trigger Play Protect warnings; this cannot be guaranteed away.
