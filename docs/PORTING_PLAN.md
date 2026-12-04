# Night Shift Delivery — Godot 3D Porting Plan

## Scope and source mapping

The Unity repository `rahul-dev-web/night-shift-delivery` is the source-of-truth for mechanics and story continuity. This repository is the native Godot implementation. Unity C# scripts are references only; they are not copied as runnable Godot code.

| Unity source | Godot implementation |
|---|---|
| `PlayerController.cs` | `scripts/player_controller.gd` — CharacterBody3D movement relative to facing direction, first-person look and upgrade scaling |
| `DeliveryManager.cs` | `scripts/game_state.gd` — pickups, destinations, timers, routing, rewards |
| `GameFlowController.cs` | `scripts/main.gd` + `scripts/game_state.gd` — mode transitions |
| `EconomyManager.cs` | `scripts/save_manager.gd` — cash and upgrade purchases |
| `SaveManager.cs` / `SaveData.cs` | `scripts/save_manager.gd` — JSON profile in user:// |
| `NightCycleController.cs` | `scripts/game_state.gd` — compressed 10 PM–4 AM shift clock |
| `EventManager.cs` / `MysteryManager.cs` | `scripts/game_state.gd` — in-transit encounters, clue counter, Old Lane gate |
| `NightShiftArtFactory.cs` / `GameBootstrap.cs` | `scripts/world_builder.gd` — reusable procedural 3D environment meshes |
| `RuntimeJoystick.cs` | `scripts/virtual_joystick.gd` — mobile touch joystick |
| Unity runtime UI | `scripts/game_ui.gd` — responsive native Control nodes |

## First vertical slice

- Native Godot project and main scene.
- Compatibility renderer for lower-end hardware.
- Modular 3D street cross, side lanes, storefronts, apartment facades, collidable chai cart, parked vehicles, streetlight poles and pedestrian placeholders, with rainy-night mood.
- First-person CharacterBody3D camera at rider eye level, with a simple scooter handlebar/dashboard cockpit.
- Mobile left joystick movement, right-side drag-to-look and interaction button; keyboard movement + E interaction.
- Five delivery definitions, pickup/drop marker, safe-vs-shortcut decision, time penalty/bonus and shift completion.
- Local profile: wallet, three upgrade levels, completed deliveries, current day, clue count and Old Lane unlock.
- Menu, gameplay HUD, route choice, mystery event, garage and result screens.

## Known source discrepancy

The Unity README's older Milestone F narrative describes a three-delivery session, but the current Unity `DeliveryManager.cs` defines `VerticalSliceDeliveryTarget = 5`. The initial Godot slice uses five deliveries, following current executable source. Reconcile with the original Unity Editor build before calling parity complete.

## Asset policy

No paid asset packs or addons are required for the initial bootable project. The first pass builds reusable meshes and shared materials in GDScript. These are blockout/placeholder assets, **not** final production-grade scooter, character or architecture models. Replace them with imported GLB models and PBR textures after visual direction and asset availability are confirmed.

Krea 3D generation was inspected at kickoff, but the connected workspace reported zero compute balance and a free plan. No paid generation was started. Blender (optional) can be used for custom mesh cleanup; Godot's built-in GLB import is sufficient for integration.

## Performance constraints

- Use Compatibility renderer (OpenGL) for the initial target.
- Reuse shared materials and primitive meshes; avoid many high-cost dynamic lights.
- Rain uses a low particle count.
- The initial world is compact; do not expand into an open world before the delivery loop is stable.
- Landscape mobile layout; verify on a physical Android device before performance claims.

## Test gate

### Static repository checks
- [ ] All referenced files exist.
- [ ] Main scene points to `scripts/main.gd`.
- [ ] No Unity-only assemblies or plugins are referenced.
- [ ] Save path is under `user://`.
- [ ] Project targets Godot 4.7.2 stable and Compatibility renderer.

### Godot Editor checks (not yet run here)
- [ ] Import project without parse/resource errors.
- [ ] Start at main menu.
- [ ] Start shift; move with WASD/arrows or the on-screen joystick; verify movement follows the first-person facing direction.
- [ ] Verify parked cars, chai cart, streetlight poles and pedestrian placeholders block player movement without sealing the road.
- [ ] Pick up a parcel and choose safe/shortcut route.
- [ ] Complete a delivery and verify reward/time bonus.
- [ ] Trigger event during parcel transit; investigate clue.
- [ ] Earn three clues and verify Old Lane gate unlock.
- [ ] Open Garage mid-shift, buy upgrade and resume same delivery.
- [ ] Complete five deliveries and verify results/day save.
- [ ] Restart game and confirm wallet/upgrades/day/clues persist.

### Android checks
- [ ] Export Android debug build.
- [ ] Verify left joystick movement, right-side drag-to-look, interaction button and landscape scaling.
- [ ] Check frame rate, rain density, light count and thermal behavior.
- [ ] Verify save persistence after app restart.

## Development batches

### Batch 0 — 4 Dec 2026
- [x] Confirmed Godot target repo was empty and source Unity repo exists.
- [x] Audited the Unity README, mechanics, art production contract and project version.
- [x] Selected Godot 4.7.2 stable; 4.8 was still a release candidate at kickoff.
- [x] Confirmed no Krea generation credits were available.

### Batch 1 — initial 3D vertical slice
- [x] Added project configuration, main scene, core scripts and docs.
- [ ] Run Godot import/parse in editor.
- [ ] Verify delivery progression and mobile input on a device.

