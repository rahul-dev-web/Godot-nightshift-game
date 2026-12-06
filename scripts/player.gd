extends CharacterBody3D

const SPEED := 3.2
const ACCELERATION := 15.0
const DECELERATION := 18.0
const GRAVITY := 18.0

var joystick: Control
var visual_root: Node3D
var character_visual: Node3D
var walk_phase := 0.0
var start_y := 0.0

func _ready() -> void:
	name = "BoyCharacter"
	start_y = 0.0
	floor_snap_length = 0.25
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.72
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.86
	add_child(collision)

	visual_root = Node3D.new()
	visual_root.name = "CharacterVisual"
	add_child(visual_root)
	var model_scene: PackedScene = load("res://assets/boy_delivery_worker.glb") if ResourceLoader.exists("res://assets/boy_delivery_worker.glb") else null
	if model_scene:
		character_visual = model_scene.instantiate()
		character_visual.name = "BoyModel"
		visual_root.add_child(character_visual)
		# Imported character is normalised to 1.75 m by the asset pipeline.
	else:
		_build_temporary_visual()

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if joystick and joystick.has_method("get_output"):
		var touch_dir: Vector2 = joystick.get_output()
		if touch_dir.length() > input_dir.length():
			input_dir = touch_dir
	input_dir = input_dir.limit_length(1.0)

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var move_dir := (right * input_dir.x + forward * -input_dir.y)
	move_dir.y = 0.0
	move_dir = move_dir.normalized()

	var target_velocity := move_dir * SPEED
	var rate := ACCELERATION if move_dir.length() > 0.01 else DECELERATION
	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if move_dir.length() > 0.08:
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, 1.0 - exp(-12.0 * delta))
		walk_phase += delta * 9.0
		visual_root.position.y = sin(walk_phase * 2.0) * 0.025
	else:
		visual_root.position.y = move_toward(visual_root.position.y, 0.0, delta * 0.12)

func _build_temporary_visual() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("#263b4a")
	body_mat.roughness = 0.82
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#a96f50")
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color("#171b20")
	_add_capsule_part("Body", Vector3(0, 1.05, 0), 0.31, 0.62, body_mat)
	_add_capsule_part("Head", Vector3(0, 1.78, 0), 0.19, 0.22, skin_mat)
	_add_capsule_part("Hair", Vector3(0, 1.91, -0.015), 0.19, 0.10, hair_mat)
	for side in [-1.0, 1.0]:
		_add_capsule_part("Leg", Vector3(side * 0.13, 0.47, 0), 0.105, 0.43, body_mat)
		_add_capsule_part("Arm", Vector3(side * 0.39, 1.08, 0), 0.09, 0.42, body_mat)

func _add_capsule_part(label: String, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	visual_root.add_child(node)
