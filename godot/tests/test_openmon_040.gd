extends SceneTree

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")
const EvolutionServiceScript = preload("res://scripts/domain/creatures/evolution_service.gd")
const QuestServiceScript = preload("res://scripts/domain/progression/quest_service.gd")
const SaveServiceScript = preload("res://scripts/infrastructure/save_service.gd")


func _initialize() -> void:
	var repository = DataRepositoryScript.new()
	var loaded: Dictionary = repository.load_all()
	assert(loaded.get("ok", false), "0.4.0 content should load: %s" % str(loaded.get("errors", [])))
	assert(repository.creatures.size() >= 12)
	assert(repository.moves.size() >= 11)
	assert(repository.quests.has("quest.new_form"))
	_test_starter_candidates(repository)
	_test_evolution(repository)
	_test_level_up_then_evolution(repository)
	_test_evolution_quest(repository)
	_test_v2_save_compatibility()
	print("OpenMon 0.4.0: all headless tests passed.")
	quit(0)


func _test_starter_candidates(repository) -> void:
	for species_id in ["creature.mossbit", "creature.pebblit", "creature.breezlet"]:
		var species: Dictionary = repository.get_creature(species_id)
		assert(species.get("tags", []).has("starter_candidate"), "%s must be a starter option." % species_id)


func _test_evolution(repository) -> void:
	var source: Dictionary = repository.get_creature("creature.mossbit")
	var instance: Dictionary = CreatureInstanceScript.create(source, 8, "evolution_test")
	instance["current_health"] = 20
	instance["nickname"] = "Mossy"
	var original: Dictionary = instance.duplicate(true)
	var service = EvolutionServiceScript.new()
	var result: Dictionary = service.try_evolve(instance, repository.creatures)
	assert(result.get("ok", false))
	assert(result.get("evolved", false), "Level 8 Mossbit should be ready to evolve.")
	var evolved: Dictionary = result.get("creature", {})
	assert(evolved.get("species_id") == "creature.elderbloom")
	assert(evolved.get("nickname") == "Mossy", "Player nicknames must survive evolution.")
	assert(int(evolved.get("level", 0)) == 8)
	assert(evolved.get("moves", []).has("move.vine_tap"), "Known moves must be retained.")
	assert(evolved.get("moves", []).has("move.canopy_crash"), "The evolved form must learn its signature move.")
	var old_ratio: float = float(original.get("current_health", 0)) / float(original.get("stats", {}).get("health", 1))
	var new_ratio: float = float(evolved.get("current_health", 0)) / float(evolved.get("stats", {}).get("health", 1))
	assert(absf(old_ratio - new_ratio) < 0.02, "Evolution must preserve the creature's health ratio.")
	assert(instance.get("species_id") == original.get("species_id"), "Evolution must not mutate the source instance.")

	var not_ready: Dictionary = CreatureInstanceScript.create(source, 7, "not_ready_test")
	var rejected: Dictionary = service.try_evolve(not_ready, repository.creatures)
	assert(rejected.get("ok", false))
	assert(not rejected.get("evolved", true), "Level 7 must not evolve early.")


func _test_level_up_then_evolution(repository) -> void:
	var species: Dictionary = repository.get_creature("creature.mossbit")
	var instance: Dictionary = CreatureInstanceScript.create(species, 7, "level_up_evolution_test")
	instance["nickname"] = "Mossy"
	var levelled: Dictionary = CreatureInstanceScript.grant_experience(
		instance,
		CreatureInstanceScript.experience_to_next_level(7),
		species
	)
	assert(int(levelled.get("level", 0)) == 8)
	assert(levelled.get("nickname") == "Mossy", "A custom nickname must survive level-up.")
	var service = EvolutionServiceScript.new()
	var result: Dictionary = service.try_evolve(levelled, repository.creatures)
	assert(result.get("evolved", false), "The newly reached evolution level should unlock evolution.")
	assert(result.get("creature", {}).get("nickname") == "Mossy", "A custom nickname must survive evolution after level-up.")


func _test_v2_save_compatibility() -> void:
	var path: String = "user://openmon_020_save_test.json"
	var absolute_path: String = ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert(file != null)
	file.store_string(JSON.stringify({
		"save_version": 2,
		"game_id": "openmon",
		"profile": {"player_name": "Version Two", "team": {"collection": [], "party_ids": []}}
	}))
	file.close()
	var loaded: Dictionary = SaveServiceScript.load_profile(path)
	assert(loaded.get("ok", false), "Version 2 saves must remain readable after the v3 upgrade.")
	assert(loaded.get("profile", {}).get("player_name") == "Version Two")
	DirAccess.remove_absolute(absolute_path)


func _test_evolution_quest(repository) -> void:
	var quests = QuestServiceScript.new()
	quests.configure(repository.quests)
	for quest_id in ["quest.first_bond", "quest.field_survey", "quest.grove_roamer"]:
		var available: Dictionary = quests.get_available_quest()
		assert(available.get("id") == quest_id)
		assert(quests.accept(quest_id).get("ok", false))
		var definition: Dictionary = quests.get_definition(quest_id)
		var progress: Dictionary = quests.record_event(
			str(definition.get("objective_type", "")),
			int(definition.get("objective_target", 1))
		)
		assert(progress.get("ready", false))
		assert(quests.claim_reward().get("ok", false))
	assert(quests.get_available_quest().get("id") == "quest.new_form")
	assert(quests.accept("quest.new_form").get("ok", false))
	assert(quests.record_event("evolve").get("ready", false))


