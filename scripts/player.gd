extends CharacterBody3D

const SPEED := 2.0
const ACCELERATION := 7.5
const DECELERATION := 11.0
const INPUT_DEADZONE := 0.12
const INPUT_RESPONSE := 1.55
const GRAVITY := 18.0

var joystick: Control
var camera_yaw := 0.0
var visual_root: Node3D
var character_visual: Node3D
var walk_phase := 0.0
var start_y := 0.0
var animation_player: AnimationPlayer
var walk_animation := ""
var idle_animation := ""

func _ready() -> void:
	name = "BoyCharacter"
	start_y = 0.0
	floor_snap_length = 0.25
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	collision_mask = 3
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
		# The mirror camera renders only the character's dedicated visual layer.
		_set_visual_layer(character_visual)
	else:
		_build_temporary_visual()
	_set_visual_layer(visual_root)
	_setup_character_animations()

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
	# Analog joystick: ignore tiny accidental movement, then use a soft response curve.
	# This gives precise slow movement near the centre instead of full-speed bursts.
	var input_strength := input_dir.length()
	if input_strength <= INPUT_DEADZONE:
		input_dir = Vector2.ZERO
	else:
		var shaped_strength := pow(inverse_lerp(INPUT_DEADZONE, 1.0, input_strength), INPUT_RESPONSE)
		input_dir = input_dir.normalized() * shaped_strength

	var forward := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	var right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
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

	var is_moving := move_dir.length() > 0.08 and is_on_floor()
	if is_moving:
		var target_yaw := atan2(-move_dir.x, -move_dir.z) + PI
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, 1.0 - exp(-10.0 * delta))
		walk_phase += delta * 8.0
		visual_root.position.y = sin(walk_phase * 2.0) * 0.009
	else:
		visual_root.position.y = move_toward(visual_root.position.y, 0.0, delta * 0.10)
	_update_walk_animation(is_moving)

func _setup_character_animations() -> void:
	animation_player = _find_animation_player(character_visual)
	if animation_player == null:
		push_warning("Player GLB has no AnimationPlayer; a real walk cycle cannot be played.")
		return
	var available_clips := animation_player.get_animation_list()
	print("Player GLB animation clips: ", available_clips)
	for clip_name in available_clips:
		var clip_lower := clip_name.to_lower()
		if walk_animation.is_empty() and (clip_lower.contains("walk") or clip_lower.contains("locomotion")):
			walk_animation = clip_name
		if idle_animation.is_empty() and (clip_lower.contains("idle") or clip_lower.contains("stand")):
			idle_animation = clip_name
	if walk_animation.is_empty():
		push_warning("No walk/locomotion clip found in player GLB. Add or rename a walk animation to enable foot movement.")


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func _update_walk_animation(is_moving: bool) -> void:
	if animation_player == null:
		return
	if is_moving and not walk_animation.is_empty():
		if animation_player.current_animation != walk_animation or not animation_player.is_playing():
			animation_player.play(walk_animation, 0.18)
	elif not idle_animation.is_empty():
		if animation_player.current_animation != idle_animation or not animation_player.is_playing():
			animation_player.play(idle_animation, 0.18)
	elif not walk_animation.is_empty() and animation_player.current_animation == walk_animation:
		# No idle clip was supplied: stop and return to the imported rest pose.
		animation_player.stop()


func _build_temporary_visual() -> void:
	var jacket := _material(Color("#263b4a"), 0.78)
	var jacket_trim := _material(Color("#d2b57f"), 0.48, 0.25)
	var shirt := _material(Color("#48564f"), 0.92)
	var skin := _material(Color("#a96f50"), 0.88)
	var hair := _material(Color("#171b20"), 0.94)
	var trousers := _material(Color("#242b31"), 0.9)
	var shoes := _material(Color("#11161b"), 0.62)
	var sole := _material(Color("#77716a"), 0.86)
	var eye := _material(Color("#17191b"), 0.45)

	# Layered clothing silhouette and natural human proportions.
	_add_capsule_part("Trousers", Vector3(0, 0.73, 0), 0.27, 0.58, trousers)
	_add_capsule_part("JacketTorso", Vector3(0, 1.19, 0), 0.32, 0.69, jacket)
	_add_capsule_part("InnerShirt", Vector3(0, 1.2, -0.018), 0.22, 0.62, shirt)
	_add_box_part("JacketZip", Vector3(0, 1.2, -0.305), Vector3(0.018, 0.47, 0.012), jacket_trim)
	_add_box_part("JacketHem", Vector3(0, 0.91, 0), Vector3(0.52, 0.055, 0.34), jacket)
	_add_capsule_part("Neck", Vector3(0, 1.62, 0), 0.09, 0.16, skin)
	_add_capsule_part("Head", Vector3(0, 1.77, 0), 0.185, 0.25, skin)
	_add_sphere_part("HairCap", Vector3(0, 1.89, 0.005), Vector3(0.19, 0.105, 0.19), hair)
	_add_sphere_part("HairBack", Vector3(0, 1.79, 0.105), Vector3(0.17, 0.16, 0.105), hair)
	_add_sphere_part("LeftEye", Vector3(-0.065, 1.79, -0.174), Vector3(0.018, 0.022, 0.012), eye)
	_add_sphere_part("RightEye", Vector3(0.065, 1.79, -0.174), Vector3(0.018, 0.022, 0.012), eye)

	# Separate shoulder / upper-arm / forearm shapes make the pose readable.
	for side in [-1.0, 1.0]:
		var upper := _add_capsule_part("UpperArm", Vector3(side * 0.34, 1.31, 0), 0.105, 0.43, jacket)
		upper.rotation.z = -side * 0.42
		var lower := _add_capsule_part("Forearm", Vector3(side * 0.46, 1.03, -0.005), 0.085, 0.39, jacket)
		lower.rotation.z = -side * 0.14
		_add_sphere_part("Hand", Vector3(side * 0.49, 0.82, -0.01), Vector3(0.075, 0.09, 0.065), skin)
		_add_box_part("ReflectiveCuff", Vector3(side * 0.47, 0.91, 0), Vector3(0.13, 0.035, 0.17), jacket_trim)
		var leg := _add_capsule_part("LowerLeg", Vector3(side * 0.135, 0.39, 0), 0.105, 0.48, trousers)
		leg.rotation.z = side * 0.025
		_add_box_part("Sneaker", Vector3(side * 0.135, 0.12, -0.075), Vector3(0.23, 0.17, 0.38), shoes)
		_add_box_part("SneakerSole", Vector3(side * 0.135, 0.045, -0.075), Vector3(0.235, 0.045, 0.39), sole)
		_add_box_part("ShoulderPiping", Vector3(side * 0.31, 1.48, -0.01), Vector3(0.07, 0.025, 0.28), jacket_trim)

func _material(color: Color, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _add_box_part(label: String, pos: Vector3, dimensions: Vector3, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	visual_root.add_child(node)
	return node

func _add_sphere_part(label: String, pos: Vector3, dimensions: Vector3, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	node.mesh = mesh
	node.position = pos
	node.scale = dimensions
	node.material_override = mat
	visual_root.add_child(node)
	return node

func _add_capsule_part(label: String, pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	visual_root.add_child(node)
	return node

func _set_visual_layer(node: Node) -> void:
	if node is VisualInstance3D:
		node.layers = 2
	for child in node.get_children():
		_set_visual_layer(child)
