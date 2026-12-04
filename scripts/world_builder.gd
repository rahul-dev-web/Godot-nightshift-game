class_name NightShiftWorld
extends Node3D

var objective_marker: Node3D
var old_lane_gate: StaticBody3D
var environment: WorldEnvironment

var asphalt := Color(0.035, 0.047, 0.061)
var warm_light := Color(1.0, 0.58, 0.24)
var teal_light := Color(0.12, 0.72, 0.72)

func build() -> void:
	_build_lighting()
	_build_ground_and_roads()
	_build_buildings()
	_build_street_props()
	_build_old_lane()
	_build_traffic_and_people()
	_build_rain()
	_build_objective_marker()

func _build_lighting() -> void:
	environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.019, 0.034)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.31, 0.37, 0.48)
	env.ambient_light_energy = 0.68
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	moon.light_color = Color(0.39, 0.49, 0.68)
	moon.light_energy = 0.24
	add_child(moon)

func _build_ground_and_roads() -> void:
	_add_box("NeighborhoodGround", Vector3(0.0, -0.42, 0.0), Vector3(94.0, 0.7, 94.0), Color(0.075, 0.083, 0.09))
	_add_floor_collider()
	_add_box("NorthSouthRoad", Vector3(0.0, -0.04, 0.0), Vector3(10.0, 0.14, 90.0), asphalt)
	_add_box("EastWestRoad", Vector3(0.0, -0.035, 0.0), Vector3(90.0, 0.15, 10.0), asphalt)
	_add_box("SouthLane", Vector3(-19.0, -0.02, 22.0), Vector3(5.5, 0.13, 38.0), Color(0.043, 0.055, 0.066))
	_add_box("EastLane", Vector3(22.0, -0.02, -18.0), Vector3(38.0, 0.13, 5.5), Color(0.043, 0.055, 0.066))

	for side in [-1.0, 1.0]:
		_add_box("Sidewalk", Vector3(side * 7.0, 0.03, 0.0), Vector3(3.4, 0.26, 90.0), Color(0.19, 0.2, 0.21))
		_add_box("Sidewalk", Vector3(0.0, 0.025, side * 7.0), Vector3(90.0, 0.25, 3.4), Color(0.19, 0.2, 0.21))

	for x in [-3.0, 3.0]:
		_add_box("LaneLine", Vector3(x, 0.045, 0.0), Vector3(0.08, 0.018, 90.0), Color(0.43, 0.39, 0.29))
	for z in [-3.0, 3.0]:
		_add_box("LaneLine", Vector3(0.0, 0.045, z), Vector3(90.0, 0.018, 0.08), Color(0.43, 0.39, 0.29))

	for i in range(7):
		var stripe_z := -4.0 + float(i) * 1.25
		_add_box("CrosswalkStripe", Vector3(0.0, 0.06, stripe_z), Vector3(6.2, 0.025, 0.34), Color(0.57, 0.56, 0.49))

func _add_floor_collider() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "GroundCollision"
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(94.0, 0.7, 94.0)
	shape_node.shape = shape
	floor_body.position = Vector3(0.0, -0.32, 0.0)
	floor_body.add_child(shape_node)
	add_child(floor_body)

func _build_buildings() -> void:
	_build_store(Vector3(-12.0, 0.0, -12.0), "MOONLIGHT MART", Color(0.16, 0.25, 0.29), teal_light)
	_build_store(Vector3(13.0, 0.0, 12.0), "CHAI CORNER", Color(0.35, 0.19, 0.12), warm_light)
	_build_store(Vector3(13.0, 0.0, -13.0), "NIGHT PHARMACY", Color(0.13, 0.26, 0.28), teal_light)
	_build_apartment(Vector3(-14.0, 0.0, 12.0), "RESIDENCE 17")
	_build_apartment(Vector3(21.0, 0.0, 23.0), "NORTH BLOCK")
	_build_apartment(Vector3(-23.0, 0.0, -22.0), "OLD HOUSE")
	_build_store(Vector3(-25.0, 0.0, 4.0), "LATE CAFE", Color(0.3, 0.17, 0.1), warm_light)

func _add_building_collision(parent: StaticBody3D, dimensions: Vector3, at: Vector3) -> void:
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	shape_node.position = at
	parent.add_child(shape_node)

func _build_store(at: Vector3, label: String, wall: Color, light_color: Color) -> void:
	var group := StaticBody3D.new()
	group.name = label.replace(" ", "")
	group.position = at
	_add_building_collision(group, Vector3(10.0, 3.8, 8.0), Vector3(0.0, 1.9, 0.0))
	add_child(group)
	_add_box_to(group, "Building", Vector3(0.0, 1.9, 0.0), Vector3(10.0, 3.8, 8.0), wall)
	_add_box_to(group, "SignPanel", Vector3(0.0, 3.0, 4.08), Vector3(5.4, 0.82, 0.16), Color(0.035, 0.065, 0.08), true)
	_add_box_to(group, "ShopGlass", Vector3(0.0, 1.25, 4.08), Vector3(4.6, 1.6, 0.12), Color(0.08, 0.22, 0.24), true)
	_add_box_to(group, "ShutterLeft", Vector3(-3.1, 1.3, 4.06), Vector3(1.35, 2.0, 0.18), Color(0.22, 0.24, 0.26))
	_add_box_to(group, "ShutterRight", Vector3(3.1, 1.3, 4.06), Vector3(1.35, 2.0, 0.18), Color(0.22, 0.24, 0.26))
	var glow := OmniLight3D.new()
	glow.position = Vector3(0.0, 2.8, 5.1)
	glow.light_color = light_color
	glow.light_energy = 1.15
	glow.omni_range = 8.0
	group.add_child(glow)
	var title := Label3D.new()
	title.text = label
	title.position = Vector3(0.0, 3.02, 4.2)
	title.pixel_size = 0.008
	title.font_size = 32
	title.modulate = Color(0.92, 0.83, 0.67)
	group.add_child(title)

func _build_apartment(at: Vector3, label: String) -> void:
	var group := StaticBody3D.new()
	group.position = at
	group.name = label.replace(" ", "")
	_add_building_collision(group, Vector3(11.0, 6.0, 9.0), Vector3(0.0, 3.0, 0.0))
	add_child(group)
	_add_box_to(group, "ApartmentBlock", Vector3(0.0, 3.0, 0.0), Vector3(11.0, 6.0, 9.0), Color(0.17, 0.19, 0.22))
	for row in range(2):
		for col in range(3):
			_add_box_to(group, "Window", Vector3(-3.4 + float(col) * 3.4, 2.1 + float(row) * 2.1, 4.58), Vector3(1.4, 1.0, 0.1), Color(0.08, 0.19, 0.22), true)
	_add_box_to(group, "Entry", Vector3(0.0, 1.1, 4.62), Vector3(1.6, 2.2, 0.22), Color(0.09, 0.1, 0.11))

func _build_street_props() -> void:
	for x in [-8.0, 8.0]:
		for z in [-27.0, 0.0, 27.0]:
			_add_streetlight(Vector3(x, 0.0, z))
	_add_chai_cart(Vector3(17.0, 0.0, 8.0))
	for i in range(9):
		var x := -27.0 + float(i) * 6.5
		_add_box("WetPuddle", Vector3(x, 0.055, 2.2), Vector3(1.8, 0.018, 0.65), Color(0.045, 0.13, 0.17, 0.72))
	_add_box("Drain", Vector3(7.05, 0.17, 0.0), Vector3(0.18, 0.06, 82.0), Color(0.035, 0.04, 0.05))

func _add_streetlight(at: Vector3) -> void:
	var pole_body := StaticBody3D.new()
	pole_body.name = "StreetlightCollision"
	pole_body.position = at
	var pole_collision := CollisionShape3D.new()
	var pole_shape := CylinderShape3D.new()
	pole_shape.radius = 0.16
	pole_shape.height = 5.1
	pole_collision.shape = pole_shape
	pole_collision.position.y = 2.55
	pole_body.add_child(pole_collision)
	add_child(pole_body)

	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.075
	pole_mesh.bottom_radius = 0.12
	pole_mesh.height = 5.1
	pole.mesh = pole_mesh
	pole.position = Vector3(0.0, 2.55, 0.0)
	pole.material_override = _mat(Color(0.075, 0.085, 0.095))
	pole_body.add_child(pole)

	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.15, 0.1, 0.13)
	arm.mesh = arm_mesh
	arm.position = Vector3(0.45, 4.95, 0.0)
	arm.material_override = pole.material_override
	pole_body.add_child(arm)

	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.9, 4.6, 0.0)
	lamp.light_color = warm_light
	lamp.light_energy = 1.55
	lamp.omni_range = 11.0
	pole_body.add_child(lamp)
	_add_box_to(pole_body, "LampHousing", Vector3(0.9, 4.58, 0.0), Vector3(0.42, 0.13, 0.28), warm_light, true)

func _add_chai_cart(at: Vector3) -> void:
	var cart := StaticBody3D.new()
	cart.name = "ChaiCartCollision"
	cart.position = at
	_add_building_collision(cart, Vector3(2.2, 1.25, 1.2), Vector3(0.0, 0.65, 0.0))
	_add_building_collision(cart, Vector3(2.5, 0.18, 1.6), Vector3(0.0, 1.45, 0.0))
	add_child(cart)
	_add_box_to(cart, "ChaiCartBody", Vector3(0.0, 0.65, 0.0), Vector3(2.2, 1.25, 1.2), Color(0.28, 0.15, 0.09), true)
	_add_box_to(cart, "ChaiCartCanopy", Vector3(0.0, 1.45, 0.0), Vector3(2.5, 0.18, 1.6), Color(0.58, 0.31, 0.12))
	_add_box_to(cart, "ChaiLamp", Vector3(0.0, 1.7, 0.0), Vector3(0.22, 0.16, 0.22), warm_light, true)

func _build_old_lane() -> void:
	_add_box("OldLaneRoad", Vector3(-19.0, -0.02, 24.0), Vector3(5.5, 0.13, 30.0), Color(0.035, 0.043, 0.05))
	old_lane_gate = StaticBody3D.new()
	old_lane_gate.name = "ClueLockedOldLaneGate"
	old_lane_gate.position = Vector3(-19.0, 0.0, 11.0)
	var barrier := MeshInstance3D.new()
	var barrier_mesh := BoxMesh.new()
	barrier_mesh.size = Vector3(5.2, 1.8, 0.34)
	barrier.mesh = barrier_mesh
	barrier.position.y = 0.9
	barrier.material_override = _mat(Color(0.28, 0.16, 0.11))
	old_lane_gate.add_child(barrier)
	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(5.2, 1.8, 0.34)
	collision.shape = collision_shape
	collision.position.y = 0.9
	old_lane_gate.add_child(collision)
	add_child(old_lane_gate)

func _build_traffic_and_people() -> void:
	for i in range(4):
		var x := -18.0 + float(i) * 11.0
		_add_parked_vehicle(Vector3(x, 0.0, -8.4), Color(0.08 + float(i) * 0.025, 0.13, 0.17))
	# Keep pedestrian placeholders on sidewalks, clear of the shop collision volumes.
	for pos in [Vector3(8.2, 0.0, -4.7), Vector3(-8.2, 0.0, 4.7), Vector3(8.2, 0.0, 21.5)]:
		_add_person(pos)

func _add_parked_vehicle(at: Vector3, body_color: Color) -> void:
	var vehicle := StaticBody3D.new()
	vehicle.name = "ParkedCarCollision"
	vehicle.position = at
	_add_building_collision(vehicle, Vector3(2.0, 1.0, 4.0), Vector3(0.0, 0.55, 0.0))
	add_child(vehicle)
	_add_box_to(vehicle, "ParkedCar", Vector3(0.0, 0.55, 0.0), Vector3(2.0, 1.0, 4.0), body_color, true)
	_add_box_to(vehicle, "CarGlass", Vector3(0.0, 1.05, 0.0), Vector3(1.55, 0.42, 2.2), Color(0.035, 0.08, 0.1), true)

func _add_person(at: Vector3) -> void:
	var pedestrian := StaticBody3D.new()
	pedestrian.name = "PedestrianCollision"
	pedestrian.position = at
	var shape_node := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.25
	shape.height = 1.85
	shape_node.shape = shape
	shape_node.position.y = 0.93
	pedestrian.add_child(shape_node)
	add_child(pedestrian)
	_add_box_to(pedestrian, "PedestrianBody", Vector3(0.0, 0.92, 0.0), Vector3(0.46, 1.0, 0.3), Color(0.14, 0.29, 0.3), true)
	_add_box_to(pedestrian, "PedestrianHead", Vector3(0.0, 1.62, 0.0), Vector3(0.36, 0.36, 0.36), Color(0.53, 0.34, 0.23))

func _build_rain() -> void:
	var rain := GPUParticles3D.new()
	rain.name = "NightRain"
	rain.amount = 170
	rain.lifetime = 1.6
	rain.position = Vector3(0.0, 12.0, 0.0)
	rain.visibility_aabb = AABB(Vector3(-42.0, -15.0, -42.0), Vector3(84.0, 30.0, 84.0))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.08, -1.0, 0.02)
	process.gravity = Vector3(0.0, -1.5, 0.0)
	process.initial_velocity_min = 13.0
	process.initial_velocity_max = 18.0
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(38.0, 1.0, 38.0)
	rain.process_material = process
	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.018, 0.5, 0.018)
	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_color = Color(0.48, 0.7, 0.82, 0.55)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mesh.material = rain_material
	rain.draw_pass_1 = rain_mesh
	rain.draw_passes = 1
	add_child(rain)

func _build_objective_marker() -> void:
	objective_marker = Node3D.new()
	objective_marker.name = "DeliveryObjective"
	add_child(objective_marker)
	var ring := MeshInstance3D.new()
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 0.9
	ring_mesh.bottom_radius = 0.9
	ring_mesh.height = 0.055
	ring.mesh = ring_mesh
	ring.position.y = 0.14
	ring.material_override = _mat(Color(0.96, 0.54, 0.18, 0.8), true)
	objective_marker.add_child(ring)
	var beam := MeshInstance3D.new()
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.07
	beam_mesh.bottom_radius = 0.07
	beam_mesh.height = 1.5
	beam.mesh = beam_mesh
	beam.position.y = 0.9
	beam.material_override = _mat(Color(0.14, 0.84, 0.72, 0.85), true)
	objective_marker.add_child(beam)
	objective_marker.visible = false

func set_objective(position: Vector3, is_pickup: bool) -> void:
	if objective_marker == null:
		return
	objective_marker.position = Vector3(position.x, 0.0, position.z)
	objective_marker.visible = true
	var beam := objective_marker.get_child(1) as MeshInstance3D
	beam.material_override = _mat(Color(0.18, 0.9, 0.62) if is_pickup else Color(1.0, 0.55, 0.18), true)

func clear_objective() -> void:
	if objective_marker != null:
		objective_marker.visible = false

func unlock_old_lane() -> void:
	if old_lane_gate != null:
		old_lane_gate.visible = false
		old_lane_gate.collision_layer = 0
		old_lane_gate.collision_mask = 0

func _add_box(node_name: String, at: Vector3, dimensions: Vector3, tint: Color, emissive: bool = false) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _mat(tint, emissive)
	add_child(instance)
	return instance

func _add_box_to(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, tint: Color, emissive: bool = false) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _mat(tint, emissive)
	parent.add_child(instance)

func _mat(tint: Color, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.9
	if tint.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emissive:
		mat.emission_enabled = true
		mat.emission = Color(tint.r, tint.g, tint.b)
		mat.emission_energy_multiplier = 0.35
	return mat
