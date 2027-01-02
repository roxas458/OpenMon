extends SceneTree

const BattleStageScene = preload("res://scenes/battle_stage.tscn")
const CreatureModelFactory = preload("res://scripts/world/creature_model_factory.gd")
const WorldBuilderScript = preload("res://scripts/world/world_builder.gd")
const SPECIES := [
	"creature.mossbit","creature.pebblit","creature.breezlet","creature.ripplet",
	"creature.cindercub","creature.thornling","creature.fernling","creature.flintmole",
	"creature.cloudpup","creature.bogbud","creature.cragora","creature.elderbloom",
	"creature.gloamroot","creature.lanternay","creature.mirehorn","creature.zephyroo"
]


func _initialize() -> void:
	_test_species_catalogue()
	_test_overworld_model_usage()
	_test_dedicated_battle_stage()
	print("OpenMon 0.8.0: creature catalogue and 3D battle stage smoke tests passed.")
	quit(0)


func _test_species_catalogue() -> void:
	var signatures: Dictionary = {}
	for species_id in SPECIES:
		var model: Node3D = CreatureModelFactory.create_model(species_id,["grove"])
		assert(model.get_node_or_null("Rig/BodyPivot") is Node3D,"%s needs a model rig." % species_id)
		var player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
		assert(player != null,"%s needs an AnimationPlayer." % species_id)
		for state in ["idle","walk","attack","hit","faint"]:
			assert(player.has_animation("creature/"+state),"%s needs %s animation." % [species_id,state])
		signatures[species_id] = (model.get_node("Rig/BodyPivot") as Node3D).get_child_count()
		CreatureModelFactory.play_model(model,"attack")
		model.free()
	assert(signatures.size() == SPECIES.size(),"All 16 species need catalogue entries.")
	assert(signatures["creature.elderbloom"] != signatures["creature.ripplet"],"Species silhouettes should not collapse into one generic shape.")


func _test_overworld_model_usage() -> void:
	var world = WorldBuilderScript.new()
	get_root().add_child(world)
	world.build_world([])
	world.set_companion({"instance_id":"test","species_id":"creature.bogbud","elements":["tide","grove"]})
	var companion := world.get_node_or_null("FollowingCompanion/CreatureModel")
	assert(companion is Node3D,"The overworld follower must use the shared species model.")
	assert(companion.get_node_or_null("AnimationPlayer") is AnimationPlayer,"The overworld follower needs its animation rig.")
	world.update_companion(Vector3(9.2,0,7.3),Basis.IDENTITY,0.16)
	world.spawn_encounter_creature({"id":"creature.mirehorn","elements":["stone","tide"]},Vector3(10,0,7))
	assert(world.get_node_or_null("WildCreature/CreatureModel") is Node3D,"Wild encounters must use species-specific models.")
	world.queue_free()


func _test_dedicated_battle_stage() -> void:
	var stage := BattleStageScene.instantiate() as Node3D
	get_root().add_child(stage)
	var player := {"species_id":"creature.mossbit","elements":["grove"],"level":5}
	var wild := {"species_id":"creature.cindercub","elements":["ember"],"level":4}
	stage.present(player,wild)
	assert(stage.get_node_or_null("Arena/PlayerCombatant") is Node3D,"Player combatant should be placed in the arena.")
	assert(stage.get_node_or_null("Arena/WildCombatant") is Node3D,"Wild combatant should be placed in the arena.")
	stage.play_action({"actor":"player","hit":true})
	var player_animation := (stage.get_node("Arena/PlayerCombatant/AnimationPlayer") as AnimationPlayer)
	assert(str(player_animation.current_animation) == "creature/attack","Battle attacks should trigger the shared attack animation.")
	var wild_animation := (stage.get_node("Arena/WildCombatant/AnimationPlayer") as AnimationPlayer)
	assert(str(wild_animation.current_animation) == "creature/hit","Battle hits should trigger the defender reaction.")
	stage.sync_combatants({"species_id":"creature.bogbud","elements":["tide"],"level":5},wild)
	assert(stage.get_node_or_null("Arena/PlayerCombatant") is Node3D,"Switching creatures must update the 3D stage.")
	stage.clear_stage()
	assert(not stage.visible,"The battle stage should hide after cleanup.")
	stage.queue_free()
