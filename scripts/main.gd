extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const WorldScript = preload("res://scripts/world_builder.gd")
const StateScript = preload("res://scripts/game_state.gd")
const SaveScript = preload("res://scripts/save_manager.gd")
const UIScript = preload("res://scripts/game_ui.gd")

var world: NightShiftWorld
var player: NightShiftPlayer
var game_state: NightShiftState
var save_manager: NightShiftSave
var game_ui: NightShiftUI
var camera: Camera3D

func _ready() -> void:
	_setup_world()
	_setup_player()
	_setup_state()
	_setup_ui()
	_setup_camera()
	_apply_profile()
	player.set_controls_enabled(false)
	game_ui.show_menu(save_manager.profile)

func _setup_world() -> void:
	world = WorldScript.new()
	world.name = "NightCity"
	add_child(world)
	world.build()

func _setup_player() -> void:
	player = PlayerScript.new()
	player.name = "Courier"
	player.position = Vector3(0.0, 0.12, 15.0)
	add_child(player)

func _setup_state() -> void:
	save_manager = SaveScript.new()
	save_manager.name = "SaveManager"
	add_child(save_manager)

	game_state = StateScript.new()
	game_state.name = "GameState"
	add_child(game_state)
	game_state.configure(save_manager)

	game_state.ui_state_changed.connect(_on_ui_state_changed)
	game_state.hud_changed.connect(game_ui_update_hud)
	game_state.objective_changed.connect(_on_objective_changed)
	game_state.objective_cleared.connect(world.clear_objective)
	game_state.toast_requested.connect(_on_toast_requested)
	game_state.profile_changed.connect(_on_profile_changed)

func _setup_ui() -> void:
	game_ui = UIScript.new()
	game_ui.name = "GameUI"
	add_child(game_ui)
	game_ui.start_requested.connect(_on_start_requested)
	game_ui.action_requested.connect(_on_action_requested)
	game_ui.garage_requested.connect(game_state.open_garage)
	game_ui.route_selected.connect(game_state.choose_route)
	game_ui.event_choice_requested.connect(game_state.resolve_event)
	game_ui.upgrade_requested.connect(_on_upgrade_requested)
	game_ui.continue_requested.connect(game_state.resume_from_garage)
	game_ui.menu_requested.connect(game_state.return_to_menu)
	game_ui.joystick_changed.connect(player.set_joystick)

func _setup_camera() -> void:
	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.current = true
	camera.fov = 82.0
	camera.near = 0.05
	camera.position = Vector3(0.0, 1.62, 0.08)
	player.add_child(camera)
	player.first_person_camera = camera
	_build_first_person_cockpit()

func _build_first_person_cockpit() -> void:
	var handlebar := MeshInstance3D.new()
	var handle_mesh := CylinderMesh.new()
	handle_mesh.top_radius = 0.035
	handle_mesh.bottom_radius = 0.035
	handle_mesh.height = 1.18
	handlebar.mesh = handle_mesh
	handlebar.position = Vector3(0.0, -0.43, -0.62)
	handlebar.rotation.z = deg_to_rad(90.0)
	handlebar.material_override = _cockpit_material(Color(0.035, 0.045, 0.052))
	camera.add_child(handlebar)

	for side in [-1.0, 1.0]:
		var grip := MeshInstance3D.new()
		var grip_mesh := BoxMesh.new()
		grip_mesh.size = Vector3(0.22, 0.075, 0.13)
		grip.mesh = grip_mesh
		grip.position = Vector3(side * 0.53, -0.43, -0.62)
		grip.material_override = _cockpit_material(Color(0.08, 0.09, 0.1))
		camera.add_child(grip)

	var dashboard := MeshInstance3D.new()
	var dashboard_mesh := BoxMesh.new()
	dashboard_mesh.size = Vector3(0.62, 0.17, 0.22)
	dashboard.mesh = dashboard_mesh
	dashboard.position = Vector3(0.0, -0.54, -0.54)
	dashboard.material_override = _cockpit_material(Color(0.055, 0.085, 0.095))
	camera.add_child(dashboard)

	var display := MeshInstance3D.new()
	var display_mesh := BoxMesh.new()
	display_mesh.size = Vector3(0.24, 0.075, 0.014)
	display.mesh = display_mesh
	display.position = Vector3(0.0, -0.48, -0.66)
	display.material_override = _cockpit_material(Color(0.09, 0.38, 0.35), true)
	camera.add_child(display)

func _cockpit_material(tint: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.68
	if emissive:
		material.emission_enabled = true
		material.emission = tint * 0.35
	return material

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_on_action_requested()
		elif event.keycode == KEY_G and game_state.mode == "playing":
			game_state.open_garage()
		elif event.keycode == KEY_ESCAPE:
			if game_state.mode == "playing":
				game_state.open_garage()
			elif game_state.mode == "garage":
				game_state.resume_from_garage()

func _on_start_requested() -> void:
	player.global_position = Vector3(0.0, 0.12, 15.0)
	player.velocity = Vector3.ZERO
	player.set_joystick(Vector2.ZERO)
	player.reset_view()
	game_state.start_shift()

func _on_action_requested() -> void:
	if game_state != null and player != null:
		game_state.interact(player.global_position)

func _on_upgrade_requested(kind: String) -> void:
	game_state.purchase_upgrade(kind)

func _on_objective_changed(position: Vector3, is_pickup: bool) -> void:
	world.set_objective(position, is_pickup)

func _on_toast_requested(message: String) -> void:
	if game_ui != null:
		game_ui.show_toast(message)

func game_ui_update_hud(snapshot: Dictionary) -> void:
	if game_ui != null:
		game_ui.update_hud(snapshot)

func _on_profile_changed(_profile: Dictionary) -> void:
	_apply_profile()

func _apply_profile() -> void:
	if player == null or save_manager == null:
		return
	player.apply_upgrade_levels(
		int(save_manager.profile.get("speed_level", 0)),
		int(save_manager.profile.get("handling_level", 0))
	)
	if world != null and bool(save_manager.profile.get("unlocked_old_lane", false)):
		world.unlock_old_lane()

func _on_ui_state_changed(state_name: String, payload: Dictionary) -> void:
	match state_name:
		"menu":
			player.set_controls_enabled(false)
			game_ui.show_menu(payload)
		"hud":
			player.set_controls_enabled(true)
			game_ui.show_hud()
			game_ui.update_hud(game_state.get_hud_snapshot())
		"route":
			player.set_controls_enabled(false)
			game_ui.show_route_choice(str(payload.get("destination", "Unknown address")))
		"event":
			player.set_controls_enabled(false)
			game_ui.show_event(payload)
		"garage":
			player.set_controls_enabled(false)
			game_ui.show_garage(payload)
		"results":
			player.set_controls_enabled(false)
			game_ui.show_results(payload)
