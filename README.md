# Night Shift Delivery — First Playable Prototype

Godot 4 mobile-first 3D prototype.

## Current milestone
- Compact night-time bedroom / delivery staging room.
- GTA-style third-person over-the-shoulder follow camera.
- Camera orbit: drag the right side of the screen on mobile; hold right mouse button and drag on desktop.
- Camera-relative movement and a collision-aware camera boom.
- On-screen mobile joystick and keyboard WASD / arrow controls.
- Live character-only mirror viewport on the left wall.
- Warm tungsten practical lighting, cool night fill and filmic tone mapping.

## Player character asset
The current player model is the Tripo-generated GLB supplied for this project.

- File: `assets/boy_delivery_worker.glb`
- Format: GLB
- Current GitHub file size: about 9.2 MB
- The player controller attempts to load this file automatically.
- If the file is missing or fails to load, the temporary blockout character is used instead.

The model's exact scale, forward axis, skeleton, and animation clips still need to be checked in the Godot import/runtime view. Do not assume that a walk animation is included.

## Run
Open this folder in Godot 4 and run `scenes/main.tscn`.

## Controls
- WASD / Arrow keys: move
- Mobile joystick: move
- Drag right side of screen: orbit camera
- Desktop: hold right mouse button and drag to orbit camera

## Recent controller / room pass
- Reduced movement speed and acceleration for a slower walking pace.
- Added a joystick deadzone and progressive analog response curve for finer control near the stick centre.
- The player controller now searches the imported GLB for an AnimationPlayer and clips named with walk / locomotion and idle / stand, then plays the matching clips while moving / stopped.
- Expanded the room with procedural floor boards, wall panelling, curtains, bed and desk accessories, wall art, and door / wardrobe details.
- The mirror viewport now includes room geometry as well as the character, while excluding the mirror surface, frame, and left-wall mesh to avoid recursion / wall occlusion.

## Next validation
1. Import the latest main ZIP in Godot and confirm there are no GDScript or GLB import errors.
2. Check whether the GLB actually contains a walk / locomotion clip with a usable rig. Automatic clip detection cannot create a walk animation if the GLB has no animation data or uses an unrecognised clip name.
3. Check character scale, facing direction, foot contact, and animation transitions in the running scene.
4. Check that the mirror shows the surrounding room and does not show a black / recursive image.
5. Check mobile frame rate and adjust mirror viewport resolution / detail density if required.
