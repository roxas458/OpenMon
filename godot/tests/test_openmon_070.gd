extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const PlayerScene = preload("res://scenes/player.tscn")
const WorldBuilderScript = preload("res://scripts/world/world_builder.gd")


func _initialize() -> void:
	_test_3d_scene_structure()
	_test_world_generation_and_creature_models()
	print("OpenMon 0.7.0: all 3D smoke tests passed.")
	quit(0)


func _test_3d_scene_structure() -> void:
	var main_instance: Node = MainScene.instantiate()
	assert(main_instance is Node3D, "Main scene must be a Node3D.")
	var player_instance: Node = main_instance.get_node("Player")
	assert(player_instance is CharacterBody3D, "Player scene must use CharacterBody3D.")
	assert(PlayerScene.instantiate() is CharacterBody3D, "Player packed scene must be 3D.")
	main_instance.free()


func _test_world_generation_and_creature_models() -> void:
	var world = WorldBuilderScript.new()
	get_root().add_child(world)
	world.build_world([])
	assert(world.get_node_or_null("WorldFloor") is StaticBody3D, "3D world needs a collidable floor.")
	world.set_companion({"instance_id":"test_companion","elements":["grove"]})
	assert(world.get_node_or_null("FollowingCompanion") is Node3D, "A 3D follower should be created.")
	world.update_companion(Vector3(9.2, 0.0, 7.3), Basis.IDENTITY, 0.16)
	world.set_companion_visible(false)
	world.spawn_encounter_creature({"elements":["tide"]}, Vector3(10.0, 0.0, 7.0))
	assert(world.get_node_or_null("WildCreature") is Node3D, "Wild encounters should create a 3D model.")
	world.clear_encounter_creature()
	world.queue_free()
