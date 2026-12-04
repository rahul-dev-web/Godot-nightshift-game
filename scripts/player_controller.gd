class_name NightShiftPlayer
extends CharacterBody3D

signal moved(position: Vector3)

var move_speed := 7.2
var acceleration := 18.0
var deceleration := 24.0
var gravity := 18.0
var controls_enabled := true
var joystick_input := Vector2.ZERO
var first_person_camera: Camera3D
var camera_pitch := 0.0
var look_touch_index := -1
var mouse_look_active := false
var look_sensitivity := 0.0035

func _ready() -> void:
	_add_keyboard_actions()
	_build_collision()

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

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			var viewport_width := get_viewport().get_visible_rect().size.x
			if event.position.x >= viewport_width * 0.42:
				look_touch_index = event.index
		elif event.index == look_touch_index:
			look_touch_index = -1
	elif event is InputEventScreenDrag and event.index == look_touch_index:
		_apply_look(event.relative)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		mouse_look_active = event.pressed
	elif event is InputEventMouseMotion and mouse_look_active:
		_apply_look(event.relative)
		get_viewport().set_input_as_handled()

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * look_sensitivity)
	camera_pitch = clampf(
		camera_pitch - relative.y * look_sensitivity,
		deg_to_rad(-55.0),
		deg_to_rad(40.0)
	)
	if first_person_camera != null:
		first_person_camera.rotation.x = camera_pitch

func reset_view() -> void:
	rotation = Vector3.ZERO
	camera_pitch = 0.0
	look_touch_index = -1
	mouse_look_active = false
	if first_person_camera != null:
		first_person_camera.rotation = Vector3.ZERO

func _build_collision() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.65
	collider.shape = capsule
	collider.position.y = 0.85
	add_child(collider)

func apply_upgrade_levels(speed_level: int, handling_level: int) -> void:
	move_speed = 7.2 * (1.0 + float(speed_level) * 0.055)
	acceleration = 18.0 * (1.0 + float(handling_level) * 0.08)
	deceleration = 24.0 * (1.0 + float(handling_level) * 0.08)

func set_joystick(value: Vector2) -> void:
	joystick_input = value.limit_length(1.0)

func set_controls_enabled(value: bool) -> void:
	controls_enabled = value
	if not value:
		joystick_input = Vector2.ZERO
		look_touch_index = -1
		mouse_look_active = false
		velocity.x = 0.0
		velocity.z = 0.0

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
	else:
		var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var input_vector := joystick_input if joystick_input.length() > 0.12 else keyboard
		input_vector = input_vector.limit_length(1.0)
		var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
		var world_direction := global_basis * local_direction
		world_direction.y = 0.0
		world_direction = world_direction.normalized()
		var target := world_direction * move_speed * input_vector.length()
		var rate := acceleration if input_vector.length() > 0.05 else deceleration
		velocity.x = move_toward(velocity.x, target.x, rate * delta)
		velocity.z = move_toward(velocity.z, target.z, rate * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	moved.emit(global_position)
