class_name NightShiftPlayer
extends CharacterBody3D

signal moved(position: Vector3)

var move_speed := 7.2
var acceleration := 18.0
var deceleration := 24.0
var gravity := 18.0
var controls_enabled := true
var joystick_input := Vector2.ZERO
var visual_root: Node3D

func _ready() -> void:
	_add_keyboard_actions()
	_build_collision()
	_build_scooter_visual()

func _add_keyboard_actions() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_back", KEY_DOWN)

func _add_key_action(action_name: String, key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action_name, event)

func _build_collision() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.65
	collider.shape = capsule
	collider.position.y = 0.85
	add_child(collider)

func _build_scooter_visual() -> void:
	visual_root = Node3D.new()
	visual_root.name = "CourierScooterVisual"
	add_child(visual_root)

	_add_box(visual_root, Vector3(0.0, 0.78, 0.0), Vector3(0.78, 0.38, 1.6), Color(0.035, 0.13, 0.18))
	_add_box(visual_root, Vector3(0.0, 1.03, -0.28), Vector3(0.48, 0.42, 0.55), Color(0.88, 0.39, 0.12))
	_add_box(visual_root, Vector3(0.0, 1.43, -0.35), Vector3(0.48, 0.16, 0.5), Color(0.06, 0.075, 0.09))
	_add_box(visual_root, Vector3(0.0, 1.1, 0.3), Vector3(0.3, 0.45, 0.35), Color(0.12, 0.25, 0.27))
	_add_wheel(Vector3(0.0, 0.42, -0.55))
	_add_wheel(Vector3(0.0, 0.42, 0.62))
	_add_box(visual_root, Vector3(0.0, 1.85, -0.22), Vector3(0.54, 0.5, 0.54), Color(0.09, 0.12, 0.15), true)
	_add_box(visual_root, Vector3(0.0, 2.12, -0.22), Vector3(0.34, 0.3, 0.36), Color(0.87, 0.58, 0.31), true)
	_add_box(visual_root, Vector3(0.0, 1.45, 0.4), Vector3(0.72, 0.72, 0.48), Color(0.08, 0.3, 0.31), true)

func _add_wheel(at: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.39
	mesh.bottom_radius = 0.39
	mesh.height = 0.18
	wheel.mesh = mesh
	wheel.position = at
	wheel.rotation_degrees.z = 90.0
	wheel.material_override = _material(Color(0.018, 0.022, 0.028))
	visual_root.add_child(wheel)

func _add_box(parent: Node3D, at: Vector3, dimensions: Vector3, tint: Color, emissive: bool = false) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = at
	var mat := _material(tint)
	if emissive:
		mat.emission_enabled = true
		mat.emission = tint * 0.24
	instance.material_override = mat
	parent.add_child(instance)

func _material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.78
	return mat

func apply_upgrade_levels(speed_level: int, handling_level: int) -> void:
	move_speed = 7.2 * (1.0 + float(speed_level) * 0.055)
	acceleration = 18.0 * (1.0 + float(handling_level) * 0.08)
	deceleration = 24.0 * (1.0 + float(handling_level) * 0.08)

func set_joystick(value: Vector2) -> void:
	joystick_input = value.limit_length(1.0)

func set_controls_enabled(value: bool) -> void:
	controls_enabled = value
	if not value:
		velocity.x = 0.0
		velocity.z = 0.0

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
	else:
		var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var input_vector := joystick_input if joystick_input.length() > 0.12 else keyboard
		var target := Vector3(input_vector.x, 0.0, input_vector.y) * move_speed
		var rate := acceleration if input_vector.length() > 0.05 else deceleration
		velocity.x = move_toward(velocity.x, target.x, rate * delta)
		velocity.z = move_toward(velocity.z, target.z, rate * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	var planar := Vector3(velocity.x, 0.0, velocity.z)
	if planar.length() > 0.25 and visual_root != null:
		var target_angle := atan2(planar.x, planar.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_angle, 8.0 * delta)

	moved.emit(global_position)
