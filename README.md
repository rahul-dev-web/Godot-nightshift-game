# Night Shift Delivery — First Playable Prototype

Godot 4 mobile-first 3D prototype.

## Current milestone
- Compact night-time bedroom / delivery staging room.
- GTA-style third-person over-the-shoulder follow camera (not first person).
- Camera orbit: drag the right side of the screen on mobile; hold right mouse button and drag on desktop.
- Camera-relative movement; the camera boom raycasts against room geometry.
- On-screen mobile joystick and keyboard WASD / arrow controls.
- Live character-only mirror viewport on the left wall.
- Warm tungsten practical lighting, cool night fill and filmic tone mapping.

## High-quality boy character
Thrixel generated and rigged the delivery worker:
- Original generated mesh: 491,252 triangles / 163 mesh parts.
- Optimized mesh: 180,000 triangles / 146 mesh parts.
- Mixamo-compatible humanoid rig.
- Full-quality GLB with 2K textures: [Download boy_delivery_worker_rigged_2k.glb](https://api.thrixel.com/api/v1/7aa6f1e1-f021-4fd7-b773-a6b3ab0f7aee/download?format=glb&quality=full&texture_size=2048) (about 19 MB).

Place the downloaded file at `assets/boy_delivery_worker.glb`. The player script loads it automatically. Until the asset is copied into that path, the in-engine character blockout remains as fallback.

## Run
Open this folder in Godot 4 and run `scenes/main.tscn`.

## Controls
- WASD / Arrow keys: move
- Mobile joystick: move
- Drag right side of screen: orbit camera
- Desktop: hold right mouse button and drag to orbit camera
