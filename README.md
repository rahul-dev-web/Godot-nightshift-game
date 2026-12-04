# Night Shift Delivery — Godot 3D

A native Godot rebuild of the original Unity *Night Shift Delivery* game.

## Source of truth

- **Godot destination:** `rahul-dev-web/Godot-nightshift-game` (this repository)
- **Unity reference:** `rahul-dev-web/night-shift-delivery` (preserved; do not modify during the port)
- **Engine target:** Godot 4.7.2 stable
- **Target:** Android landscape first, desktop keyboard for development
- **Renderer:** Compatibility / OpenGL 3.3 for the existing low-end Intel graphics target

## Game identity

A late-night courier rides through a compact Indian neighborhood from 10 PM to 4 AM. The game combines short delivery runs, safe-vs-risky route choices, cash/garage upgrades and a slow-burn neighborhood mystery.

Visual direction: wet asphalt, deep midnight blue, warm sodium-amber lamps, restrained teal shop lighting, compact Indian storefronts, apartment facades and a suspicious old lane. This is a 3D rebuild, not a stretched 2D background.

## Ported systems (target)

- Main menu, shift flow, garage, settings and result screens
- Scooter/courier movement, camera follow and mobile touch controls
- Pickup/drop-off interaction and route selection
- Five-delivery shift, delivery timers, time bonus and rewards
- Persistent cash, upgrades and day progression
- 10 PM–4 AM clock and night atmosphere
- Rain, pedestrians, traffic and street lighting
- Transit mystery encounters, clues and Old Lane unlock

**Source discrepancy to verify:** the Unity README's older Milestone F text says three deliveries, while the current Unity `DeliveryManager.cs` sets the active vertical-slice target to five. The Godot port follows the current runtime constant (five) until parity QA resolves this formally.

## Project structure

```
project.godot
scenes/
  main.tscn
scripts/
  main.gd
  game_state.gd
  player_controller.gd
  world_builder.gd
  game_ui.gd
  virtual_joystick.gd
  save_manager.gd
docs/
  PORTING_PLAN.md
```

The first 3D neighborhood and gameplay props are generated from reusable Godot meshes/materials, so the project has no asset-pack or plugin dependency at startup. External GLB assets can replace these modular pieces later without rewriting gameplay systems.

## Open and run

1. Install **Godot 4.7.2 stable** (standard build; no .NET version required).
2. Import this repository's `project.godot`.
3. Press **F6/F5** or select `scenes/main.tscn`.
4. Desktop: WASD / arrow keys to ride, E to interact, Esc to open Garage/Menu.
5. Android: use the on-screen left joystick and right action button.

## Validation status

This repository was empty at kickoff. The first implementation batch bootstraps a project and a playable graybox-to-stylized 3D vertical slice. Godot Editor/Android runtime validation must be recorded separately; a successful GitHub write is not proof of a successful game build.

See [docs/PORTING_PLAN.md](docs/PORTING_PLAN.md) for architecture, Unity source mapping, test gates and batch history.
