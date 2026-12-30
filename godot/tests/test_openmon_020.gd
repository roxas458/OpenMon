extends SceneTree

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")
const InventoryServiceScript = preload("res://scripts/domain/inventory/inventory_service.gd")
const QuestServiceScript = preload("res://scripts/domain/progression/quest_service.gd")
const BattleRulesScript = preload("res://scripts/domain/battle/battle_rules.gd")
const SaveServiceScript = preload("res://scripts/infrastructure/save_service.gd")

const LEGACY_SAVE_PATH: String = "user://openmon_legacy_v1_test.json"


func _initialize() -> void:
	_test_expanded_content()
	_test_inventory()
	_test_quest_chain()
	_test_elemental_rules()
	_test_level_up_learning()
	_test_legacy_creature_migration()
	_test_legacy_save_compatibility()
	print("OpenMon 0.2.0: all headless tests passed.")
	quit(0)


func _test_expanded_content() -> void:
	var repository = DataRepositoryScript.new()
	var result: Dictionary = repository.load_all()
	assert(result.get("ok", false), "Expanded content should load: %s" % str(result.get("errors", [])))
	assert(repository.creatures.size() >= 6, "At least six original creatures should be available.")
	assert(repository.moves.size() >= 8, "At least eight moves should be available.")
	assert(repository.items.size() >= 2, "The item catalog should be loaded.")
	assert(repository.quests.size() >= 3, "The quest chain should be loaded.")
	assert(repository.encounter_tables.has("encounter.fernwood_trail"), "Fernwood Trail must have its own encounter table.")
	for table_id in repository.encounter_tables:
		for entry in repository.encounter_tables[table_id].get("entries", []):
			assert(repository.creatures.has(str(entry.get("species_id", ""))), "Encounter must reference valid creature data.")


func _test_inventory() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))
	var inventory = InventoryServiceScript.new()
	inventory.configure(repository.items)
	assert(inventory.add("item.field_tonic", 3))
	assert(inventory.count("item.field_tonic") == 3)
	assert(inventory.consume("item.field_tonic", 2))
	assert(inventory.count("item.field_tonic") == 1)
	assert(not inventory.consume("item.field_tonic", 2), "Inventory cannot consume more than it owns.")
	assert(not inventory.add("item.field_tonic", 100), "Item stacks must respect their catalog maximum.")
	var restored = InventoryServiceScript.new()
	restored.configure(repository.items)
	restored.load_data(inventory.to_dict())
	assert(restored.count("item.field_tonic") == 1)


func _test_quest_chain() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))
	var quests = QuestServiceScript.new()
	quests.configure(repository.quests)
	var first: Dictionary = quests.get_available_quest()
	assert(first.get("id") == "quest.first_bond")
	assert(quests.accept("quest.first_bond").get("ok", false))
	assert(quests.record_event("win").get("updated") == false)
	var progress: Dictionary = quests.record_event("capture")
	assert(progress.get("ready", false))
	var reward: Dictionary = quests.claim_reward()
	assert(reward.get("ok", false))
	assert(quests.completed_ids.has("quest.first_bond"))
	assert(quests.get_available_quest().get("id") == "quest.field_survey")
	var restored = QuestServiceScript.new()
	restored.configure(repository.quests)
	restored.load_data(quests.to_dict())
	assert(restored.completed_ids.has("quest.first_bond"))


func _test_elemental_rules() -> void:
	var attacker := {
		"current_health": 40,
		"elements": ["grove"],
		"stats": {"power": 48, "guard": 52, "focus": 45, "resistance": 58, "agility": 35}
	}
	var defender := {
		"current_health": 40,
		"elements": ["stone"],
		"stats": {"power": 30, "guard": 52, "focus": 25, "resistance": 40, "agility": 20}
	}
	var move := {"id": "move.vine_tap", "element": "grove", "category": "physical", "power": 35, "accuracy": 100}
	var advantaged: Dictionary = BattleRulesScript.resolve_move(attacker, defender, move, 1)
	assert(advantaged.get("ok", false))
	assert(int(advantaged.get("damage", 0)) > 8, "Affinity and advantage should increase damage.")
	var neutral_defender := defender.duplicate(true)
	neutral_defender["elements"] = ["tide"]
	var neutral: Dictionary = BattleRulesScript.resolve_move(attacker, neutral_defender, move, 1)
	assert(int(advantaged.get("damage", 0)) > int(neutral.get("damage", 0)))


func _test_level_up_learning() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))
	var mossbit: Dictionary = CreatureInstanceScript.create(repository.get_creature("creature.mossbit"), 1, "level_test_mossbit")
	var levelled: Dictionary = CreatureInstanceScript.grant_experience(mossbit, 180, repository.get_creature("creature.mossbit"))
	assert(int(levelled.get("level", 1)) == 4)
	assert(levelled.get("moves", []).has("move.leaf_burst"), "Level 4 should unlock Leaf Burst.")


func _test_legacy_creature_migration() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))
	var legacy := {
		"instance_id": "legacy_mossbit",
		"species_id": "creature.mossbit",
		"nickname": "Mossbit",
		"level": 5,
		"current_health": 21,
		"stats": {"health": 55},
		"moves": ["move.vine_tap"]
	}
	var migrated: Dictionary = CreatureInstanceScript.migrate_legacy(legacy, repository.get_creature("creature.mossbit"))
	assert(migrated.get("elements", []).has("grove"), "Legacy creatures should gain their elemental identity.")
	assert(migrated.get("moves", []).has("move.leaf_burst"), "Legacy creatures should gain moves already unlocked at their level.")
	assert(int(migrated.get("current_health", 0)) == 21, "Migration must preserve current health.")
	assert(not legacy.has("elements"), "Migration must not mutate the source save record.")


func _test_legacy_save_compatibility() -> void:
	var absolute_path: String = ProjectSettings.globalize_path(LEGACY_SAVE_PATH)
	DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	var file := FileAccess.open(LEGACY_SAVE_PATH, FileAccess.WRITE)
	assert(file != null)
	file.store_string(JSON.stringify({
		"save_version": 1,
		"game_id": "openmon",
		"profile": {"player_name": "Legacy Ranger", "team": {"collection": [], "party_ids": []}}
	}))
	file.close()
	var loaded: Dictionary = SaveServiceScript.load_profile(LEGACY_SAVE_PATH)
	assert(loaded.get("ok", false), "Version 1 saves must remain readable.")
	assert(loaded.get("profile", {}).get("player_name") == "Legacy Ranger")
	DirAccess.remove_absolute(absolute_path)
