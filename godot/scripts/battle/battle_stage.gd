extends Node3D

const CreatureModelFactory = preload("res://scripts/world/creature_model_factory.gd")

var _player_model: Node3D
var _wild_model: Node3D
var _player_species_id := ""
var _wild_species_id := ""
var _arena_root: Node3D


func _ready() -> void:
	_create_environment()
	_create_arena()


func present(player_creature: Dictionary, wild_creature: Dictionary) -> void:
	visible = true
	sync_combatants(player_creature, wild_creature)
	CreatureModelFactory.play_model(_player_model, "idle")
	CreatureModelFactory.play_model(_wild_model, "idle")


func sync_combatants(player_creature: Dictionary, wild_creature: Dictionary) -> void:
	var player_id := str(player_creature.get("species_id", ""))
	var wild_id := str(wild_creature.get("species_id", ""))
	if not is_instance_valid(_player_model) or player_id != _player_species_id:
		_remove_model(_player_model)
		_player_model = _create_combatant(player_creature, "PlayerCombatant", Vector3(-2.0,0.04,0.78), PI*0.34, 1.22)
		_player_species_id = player_id
	if not is_instance_valid(_wild_model) or wild_id != _wild_species_id:
		_remove_model(_wild_model)
		_wild_model = _create_combatant(wild_creature, "WildCombatant", Vector3(2.0,0.04,-0.48), -PI*0.66, 1.18)
		_wild_species_id = wild_id


func play_action(action: Dictionary) -> void:
	if action.is_empty():
		return
	var wild_is_attacking := str(action.get("actor","")) == "wild"
	var attacker: Node3D = _wild_model if wild_is_attacking else _player_model
	var defender: Node3D = _player_model if wild_is_attacking else _wild_model
	CreatureModelFactory.play_model(attacker, "attack")
	if bool(action.get("hit",false)):
		CreatureModelFactory.play_model(defender, "faint" if bool(action.get("fainted",false)) else "hit")
		_spawn_impact(defender)
	else:
		_spawn_miss_spark(attacker)


func clear_stage() -> void:
	_remove_model(_player_model)
	_remove_model(_wild_model)
	_player_model = null
	_wild_model = null
	_player_species_id = ""
	_wild_species_id = ""
	visible = false


func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#152a2a")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a9c7ae")
	environment.ambient_light_energy = 0.95
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("#60796a")
	environment.fog_density = 0.018
	world_environment.environment = environment
	add_child(world_environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42,-26,0)
	key_light.light_color = Color("#ffe4bb")
	key_light.light_energy = 1.35
	key_light.shadow_enabled = true
	add_child(key_light)
	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-18,150,0)
	rim_light.light_color = Color("#79c8bd")
	rim_light.light_energy = 0.75
	add_child(rim_light)
	var camera := Camera3D.new()
	camera.name = "BattleCamera"
	camera.position = Vector3(0,5.5,11.6)
	camera.fov = 48.0
	add_child(camera)
	camera.look_at(Vector3(0,0.75,0),Vector3.UP)
	camera.current = true


func _create_arena() -> void:
	_arena_root = Node3D.new()
	_arena_root.name = "Arena"
	add_child(_arena_root)
	_add_cylinder(_arena_root,5.5,0.55,_material(Color("#263c39")),Vector3(0,-0.30,0))
	_add_cylinder(_arena_root,5.05,0.30,_material(Color("#6d806e")),Vector3(0,-0.02,0))
	_add_cylinder(_arena_root,4.65,0.12,_material(Color("#b1a27d")),Vector3(0,0.13,0))
	_add_cylinder(_arena_root,4.25,0.035,_material(Color("#637b61")),Vector3(0,0.21,0))
	_add_cylinder(_arena_root,3.15,0.025,_material(Color("#8d9b77")),Vector3(0,0.235,0))
	_add_cylinder(_arena_root,2.65,0.018,_material(Color("#c2b58d")),Vector3(0,0.255,0))
	for index in range(12):
		var angle := TAU*float(index)/12.0
		var point := Vector3(cos(angle)*4.72,0.28,sin(angle)*4.72)
		_add_box(_arena_root,Vector3(0.22,0.08,0.62),_material(Color("#d4c49b")),point).rotation.y = -angle
	for index in range(8):
		var angle := TAU*float(index)/8.0
		var point := Vector3(cos(angle)*5.35,0.4,sin(angle)*5.35)
		_add_cylinder(_arena_root,0.12,1.25,_material(Color("#5b7566")),point+Vector3(0,0.62,0))
		_add_sphere(_arena_root,0.20,_material(Color("#a6dfb4"),true),point+Vector3(0,1.35,0))
		var glow := OmniLight3D.new()
		glow.position = point+Vector3(0,1.5,0)
		glow.light_color = Color("#91d8b4")
		glow.light_energy = 0.55
		glow.omni_range = 4.0
		_arena_root.add_child(glow)
	for index in range(14):
		var angle := TAU*float(index)/14.0
		var at := Vector3(cos(angle)*7.1,0,sin(angle)*7.1)
		_add_cylinder(_arena_root,0.14,1.8+float(index%3)*0.25,_material(Color("#4b6250")),at+Vector3(0,0.9,0))
		_add_cone(_arena_root,0.85+float(index%2)*0.18,1.65,_material(Color("#2d5141")),at+Vector3(0,2.1,0))
	_add_box(_arena_root,Vector3(12,0.08,0.45),_material(Color("#30483e")),Vector3(0,0.12,-7.7))
	_add_box(_arena_root,Vector3(0.45,0.08,12),_material(Color("#30483e")),Vector3(-7.7,0.12,0))


func _create_combatant(creature: Dictionary, node_name: String, at: Vector3, yaw: float, model_scale: float) -> Node3D:
	var model := CreatureModelFactory.create_model(str(creature.get("species_id","")),creature.get("elements",[]))
	model.name = node_name
	model.position = at
	model.rotation.y = yaw
	model.scale = Vector3.ONE*model_scale
	_arena_root.add_child(model)
	CreatureModelFactory.play_model(model,"idle")
	return model


func _remove_model(model: Node3D) -> void:
	if is_instance_valid(model):
		var parent := model.get_parent()
		if parent != null:
			parent.remove_child(model)
		model.queue_free()


func _spawn_impact(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	var flash := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.20
	mesh.height = 0.40
	flash.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#fff1b5")
	material.albedo_color.a = 0.72
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = Color("#fff1b5")
	flash.material_override = material
	flash.position = Vector3(0,0.75,0.24)
	flash.scale = Vector3.ONE*0.45
	target.add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash,"scale",Vector3.ONE*1.8,0.24).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(flash.queue_free)


func _spawn_miss_spark(attacker: Node3D) -> void:
	if not is_instance_valid(attacker):
		return
	var spark := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.09
	mesh.height = 0.18
	spark.mesh = mesh
	spark.material_override = _material(Color("#d7e9bc"),true)
	spark.position = Vector3(0,1.35,0.72)
	attacker.add_child(spark)
	var tween := create_tween()
	tween.tween_property(spark,"position",Vector3(0,1.75,1.05),0.22)
	tween.tween_callback(spark.queue_free)


func _add_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _add_cone(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.01
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _add_box(parent: Node3D, dimensions: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _add_sphere(parent: Node3D, radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.76
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.6
	return material
