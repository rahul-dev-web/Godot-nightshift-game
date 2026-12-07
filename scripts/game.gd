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
		# Keep the reflection framed on the player while rendering the whole room around him.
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
	# The mirror camera sits behind this wall; hide only this mesh from that viewport.
	# The main gameplay camera still sees layer 4 by default.
	var left_wall_visual := get_node_or_null("LeftWall") as VisualInstance3D
	if left_wall_visual:
		left_wall_visual.layers = 4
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

	_build_room_details()

	# Room perimeter collision; front stays open.
	# Invisible front threshold keeps the player inside while the room remains visually open.
	_box("FrontBoundary", Vector3(0, 1.0, 2.08), Vector3(5.0, 2.0, 0.12), Color.TRANSPARENT, true, 1.0, 0.0, true)
	var front_boundary := get_node_or_null("FrontBoundary") as StaticBody3D
	if front_boundary:
		front_boundary.collision_layer = 2

func _build_room_details() -> void:
	# Floor finish: individual timber boards add readable scale and break up the flat slab.
	var floor_tones := [Color("#514137"), Color("#5b4638"), Color("#49382f"), Color("#554235")]
	for i in range(10):
		_box("FloorBoard_%02d" % i, Vector3(0.0, 0.008, -1.82 + i * 0.405), Vector3(5.0, 0.018, 0.385), floor_tones[i % floor_tones.size()], false, 0.72)
	# Woven rug near the bed / open walking area.
	_box("RoomRugBase", Vector3(0.25, 0.025, 1.18), Vector3(1.75, 0.035, 1.18), Color("#293744"), false, 0.98)
	_box("RoomRugInner", Vector3(0.25, 0.045, 1.18), Vector3(1.58, 0.008, 1.01), Color("#46545a"), false, 1.0)
	_box("RoomRugCenter", Vector3(0.25, 0.051, 1.18), Vector3(1.35, 0.006, 0.78), Color("#35454e"), false, 1.0)

	# Painted timber wainscoting and trim on the rear wall.
	_box("BackWallLowerPanel", Vector3(0.0, 0.34, -1.948), Vector3(5.0, 0.58, 0.025), Color("#75685a"), false, 0.92)
	_box("BackWallChairRail", Vector3(0.0, 0.66, -1.922), Vector3(5.02, 0.045, 0.045), Color("#b09a7c"), false, 0.68)
	_box("BackWallBaseTrim", Vector3(0.0, 0.12, -1.922), Vector3(5.02, 0.045, 0.045), Color("#4b382b"), false, 0.58)
	for i in range(9):
		var panel_x := -2.22 + i * 0.555
		_box("BackWallPanelStile_%02d" % i, Vector3(panel_x, 0.38, -1.921), Vector3(0.025, 0.46, 0.035), Color("#927e69"), false, 0.82)

	# Window treatment: rod, curtains and subtle folds.
	_box("CurtainRod", Vector3(-1.15, 2.37, -1.82), Vector3(1.95, 0.035, 0.035), Color("#292d31"), false, 0.28, 0.62)
	for side in [-1.0, 1.0]:
		var curtain_x := -1.15 + side * 0.72
		_box("CurtainPanel", Vector3(curtain_x, 1.76, -1.84), Vector3(0.30, 1.13, 0.055), Color("#46505a"), false, 0.96)
		for fold in range(3):
			_box("CurtainFold", Vector3(curtain_x + (fold - 1) * 0.075, 1.76, -1.805), Vector3(0.018, 1.06, 0.018), Color("#626b72"), false, 0.98)
	_box("WindowCenterMullion", Vector3(-1.15, 1.75, -1.858), Vector3(0.035, 0.98, 0.025), Color("#202b35"), false, 0.34, 0.35)
	_box("WindowCrossbar", Vector3(-1.15, 1.75, -1.856), Vector3(1.38, 0.035, 0.025), Color("#202b35"), false, 0.34, 0.35)

	# Bed detailing: headboard, feet, blanket piping and bedside cabinet.
	_box("BedHeadboard", Vector3(1.55, 0.83, -1.91), Vector3(1.62, 0.78, 0.12), Color("#493328"), false, 0.66)
	for x in [0.95, 2.15]:
		for z in [-1.78, -0.22]:
			_box("BedLeg", Vector3(x, 0.12, z), Vector3(0.12, 0.24, 0.12), Color("#30231d"), false, 0.62)
	_box("BlanketEdge", Vector3(1.55, 0.756, -0.25), Vector3(1.40, 0.018, 0.035), Color("#a18b6d"), false, 0.82)
	_box("BedsideCabinet", Vector3(0.48, 0.34, -1.36), Vector3(0.52, 0.66, 0.52), Color("#554132"), false, 0.68)
	_box("BedsideCabinetTop", Vector3(0.48, 0.69, -1.36), Vector3(0.57, 0.055, 0.57), Color("#795b43"), false, 0.56)
	_box("BedsideDrawer", Vector3(0.48, 0.48, -1.091), Vector3(0.40, 0.18, 0.025), Color("#76583f"), false, 0.62)
	_box("BedsideHandle", Vector3(0.48, 0.48, -1.068), Vector3(0.10, 0.025, 0.025), Color("#c09a62"), false, 0.25, 0.82)
	_box("BedsideBook", Vector3(0.36, 0.735, -1.38), Vector3(0.24, 0.045, 0.17), Color("#7f4334"), false, 0.92)
	_box("BedsideBookPages", Vector3(0.36, 0.76, -1.38), Vector3(0.225, 0.008, 0.16), Color("#d0c6ae"), false, 0.98)

	# Desk accessories and a simple chair make the work corner less like a blockout.
	_box("Keyboard", Vector3(-1.86, 0.915, 0.69), Vector3(0.56, 0.025, 0.19), Color("#20272d"), false, 0.48, 0.18)
	_box("KeyboardKeys", Vector3(-1.86, 0.931, 0.69), Vector3(0.49, 0.008, 0.14), Color("#78818a"), false, 0.55, 0.08)
	_box("Mouse", Vector3(-0.98, 0.92, 0.62), Vector3(0.095, 0.045, 0.14), Color("#252b30"), false, 0.4, 0.15)
	_box("DeskNotebook", Vector3(-2.02, 0.91, 0.38), Vector3(0.34, 0.025, 0.24), Color("#765142"), false, 0.94)
	_box("DeskNotebookPages", Vector3(-2.02, 0.925, 0.38), Vector3(0.31, 0.008, 0.22), Color("#cfc4ac"), false, 0.98)
	_box("DeskMug", Vector3(-0.82, 0.99, 0.91), Vector3(0.12, 0.16, 0.12), Color("#d2c4ad"), false, 0.36)
	_box("DeskChairSeat", Vector3(-1.55, 0.47, 1.45), Vector3(0.66, 0.12, 0.62), Color("#292f35"), false, 0.82)
	_box("DeskChairBack", Vector3(-1.55, 0.91, 1.72), Vector3(0.66, 0.78, 0.12), Color("#333a40"), false, 0.82)
	for x in [-1.82, -1.28]:
		_box("DeskChairLeg", Vector3(x, 0.22, 1.45), Vector3(0.065, 0.46, 0.065), Color("#242a30"), false, 0.54, 0.18)

	# Wall art, shelf books and a small plant add non-functional room detail.
	_box("WallArtFrame", Vector3(0.30, 1.78, -1.94), Vector3(0.82, 0.62, 0.065), Color("#2a2d31"), false, 0.34, 0.25)
	_box("WallArtMat", Vector3(0.30, 1.78, -1.901), Vector3(0.72, 0.52, 0.018), Color("#c2b39b"), false, 0.94)
	_box("WallArtImage", Vector3(0.30, 1.78, -1.887), Vector3(0.60, 0.40, 0.012), Color("#53636b"), false, 0.94)
	_box("WallArtHorizon", Vector3(0.30, 1.70, -1.878), Vector3(0.58, 0.035, 0.008), Color("#b58a62"), false, 0.9)
	_box("ShelfBookA", Vector3(0.62, 2.27, -1.80), Vector3(0.11, 0.23, 0.17), Color("#8a4939"), false, 0.85)
	_box("ShelfBookB", Vector3(0.76, 2.25, -1.80), Vector3(0.12, 0.19, 0.17), Color("#536b67"), false, 0.9)
	_box("ShelfBookC", Vector3(0.90, 2.28, -1.80), Vector3(0.10, 0.25, 0.17), Color("#b08b55"), false, 0.82)
	_box("PlantPot", Vector3(1.35, 2.28, -1.80), Vector3(0.19, 0.22, 0.19), Color("#8a5a43"), false, 0.9)
	_box("PlantStem", Vector3(1.35, 2.47, -1.80), Vector3(0.035, 0.23, 0.035), Color("#53664a"), false, 0.95)
	for leaf in range(4):
		_box("PlantLeaf", Vector3(1.25 + leaf * 0.065, 2.49 + (leaf % 2) * 0.045, -1.80), Vector3(0.10, 0.19, 0.035), Color("#61764e"), false, 0.96)

	# Door hardware and wardrobe panel details.
	_box("DoorInnerPanel", Vector3(2.414, 1.08, 0.95), Vector3(0.018, 1.62, 0.72), Color("#684b37"), false, 0.72)
	_box("DoorKnobBase", Vector3(2.405, 1.02, 1.28), Vector3(0.035, 0.12, 0.12), Color("#9e8156"), false, 0.28, 0.78)
	_box("DoorKnob", Vector3(2.37, 1.02, 1.28), Vector3(0.055, 0.07, 0.07), Color("#c1a06b"), false, 0.22, 0.9)
	_box("WardrobePanel", Vector3(-1.58, 1.0, -1.215), Vector3(0.018, 1.62, 0.43), Color("#604936"), false, 0.7)
	_box("WardrobeSecondHandle", Vector3(-1.54, 1.05, -1.48), Vector3(0.035, 0.22, 0.035), Color("#b18b55"), false, 0.26, 0.8)
	_box("LaundryBasket", Vector3(2.00, 0.28, 1.67), Vector3(0.42, 0.52, 0.42), Color("#69665e"), false, 0.96)
	_box("LaundryBasketRim", Vector3(2.00, 0.55, 1.67), Vector3(0.46, 0.045, 0.46), Color("#8a877e"), false, 0.88)
	_box("Shoebox", Vector3(1.92, 0.12, -0.12), Vector3(0.48, 0.22, 0.34), Color("#90704f"), false, 0.95)
	_box("ShoeboxLid", Vector3(1.92, 0.245, -0.12), Vector3(0.50, 0.035, 0.36), Color("#b18d63"), false, 0.88)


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
	# Render room (layer 1) and character (layer 2); mirror itself is isolated on layer 4.
	mirror_camera.cull_mask = 3
	mirror_camera.current = true
	mirror_viewport.add_child(mirror_camera)
	var mirror_mesh := MeshInstance3D.new()
	mirror_mesh.name = "FullLengthMirror"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.92, 1.62)
	mirror_mesh.mesh = quad
	mirror_mesh.position = Vector3(-2.465, 1.55, 0.1)
	mirror_mesh.layers = 4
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
	# Prevent the mirror surface and its frame from recursively appearing in their own viewport.
	for frame_name in ["MirrorFrameTop", "MirrorFrameBottom", "MirrorFrameLeft", "MirrorFrameRight"]:
		var frame_node := get_node_or_null(frame_name) as VisualInstance3D
		if frame_node:
			frame_node.layers = 4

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
