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

## Next validation
1. Confirm the GLB imports without errors in Godot.
2. Check character height, ground contact, facing direction and material appearance.
3. Check the mirror view and camera framing.
4. Inspect whether the GLB contains a usable skeleton and animation clips before wiring character animation.
