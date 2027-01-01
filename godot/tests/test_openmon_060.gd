extends SceneTree

const RepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const QuestServiceScript = preload("res://scripts/domain/progression/quest_service.gd")
const RegionAccessScript = preload("res://scripts/domain/world/region_access_service.gd")


func _initialize() -> void:
	_test_region_unlock_rules()
	_test_moonfen_content()
	_test_moonfen_quest_chain()
	print("OpenMon 0.6.0: all Moonfen tests passed.")
	quit(0)


func _test_region_unlock_rules() -> void:
	assert(not RegionAccessScript.is_moonfen_unlocked(2, true))
	assert(not RegionAccessScript.is_moonfen_unlocked(3, false))
	assert(RegionAccessScript.is_moonfen_unlocked(3, true))
	assert(RegionAccessScript.location_for_x(1800.0, 0, false) == "Grove Edge")
	assert(RegionAccessScript.location_for_x(2600.0, 3, true) == "Fernwood Trail")
	assert(RegionAccessScript.location_for_x(4100.0, 3, false) == "Fernwood Trail")
	assert(RegionAccessScript.location_for_x(4100.0, 3, true) == "Moonfen Marsh")
	assert(RegionAccessScript.encounter_table_id("Moonfen Marsh") == "encounter.moonfen_marsh")
	assert(is_equal_approx(RegionAccessScript.maximum_reachable_x(0, false), 3885.0))


func _test_moonfen_content() -> void:
	var repository = RepositoryScript.new()
	var result: Dictionary = repository.load_all()
	assert(result.get("ok", false), "Moonfen content must load: %s" % str(result.get("errors", [])))
	assert(repository.creatures.size() >= 16)
	assert(repository.moves.size() >= 15)
	assert(repository.encounter_tables.has("encounter.moonfen_marsh"))
	assert(repository.quests.has("quest.moonfen_mapping"))
	assert(repository.quests.has("quest.moonfen_survey"))
	assert(repository.quests.has("quest.moonfen_resonance"))
	var bogbud: Dictionary = repository.get_creature("creature.bogbud")
	assert(str(bogbud.get("evolution", {}).get("target_species_id", "")) == "creature.gloamroot")
	var table: Dictionary = repository.get_encounter_table("encounter.moonfen_marsh")
	assert(table.get("entries", []).size() >= 6)
	for entry in table.get("entries", []):
		assert(repository.creatures.has(str(entry.get("species_id", ""))))


func _test_moonfen_quest_chain() -> void:
	var repository = RepositoryScript.new()
	var loaded: Dictionary = repository.load_all()
	assert(loaded.get("ok", false))
	var quests = QuestServiceScript.new()
	quests.configure(repository.quests)
	quests.load_data({"completed_ids": ["quest.new_form"]})
	assert(quests.accept("quest.moonfen_mapping").get("ok", false))
	var visit: Dictionary = quests.record_event("visit_region")
	assert(visit.get("ready", false))
	var first_reward: Dictionary = quests.claim_reward()
	assert(first_reward.get("ok", false))
	assert(first_reward.get("quest_id") == "quest.moonfen_mapping")
	assert(quests.accept("quest.moonfen_survey").get("ok", false))
	for _index in range(6):
		quests.record_event("encounter")
	assert(quests.get_active_quest().get("status") == "ready")
	var second_reward: Dictionary = quests.claim_reward()
	assert(second_reward.get("quest_id") == "quest.moonfen_survey")
	assert(quests.accept("quest.moonfen_resonance").get("ok", false))
	assert(quests.record_event("evolve").get("ready", false))
