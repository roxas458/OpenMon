extends Node3D

## Procedural low-poly 3D world for OpenMon. Geometry is generated at runtime,
## keeping the project self-contained and friendly to desktop/mobile hardware.

const CreatureModelFactory = preload("res://scripts/world/creature_model_factory.gd")

const WORLD_WIDTH: float = 5200.0
const WORLD_DEPTH: float = 1500.0
const CAMPKEEPER := Vector2(920.0, 750.0)
const FENKEEPER := Vector2(4590.0, 770.0)
const BEACONS := [
	{"id":"westroot","position":Vector2(560.0,480.0)},
	{"id":"stillwater","position":Vector2(1740.0,1120.0)},
	{"id":"fernlight","position":Vector2(3200.0,410.0)}
]

var _beacon_nodes: Dictionary = {}
var _encounter_root: Node3D
var _companion_root: Node3D
var _companion_instance_id: String = ""
var _companion_phase: float = 0.0
var _companion_was_moving: bool = false
var _materials: Dictionary = {}


func build_world(discovered_beacons: Array = []) -> void:
	_create_material_library()
	_create_environment()
	_create_ground()
	_create_paths()
	_create_forest()
	_create_moonfen()
	_create_water_features()
	_create_ground_details()
	_create_mushroom_clusters()
	_create_field_station()
	_create_fenkeeper_station()
	_create_beacons(discovered_beacons)
	_create_region_arch()
	_create_boundaries()


func set_discovered_beacons(discovered_ids: Array) -> void:
	for beacon_id in _beacon_nodes:
		var discovered: bool = discovered_ids.has(str(beacon_id))
		var glow: MeshInstance3D = _beacon_nodes[beacon_id]
		var mat := glow.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = Color("#f1cf82") if discovered else Color("#9de8d0")
			mat.emission = mat.albedo_color
		var light_node: OmniLight3D = glow.get_meta("beacon_light")
		light_node.light_color = Color("#f2cc83") if discovered else Color("#9de8d0")


func set_companion(creature: Dictionary) -> void:
	var instance_id: String = str(creature.get("instance_id", ""))
	if instance_id.is_empty():
		if is_instance_valid(_companion_root):
			_companion_root.queue_free()
		_companion_root = null
		_companion_instance_id = ""
		return
	if instance_id == _companion_instance_id and is_instance_valid(_companion_root):
		return
	if is_instance_valid(_companion_root):
		_companion_root.queue_free()
	_companion_root = Node3D.new()
	_companion_root.name = "FollowingCompanion"
	add_child(_companion_root)
	_companion_instance_id = instance_id
	_companion_was_moving = false
	var creature_model := CreatureModelFactory.create_model(str(creature.get("species_id","")),creature.get("elements",[]))
	creature_model.name = "CreatureModel"
	creature_model.scale = Vector3.ONE*0.62
	_companion_root.add_child(creature_model)
	CreatureModelFactory.play_model(creature_model,"idle")


func update_companion(player_position: Vector3, player_basis: Basis, delta: float) -> void:
	if not is_instance_valid(_companion_root):
		return
	_companion_phase += delta * 3.4
	var target: Vector3 = player_position + player_basis * Vector3(0.0,0.0,-1.35)
	target.y = 0.0
	var previous_position := _companion_root.global_position
	_companion_root.global_position = _companion_root.global_position.lerp(target,clampf(delta*5.0,0.0,1.0))
	_companion_root.position.y = absf(sin(_companion_phase))*0.10
	_companion_root.global_rotation.y = atan2(player_basis.z.x,player_basis.z.z)
	var is_moving := previous_position.distance_to(_companion_root.global_position)>0.012
	if is_moving != _companion_was_moving:
		var model := _companion_root.get_node_or_null("CreatureModel") as Node3D
		CreatureModelFactory.play_model(model,"walk" if is_moving else "idle")
		_companion_was_moving = is_moving


func set_companion_visible(visible: bool) -> void:
	if is_instance_valid(_companion_root):
		_companion_root.visible = visible


func spawn_encounter_creature(species: Dictionary, world_position: Vector3) -> void:
	clear_encounter_creature()
	_encounter_root = Node3D.new()
	_encounter_root.name = "WildCreature"
	_encounter_root.position = world_position
	add_child(_encounter_root)
	var creature_model := CreatureModelFactory.create_model(str(species.get("id","")),species.get("elements",[]))
	creature_model.name = "CreatureModel"
	creature_model.scale = Vector3.ONE*1.08
	_encounter_root.add_child(creature_model)
	CreatureModelFactory.play_model(creature_model,"idle")


func clear_encounter_creature() -> void:
	if is_instance_valid(_encounter_root):
		_encounter_root.queue_free()
	_encounter_root = null


func _create_ground_details() -> void:
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.035, 0.34, 0.045)
	var grass_material := StandardMaterial3D.new()
	grass_material.vertex_color_use_as_albedo = true
	grass_material.roughness = 0.95
	var grass_multi := MultiMesh.new()
	grass_multi.transform_format = MultiMesh.TRANSFORM_3D
	grass_multi.use_colors = true
	grass_multi.mesh = blade_mesh
	grass_multi.instance_count = 360
	for index in range(grass_multi.instance_count):
		var x := 0.35 + float((index * 79) % 5120) * 0.01
		var z := 0.30 + float((index * 113) % 1450) * 0.01
		var height := 0.65 + float(index % 5) * 0.12
		var angle := float((index * 17) % 360) * PI / 180.0
		var basis := Basis(Vector3.UP, angle).scaled(Vector3(1.0, height, 1.0))
		grass_multi.set_instance_transform(index, Transform3D(basis, Vector3(x, 0.16 * height, z)))
		grass_multi.set_instance_color(index, Color("#49754a").lerp(Color("#91aa61"), float(index % 7) / 7.0))
	var grass_instance := MultiMeshInstance3D.new()
	grass_instance.name = "GroundGrass"
	grass_instance.multimesh = grass_multi
	grass_instance.material_override = grass_material
	add_child(grass_instance)

	var flower_mesh := SphereMesh.new()
	flower_mesh.radius = 0.075
	flower_mesh.height = 0.15
	var flower_material := StandardMaterial3D.new()
	flower_material.vertex_color_use_as_albedo = true
	flower_material.roughness = 0.7
	var flower_multi := MultiMesh.new()
	flower_multi.transform_format = MultiMesh.TRANSFORM_3D
	flower_multi.use_colors = true
	flower_multi.mesh = flower_mesh
	flower_multi.instance_count = 92
	var flower_colors := [Color("#e7d99a"), Color("#d6a5a0"), Color("#b7c8a0"), Color("#e6e3c6")]
	for index in range(flower_multi.instance_count):
		var x := 0.55 + float((index * 149) % 5100) * 0.01
		var z := 0.45 + float((index * 83) % 1440) * 0.01
		var scale_value := 0.65 + float(index % 4) * 0.12
		flower_multi.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale_value), Vector3(x, 0.16, z)))
		flower_multi.set_instance_color(index, flower_colors[index % flower_colors.size()])
	var flower_instance := MultiMeshInstance3D.new()
	flower_instance.name = "WildFlowers"
	flower_instance.multimesh = flower_multi
	flower_instance.material_override = flower_material
	add_child(flower_instance)

	for index in range(24):
		var x := 2.0 + float((index * 211) % 4950) * 0.01
		var z := 0.7 + float((index * 157) % 1330) * 0.01
		var at := Vector3(x, 0.11, z)
		var pebble_color := Color("#6d786c") if index % 2 == 0 else Color("#8d907b")
		_add_sphere(self, 0.16 + float(index % 3) * 0.035, _material(pebble_color), at, Vector3(1.5, 0.72, 1.0))
		_add_sphere(self, 0.09, _material(pebble_color.lightened(0.16)), at + Vector3(0.20, 0.08, 0.12), Vector3(1.2,0.8,1.0))


func _create_mushroom_clusters() -> void:
	for cluster_index in range(18):
		var center := Vector2(
			1.2 + float((cluster_index * 283) % 4950) * 0.01,
			0.8 + float((cluster_index * 197) % 1330) * 0.01
		)
		for mushroom_index in range(3):
			var angle := float(mushroom_index) * TAU / 3.0 + float(cluster_index) * 0.43
			var radius := 0.16 + float(mushroom_index % 2) * 0.11
			var height := 0.22 + float((cluster_index + mushroom_index) % 3) * 0.05
			var point := Vector3(center.x + cos(angle) * radius, 0.0, center.y + sin(angle) * radius)
			var stem_material := _material(Color("#d8caa4"))
			var cap_color := Color("#a65c4e") if cluster_index % 3 == 0 else (Color("#c6a96c") if cluster_index % 3 == 1 else Color("#7d9d77"))
			_add_cylinder(self, 0.045, height, stem_material, point + Vector3(0.0,height*0.5,0.0))
			_add_sphere(self, 0.12, _material(cap_color), point + Vector3(0.0,height,0.0), Vector3(1.0,0.55,1.0))
			if cluster_index % 4 == 0:
				_add_sphere(self, 0.035, _material(Color("#c5e7a3"),0.45,0.0,true), point + Vector3(0.0,height+0.07,0.0))

func _create_material_library() -> void:
	_materials = {
		"forest": _material(Color("#36543a")),
		"forest_light": _material(Color("#4b7048")),
		"forest_dark": _material(Color("#203b31")),
		"marsh": _material(Color("#294846")),
		"marsh_light": _material(Color("#456b5e")),
		"bark": _material(Color("#76563a")),
		"bark_light": _material(Color("#9a7951")),
		"path": _material(Color("#ad956a")),
		"path_edge": _material(Color("#67543b")),
		"water": _material(Color("#367d88"), 0.24, 0.12),
		"water_light": _material(Color("#6bb4b2"), 0.3, 0.08),
		"stone": _material(Color("#737f70")),
		"stone_light": _material(Color("#a8b19a")),
		"wood": _material(Color("#886644")),
		"wood_light": _material(Color("#c09a65")),
		"roof": _material(Color("#3a5b4b")),
		"leaf": _material(Color("#91ae70")),
		"cloth": _material(Color("#bc8752")),
		"teal": _material(Color("#47796f"))
	}


func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#425e65")
	sky_material.sky_horizon_color = Color("#d1bea0")
	sky_material.ground_bottom_color = Color("#27372e")
	sky_material.ground_horizon_color = Color("#8c9b7a")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a3b8a6")
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("#9ba99a")
	environment.fog_density = 0.0018
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sunlight.light_color = Color("#ffe4bd")
	sunlight.light_energy = 1.05
	sunlight.shadow_enabled = true
	sunlight.directional_shadow_max_distance = 90.0
	add_child(sunlight)


func _create_ground() -> void:
	var ground := PlaneMesh.new()
	ground.size = Vector2(WORLD_WIDTH * 0.01, WORLD_DEPTH * 0.01)
	_add_mesh(self, ground, _materials["forest"], Vector3(WORLD_WIDTH * 0.005, -0.04, WORLD_DEPTH * 0.005))

	var marsh := PlaneMesh.new()
	marsh.size = Vector2(13.4, WORLD_DEPTH * 0.01)
	_add_mesh(self, marsh, _materials["marsh"], Vector3(45.3, -0.015, WORLD_DEPTH * 0.005))

	var floor_body := StaticBody3D.new()
	floor_body.name = "WorldFloor"
	var floor_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(WORLD_WIDTH * 0.01, 0.5, WORLD_DEPTH * 0.01)
	floor_shape.shape = box_shape
	floor_body.position = Vector3(WORLD_WIDTH * 0.005, -0.25, WORLD_DEPTH * 0.005)
	floor_body.add_child(floor_shape)
	add_child(floor_body)


func _create_paths() -> void:
	var points := [
		Vector2(-20.0, 922.0), Vector2(420.0, 862.0), Vector2(760.0, 902.0),
		Vector2(1120.0, 762.0), Vector2(1510.0, 792.0), Vector2(1900.0, 622.0),
		Vector2(2200.0, 592.0), Vector2(2460.0, 692.0), Vector2(2810.0, 612.0),
		Vector2(3180.0, 762.0), Vector2(3500.0, 692.0), Vector2(3820.0, 722.0),
		Vector2(4050.0, 760.0), Vector2(4350.0, 690.0), Vector2(4700.0, 820.0), Vector2(5140.0, 760.0)
	]
	for index in range(points.size() - 1):
		var start: Vector2 = points[index]
		var finish: Vector2 = points[index + 1]
		var delta: Vector2 = finish - start
		var segment := BoxMesh.new()
		segment.size = Vector3(1.16, 0.13, delta.length() * 0.01)
		var instance := _add_mesh(self, segment, _materials["path"], Vector3((start.x + finish.x) * 0.005, 0.045, (start.y + finish.y) * 0.005))
		instance.rotation.y = atan2(delta.x, delta.y)
		var edge := BoxMesh.new()
		edge.size = Vector3(1.32, 0.08, delta.length() * 0.01 + 0.018)
		var edge_instance := _add_mesh(self, edge, _materials["path_edge"], Vector3((start.x + finish.x) * 0.005, 0.005, (start.y + finish.y) * 0.005))
		edge_instance.rotation.y = atan2(delta.x, delta.y)


func _create_forest() -> void:
	for row in range(5):
		for column in range(9):
			var position := Vector2(110.0 + column * 245.0 + (row % 2) * 55.0, 90.0 + row * 300.0)
			if position.distance_to(Vector2(1740.0, 1120.0)) < 265.0 or position.distance_to(Vector2(920.0, 730.0)) < 250.0:
				continue
			_create_tree(position, 0.82 + float((row + column) % 3) * 0.12, (row + column) % 4, false)
	for row in range(5):
		for column in range(7):
			var position := Vector2(2320.0 + column * 225.0 + (row % 2) * 50.0, 100.0 + row * 290.0)
			if position.distance_to(Vector2(2950.0, 1150.0)) < 252.0:
				continue
			_create_tree(position, 0.95 + float((row + column) % 3) * 0.13, (row + column + 1) % 4, false)


func _create_moonfen() -> void:
	for index in range(12):
		var position := Vector2(3950.0 + float((index * 151) % 1190), 110.0 + float((index * 197) % 1220))
		if position.distance_to(Vector2(4200.0, 390.0)) < 188.0 or position.distance_to(Vector2(4870.0, 1115.0)) < 220.0:
			continue
		_create_tree(position, 0.8 + float(index % 3) * 0.12, index % 4, true)

	var reed_mesh := BoxMesh.new()
	reed_mesh.size = Vector3(0.055, 0.85, 0.055)
	var reeds := MultiMesh.new()
	reeds.transform_format = MultiMesh.TRANSFORM_3D
	reeds.mesh = reed_mesh
	reeds.instance_count = 150
	for index in range(reeds.instance_count):
		var x: float = 3890.0 + float((index * 113) % 1290)
		var z: float = 35.0 + float((index * 181) % 1420)
		var angle: float = float(index % 7 - 3) * 0.08
		reeds.set_instance_transform(index, Transform3D(Basis(Vector3.UP, angle), Vector3(x * 0.01, 0.42, z * 0.01)))
	var reed_instance := MultiMeshInstance3D.new()
	reed_instance.multimesh = reeds
	reed_instance.material_override = _materials["leaf"]
	add_child(reed_instance)

	for index in range(17):
		var x: float = (3890.0 + float(index) * 76.0) * 0.01
		var z: float = (744.0 + sin(float(index) * 0.42) * 22.0) * 0.01
		_add_box(self, Vector3(0.95, 0.17, 1.25), _materials["wood"], Vector3(x, 0.12, z))
		_add_box(self, Vector3(0.95, 0.04, 0.12), _materials["wood_light"], Vector3(x, 0.23, z - 0.46))


func _create_tree(position: Vector2, tree_scale: float, variant: int, willow: bool) -> void:
	var xform := Vector3(position.x * 0.01, 0.0, position.y * 0.01)
	var trunk_height: float = (2.5 if willow else 3.1) * tree_scale
	_add_cylinder(self, 0.24 * tree_scale, trunk_height, _materials["bark"], xform + Vector3(0.0, trunk_height * 0.5, 0.0))
	if willow:
		for branch in range(5):
			var offset: float = float(branch - 2) * 0.3 * tree_scale
			_add_cylinder(self, 0.055 * tree_scale, 1.7 * tree_scale, _materials["leaf"], xform + Vector3(offset, trunk_height + 0.3 * tree_scale, 0.0))
		_add_sphere(self, 1.2 * tree_scale, _materials["marsh_light"], xform + Vector3(-0.1, trunk_height + 0.75 * tree_scale, 0.0), Vector3(1.25, 0.65, 1.05))
	else:
		var leaf_mat: Material = _materials["forest_light"] if variant % 2 == 0 else _materials["forest_dark"]
		_add_sphere(self, 1.55 * tree_scale, _materials["forest_dark"], xform + Vector3(0.0, trunk_height + 0.35 * tree_scale, 0.0))
		_add_sphere(self, 1.2 * tree_scale, leaf_mat, xform + Vector3(-0.8 * tree_scale, trunk_height + 0.65 * tree_scale, 0.1))
		_add_sphere(self, 1.1 * tree_scale, leaf_mat, xform + Vector3(0.75 * tree_scale, trunk_height + 0.55 * tree_scale, -0.1))
		_add_sphere(self, 0.75 * tree_scale, _materials["leaf"], xform + Vector3(0.0, trunk_height + 1.15 * tree_scale, 0.0))


func _create_water_features() -> void:
	_create_pond(Vector2(1740.0, 1120.0), 1.65, _materials["water"])
	_create_pond(Vector2(2950.0, 1150.0), 1.9, _materials["water"])
	_create_pond(Vector2(4200.0, 390.0), 1.5, _materials["water_light"])
	_create_pond(Vector2(4870.0, 1115.0), 1.8, _materials["water"])
	_create_pond(Vector2(4460.0, 1260.0), 0.9, _materials["water_light"])


func _create_pond(center: Vector2, radius: float, material: Material) -> void:
	_add_cylinder(self, radius + 0.12, 0.28, _materials["stone"], Vector3(center.x * 0.01, -0.10, center.y * 0.01))
	_add_cylinder(self, radius, 0.20, material, Vector3(center.x * 0.01, 0.015, center.y * 0.01))
	for index in range(4):
		var angle: float = float(index) * TAU / 4.0
		var pad := CylinderMesh.new()
		pad.top_radius = 0.9
		pad.bottom_radius = 1.0
		pad.height = 0.05
		_add_mesh(self, pad, _materials["leaf"], Vector3((center.x + cos(angle) * radius * 38.0) * 0.01, 0.14, (center.y + sin(angle) * radius * 38.0) * 0.01))


func _create_field_station() -> void:
	_add_box(self, Vector3(3.2, 2.4, 2.1), _materials["wood"], Vector3(9.2, 1.2, 6.0))
	_add_box(self, Vector3(3.5, 0.34, 2.4), _materials["roof"], Vector3(9.2, 2.55, 6.0))
	_add_box(self, Vector3(0.52, 1.45, 0.12), _materials["bark"], Vector3(9.2, 0.73, 6.22))
	_add_box(self, Vector3(0.56, 0.12, 0.10), _materials["wood_light"], Vector3(9.2, 1.2, 6.24))
	_create_npc(_map_point(CAMPKEEPER), _materials["cloth"], _materials["bark_light"])


func _create_fenkeeper_station() -> void:
	_add_box(self, Vector3(2.4, 2.0, 1.7), _materials["wood"], _map_point(FENKEEPER) + Vector3(0.0, 1.0, 0.0))
	_add_box(self, Vector3(2.65, 0.32, 1.95), _materials["marsh_light"], _map_point(FENKEEPER) + Vector3(0.0, 2.08, 0.0))
	_add_box(self, Vector3(0.5, 1.4, 0.12), _materials["bark"], _map_point(FENKEEPER) + Vector3(0.0, 0.7, 0.85))
	_add_sphere(self, 0.19, _material(Color("#e9cb83"), 0.4, 0.0, true), _map_point(FENKEEPER) + Vector3(0.0, 2.5, 0.95))
	_create_npc(_map_point(FENKEEPER + Vector2(0.0, 150.0)), _materials["teal"], _materials["bark_light"])
	var lantern := OmniLight3D.new()
	lantern.position = _map_point(FENKEEPER) + Vector3(0.0, 2.5, 0.95)
	lantern.light_color = Color("#f1c97e")
	lantern.light_energy = 1.6
	lantern.omni_range = 12.0
	add_child(lantern)


func _create_npc(at: Vector3, clothing: Material, hair: Material) -> void:
	_add_capsule(self, 0.34, 1.05, clothing, at + Vector3(0.0, 0.78, 0.0))
	_add_sphere(self, 0.28, _material(Color("#e5b58d")), at + Vector3(0.0, 1.52, 0.0))
	_add_sphere(self, 0.29, hair, at + Vector3(0.0, 1.67, -0.025), Vector3(1.0, 0.45, 0.95))
	_add_box(self, Vector3(0.75, 0.08, 0.2), _materials["wood_light"], at + Vector3(0.0, 1.15, 0.30))


func _create_beacons(discovered_ids: Array) -> void:
	for beacon in BEACONS:
		var position: Vector2 = beacon["position"]
		var beacon_id: String = str(beacon["id"])
		var at := _map_point(position)
		_add_cylinder(self, 1.4, 0.45, _materials["stone"], at + Vector3(0.0, 0.22, 0.0))
		_add_cylinder(self, 0.72, 2.7, _materials["stone_light"], at + Vector3(0.0, 1.75, 0.0))
		_add_box(self, Vector3(1.8, 0.22, 1.8), _materials["wood_light"], at + Vector3(0.0, 3.05, 0.0))
		var crystal := _add_sphere(self, 0.48, _material(Color("#9de8d0"), 0.2, 0.0, true), at + Vector3(0.0, 3.85, 0.0), Vector3(0.75, 1.5, 0.75))
		var light_node := OmniLight3D.new()
		light_node.position = at + Vector3(0.0, 3.9, 0.0)
		light_node.light_color = Color("#f2cc83") if discovered_ids.has(beacon_id) else Color("#9de8d0")
		light_node.light_energy = 1.3
		light_node.omni_range = 9.0
		add_child(light_node)
		crystal.set_meta("beacon_light", light_node)
		_beacon_nodes[beacon_id] = crystal
	set_discovered_beacons(discovered_ids)


func _create_region_arch() -> void:
	for side in [-1.0, 1.0]:
		_add_box(self, Vector3(0.9, 5.2, 0.9), _materials["wood_light"], Vector3(39.0, 2.6, 7.5 + side * 0.04))
	_add_box(self, Vector3(1.1, 0.8, 9.0), _materials["wood"], Vector3(39.0, 5.0, 7.5))
	_add_sphere(self, 0.55, _material(Color("#9de8d0"), 0.2, 0.0, true), Vector3(39.0, 5.9, 7.5))


func _create_boundaries() -> void:
	for x in [0.2, 51.8]:
		_add_box(self, Vector3(0.25, 0.9, 15.0), _materials["forest_dark"], Vector3(x, 0.45, 7.5))
	for z in [0.2, 14.8]:
		_add_box(self, Vector3(52.0, 0.9, 0.25), _materials["forest_dark"], Vector3(26.0, 0.45, z))


func _map_point(point: Vector2) -> Vector3:
	return Vector3(point.x * 0.01, 0.0, point.y * 0.01)


func _add_box(parent: Node3D, dimensions: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return _add_mesh(parent, mesh, material, at)


func _add_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return _add_mesh(parent, mesh, material, at)


func _add_capsule(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _add_mesh(parent, mesh, material, at)


func _add_sphere(parent: Node3D, radius: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := _add_mesh(parent, mesh, material, at)
	instance.scale = scale_value
	return instance


func _add_mesh(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _material(color: Color, roughness: float = 0.82, metallic: float = 0.0, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if emissive:
		material.emission_enabled = true
		material.emission = color
	return material


func _element_color(element: String) -> Color:
	match element:
		"stone":
			return Color("#a4aca0")
		"wind":
			return Color("#8dbdd0")
		"tide":
			return Color("#65b8c2")
		"ember":
			return Color("#e88b57")
		_:
			return Color("#72ae72")
