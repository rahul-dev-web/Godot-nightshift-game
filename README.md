# Night Shift Delivery — Godot 3D

A native Godot rebuild of the original Unity *Night Shift Delivery* game.

## Source of truth

- **Godot destination:** `rahul-dev-web/Godot-nightshift-game` (this repository)
- **Unity reference:** `rahul-dev-web/night-shift-delivery` (preserved; do not modify during the port)
- **Engine target:** Godot 4.7.2 stable
- **Target:** Android landscape first, desktop keyboard for development
- **Renderer:** Compatibility / OpenGL 3.3

## Game identity

A late-night courier rides through a compact Indian neighborhood from 10 PM to 4 AM. The game combines short delivery runs, safe-vs-risky route choices, cash/garage upgrades and a slow-burn neighborhood mystery.

Visual direction: wet asphalt, deep midnight blue, warm sodium-amber lamps, restrained teal shop lighting, compact Indian storefronts, apartment facades and a suspicious old lane. This is a 3D rebuild, not a stretched 2D background.

## Current vertical slice

- Procedural 3D street cross, side lanes, storefronts, apartments, collidable streetlight poles, chai cart, parked vehicles, pedestrian placeholders and rain particles
- First-person CharacterBody3D view with a simple scooter handlebar/dashboard cockpit
- Main menu, in-shift HUD, route-choice, mystery event, garage and results UI
- Desktop WASD/arrow movement, E interaction and G/Esc garage controls
- Mobile virtual joystick and action button
- Five-delivery shift, timed pickups/drop-offs, safe vs shortcut decision and reward calculation
- Local JSON save, wallet, three upgrade branches, day and clue counters
- Three-clue Old Lane gate unlock

**Important limitations:** the current 3D geometry and courier are procedural blockout assets, not final production-grade models. Settings, dynamic traffic/NPC movement, audio, full source-story parity and Android export are not complete. The first pass needs Godot Editor validation.

**Source discrepancy:** the Unity README's older Milestone F text says three deliveries, while the current Unity `DeliveryManager.cs` uses a target of five. This slice follows the current runtime constant pending parity QA.

## Project structure

```
project.godot
scenes/main.tscn
scripts/
  main.gd
  game_state.gd
  player_controller.gd
  world_builder.gd
  game_ui.gd
  virtual_joystick.gd
  save_manager.gd
docs/PORTING_PLAN.md
```

No addons or paid asset packs are required to open the first slice. External GLB assets can replace procedural meshes without rewriting gameplay systems.

## Open and run

1. Install Godot 4.7.2 stable (standard build).
2. Import this repository's `project.godot`.
3. Press F5 to run the project.
4. Desktop: WASD / arrow keys to ride, E to interact, G or Esc to open Garage.
5. Android: use the left joystick to move, drag the right side of the screen to look around, and tap INTERACT near a pickup/drop-off.

## Validation

GitHub repository writes and static source checks do not prove that the project parses or runs. Godot Editor import, gameplay, Android export and device performance remain open test gates.

See [docs/PORTING_PLAN.md](docs/PORTING_PLAN.md) for architecture, test gates and batch history.
