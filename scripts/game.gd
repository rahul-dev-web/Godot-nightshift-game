extends Node3D

const PlayerController = preload("res://scripts/player.gd")
const MobileJoystick = preload("res://scripts/mobile_joystick.gd")

var player: CharacterBody3D
var camera: Camera3D
var camera_pivot: Node3D
var camera_yaw := 0.0
var camera_pitch := -0.04
var mirror_viewport: SubViewport
var mirror_camera: Camera3D

func _ready() -> void:
	_build_environment()
	_build_room()
	_build_player()
	_build_hud()

func _process(delta: float) -> void:
	if player == null or camera == null or camera_pivot == null:
		return
	var target := player.global_position + Vector3(0.0, 1.35, 0.0)
	camera_pivot.global_position = camera_pivot.global_position.lerp(target, 1.0 - exp(-9.0 * delta))
	camera_pivot.rotation.y = camera_yaw
	camera_pivot.rotation.x = camera_pitch
	player.camera_yaw = camera_yaw
	# Raycast the camera boom against room geometry so it never cuts through walls.
	var target_point := camera_pivot.global_position + Vector3(0.0, 0.18, 0.0)
	var desired_camera := camera_pivot.global_transform * Vector3(0.55, 0.22, 4.25)
	var query := PhysicsRayQueryParameters3D.create(target_point, desired_camera, 1, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	camera.global_position = hit.position + hit.normal * 0.16 if not hit.is_empty() else desired_camera
	if mirror_camera:
		mirror_camera.look_at(player.global_position + Vector3(0.0, 0.95, 0.0), Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	# Right-side touch drag or right mouse drag rotates the over-the-shoulder camera.
	if event is InputEventScreenDrag:
		var width := get_viewport().get_visible_rect().size.x
		if event.position.x > width * 0.32:
			camera_yaw -= event.relative.x * 0.006
			camera_pitch = clamp(camera_pitch - event.relative.y * 0.004, deg_to_rad(-18.0), deg_to_rad(32.0))
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.004
		camera_pitch = clamp(camera_pitch - event.relative.y * 0.003, deg_to_rad(-18.0), deg_to_rad(32.0))

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#07111d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#7890ad")
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.18
	env.glow_bloom = 0.08
	world.environment = env
	add_child(world)

	var moon := DirectionalLight3D.new()
	moon.name = "CoolNightFill"
	moon.rotation_degrees = Vector3(-42, -28, 0)
	moon.light_color = Color("#8ba9d1")
	moon.light_energy = 0.22
	moon.shadow_enabled = true
	add_child(moon)

func _build_room() -> void:
	# 5m x 4m room, 2.8m ceiling; open front for a clear third-person view.
	_box("Floor", Vector3(0, -0.12, 0), Vector3(5.2, 0.24, 4.2), Color("#40352f"), true, 0.88)
	_box("BackWall", Vector3(0, 1.4, -2.05), Vector3(5.2, 2.8, 0.16), Color("#8d8274"), true, 0.94)
	_box("LeftWall", Vector3(-2.55, 1.4, 0), Vector3(0.16, 2.8, 4.2), Color("#6c7778"), true, 0.92)
	_box("RightWall", Vector3(2.55, 1.4, 0), Vector3(0.16, 2.8, 4.2), Color("#6c7778"), true, 0.92)
	_box("Ceiling", Vector3(0, 2.83, 0), Vector3(5.2, 0.12, 4.2), Color("#333a42"), false, 0.95)

	# Warm wood skirting and ceiling trim.
	for side in [-1.0, 1.0]:
		_box("Skirting", Vector3(side * 2.455, 0.09, 0), Vector3(0.035, 0.18, 4.0), Color("#35271f"), false, 0.62)
	_box("BackSkirting", Vector3(0, 0.09, -1.94), Vector3(5.0, 0.18, 0.035), Color("#35271f"), false, 0.62)

	# Window and cool exterior light.
	_box("WindowFrame", Vector3(-1.15, 1.75, -1.94), Vector3(1.55, 1.12, 0.08), Color("#2b333a"), false, 0.38, 0.55)
	_box("WindowGlass", Vector3(-1.15, 1.75, -1.885), Vector3(1.38, 0.96, 0.025), Color("#29465b"), false, 0.12, 0.25)
	_box("WindowSill", Vector3(-1.15, 1.16, -1.86), Vector3(1.7, 0.07, 0.22), Color("#594335"), false, 0.58)
	var window_light := OmniLight3D.new()
	window_light.position = Vector3(-1.2, 1.7, -1.5)
	window_light.light_color = Color("#6d9fcf")
	window_light.light_energy = 0.55
	window_light.omni_range = 4.5
	window_light.shadow_enabled = true
	add_child(window_light)

	# Compact bed, mattress, pillow and folded blanket.
	_box("BedFrame", Vector3(1.55, 0.28, -1.0), Vector3(1.55, 0.42, 1.9), Color("#4b3429"), true, 0.7)
	_box("Mattress", Vector3(1.55, 0.55, -1.0), Vector3(1.48, 0.22, 1.82), Color("#b7b1a4"), false, 0.96)
	_box("Pillow", Vector3(1.55, 0.7, -1.68), Vector3(0.72, 0.14, 0.42), Color("#ded8c9"), false, 0.94)
	_box("Blanket", Vector3(1.55, 0.69, -0.65), Vector3(1.46, 0.12, 0.82), Color("#35485a"), false, 0.94)

	# Desk, drawers, laptop and practical lamp.
	_box("DeskTop", Vector3(-1.5, 0.83, 0.7), Vector3(1.65, 0.12, 0.72), Color("#65442e"), true, 0.56)
	for x in [-2.18, -0.82]:
		_box("DeskLeg", Vector3(x, 0.42, 0.7), Vector3(0.09, 0.82, 0.09), Color("#30251f"), false, 0.64)
	_box("DrawerUnit", Vector3(-1.95, 0.42, 0.7), Vector3(0.42, 0.72, 0.58), Color("#57402f"), true, 0.65)
	_box("LaptopBase", Vector3(-1.42, 0.91, 0.58), Vector3(0.58, 0.035, 0.38), Color("#1d252d"), false, 0.34, 0.7)
	_box("LaptopScreen", Vector3(-1.42, 1.12, 0.75), Vector3(0.58, 0.4, 0.035), Color("#253b4a"), false, 0.25, 0.25)
	_box("LaptopDisplay", Vector3(-1.42, 1.12, 0.728), Vector3(0.51, 0.32, 0.012), Color("#7c9fb0"), false, 0.2, 0.7)
	var desk_lamp := OmniLight3D.new()
	desk_lamp.position = Vector3(-0.95, 1.55, 0.65)
	desk_lamp.light_color = Color("#ffc27d")
	desk_lamp.light_energy = 1.15
	desk_lamp.omni_range = 3.0
	desk_lamp.shadow_enabled = true
	add_child(desk_lamp)
	_box("LampStem", Vector3(-0.95, 1.22, 0.65), Vector3(0.045, 0.55, 0.045), Color("#30343a"), false, 0.3, 0.72)
	_box("LampShade", Vector3(-0.95, 1.52, 0.65), Vector3(0.3, 0.12, 0.3), Color("#c28b51"), false, 0.42, 0.3)

	# Wardrobe, wall shelf, door and delivery bag.
	_box("Wardrobe", Vector3(-2.0, 1.0, -1.25), Vector3(0.78, 2.0, 0.65), Color("#554338"), true, 0.72)
	_box("WardrobeDoor", Vector3(-1.58, 1.0, -1.25), Vector3(0.035, 1.86, 0.58), Color("#70543f"), false, 0.62)
	_box("WardrobeHandle", Vector3(-1.54, 1.05, -1.0), Vector3(0.035, 0.22, 0.035), Color("#b18b55"), false, 0.26, 0.8)
	_box("WallShelf", Vector3(1.0, 2.15, -1.93), Vector3(1.2, 0.08, 0.25), Color("#503b2d"), false, 0.65)
	_box("DeliveryBag", Vector3(0.2, 0.42, -1.65), Vector3(0.48, 0.72, 0.32), Color("#bd6b32"), false, 0.82)
	_box("Door", Vector3(2.47, 1.05, 0.95), Vector3(0.08, 2.1, 1.0), Color("#59402f"), false, 0.68)

	# Warm overhead practical.
	var ceiling_light := OmniLight3D.new()
	ceiling_light.position = Vector3(0.0, 2.55, 0.3)
	ceiling_light.light_color = Color("#ffd2a1")
	ceiling_light.light_energy = 1.25
	ceiling_light.omni_range = 5.0
	ceiling_light.shadow_enabled = true
	add_child(ceiling_light)
	_box("CeilingFixture", Vector3(0, 2.73, 0.3), Vector3(0.55, 0.045, 0.28), Color("#f2d9b2"), false, 0.35, 0.3)

	# Room perimeter collision; front stays open.
	# Invisible front threshold keeps the player inside while the room remains visually open.
	_box("FrontBoundary", Vector3(0, 1.0, 2.08), Vector3(5.0, 2.0, 0.12), Color.TRANSPARENT, true, 1.0, 0.0, true)
	var front_boundary := get_node_or_null("FrontBoundary") as StaticBody3D
	if front_boundary:
		front_boundary.collision_layer = 2

func _build_player() -> void:
	player = PlayerController.new()
	player.name = "BoyCharacter"
	player.position = Vector3(0.0, 0.05, 0.65)
	add_child(player)
	camera_pivot = Node3D.new()
	camera_pivot.name = "OverShoulderCameraPivot"
	camera_pivot.position = player.position + Vector3(0.0, 1.35, 0.0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "GTAStyleFollowCamera"
	camera.current = true
	camera.fov = 62.0
	camera.position = Vector3(0.55, 0.22, 4.25)
	camera.rotation = Vector3(-0.035, 0.13, 0.0)
	camera_pivot.add_child(camera)
	_build_mirror()


func _build_mirror() -> void:
	# A real-time character-only SubViewport reflection, avoiding recursive room rendering.
	mirror_viewport = SubViewport.new()
	mirror_viewport.name = "MirrorReflectionViewport"
	mirror_viewport.size = Vector2i(512, 768)
	mirror_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	mirror_viewport.world_3d = get_viewport().world_3d
	add_child(mirror_viewport)
	mirror_camera = Camera3D.new()
	mirror_camera.name = "MirrorReflectionCamera"
	mirror_camera.position = Vector3(-2.75, 1.55, 0.1)
	mirror_camera.fov = 48.0
	mirror_camera.cull_mask = 2
	mirror_camera.current = true
	mirror_viewport.add_child(mirror_camera)
	var mirror_mesh := MeshInstance3D.new()
	mirror_mesh.name = "FullLengthMirror"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.92, 1.62)
	mirror_mesh.mesh = quad
	mirror_mesh.position = Vector3(-2.465, 1.55, 0.1)
	mirror_mesh.rotation.y = PI * 0.5
	var mirror_mat := StandardMaterial3D.new()
	mirror_mat.albedo_texture = mirror_viewport.get_texture()
	mirror_mat.roughness = 0.08
	mirror_mat.metallic = 0.65
	mirror_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mirror_mesh.material_override = mirror_mat
	add_child(mirror_mesh)
	# Brushed-metal frame around the mirror.
	_box("MirrorFrameTop", Vector3(-2.44, 2.39, 0.1), Vector3(0.055, 0.055, 1.02), Color("#8a8e91"), false, 0.28, 0.82)
	_box("MirrorFrameBottom", Vector3(-2.44, 0.71, 0.1), Vector3(0.055, 0.055, 1.02), Color("#8a8e91"), false, 0.28, 0.82)
	_box("MirrorFrameLeft", Vector3(-2.44, 1.55, -0.41), Vector3(0.055, 1.72, 0.055), Color("#8a8e91"), false, 0.28, 0.82)
	_box("MirrorFrameRight", Vector3(-2.44, 1.55, 0.61), Vector3(0.055, 1.72, 0.055), Color("#8a8e91"), false, 0.28, 0.82)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	var title := Label.new()
	title.text = "NIGHT SHIFT  /  ROOM 01"
	title.position = Vector2(28, 22)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#e8d6b9"))
	layer.add_child(title)
	var hint := Label.new()
	hint.text = "WASD / ARROWS MOVE  •  DRAG RIGHT SIDE TO ROTATE CAMERA"
	hint.position = Vector2(30, 50)
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color("#9aa9b5"))
	layer.add_child(hint)
	var joystick := MobileJoystick.new()
	joystick.name = "MobileJoystick"
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(30, -210)
	joystick.custom_minimum_size = Vector2(170, 170)
	layer.add_child(joystick)
	player.joystick = joystick

func _box(label: String, pos: Vector3, size: Vector3, color: Color, collision := false, roughness := 0.8, metallic := 0.0, collider_only := false) -> void:
	if collider_only:
		var body := StaticBody3D.new()
		body.name = label
		body.position = pos
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
		return
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	mat.metallic_specular = 0.35
	mesh_node.material_override = mat
	add_child(mesh_node)
	if collision:
		var body := StaticBody3D.new()
		body.name = label + "Body"
		body.position = pos
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
