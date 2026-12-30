extends SceneTree

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")
const PlayerTeamScript = preload("res://scripts/domain/team/player_team.gd")
const EncounterServiceScript = preload("res://scripts/domain/encounters/encounter_service.gd")
const BattleSessionScript = preload("res://scripts/domain/battle/battle_session.gd")
const SaveServiceScript = preload("res://scripts/infrastructure/save_service.gd")

const TEST_SAVE_PATH: String = "user://openmon_010_test_save.json"


func _initialize() -> void:
	_test_content_loading()
	_test_creature_and_team_models()
	_test_encounters_and_battle()
	_test_save_round_trip()
	print("OpenMon 0.1.0: all headless tests passed.")
	quit(0)


func _test_content_loading() -> void:
	var repository = DataRepositoryScript.new()
	var result: Dictionary = repository.load_all()
	assert(result.get("ok", false), "Game content should load: %s" % str(result.get("errors", [])))
	assert(repository.creatures.size() >= 3, "At least three original creatures should be available.")
	assert(repository.moves.size() >= 3, "At least three moves should be available.")
	assert(repository.encounter_tables.has("encounter.grove_edge"), "Grove Edge encounter table should load.")
	assert(repository.get_creature("creature.mossbit").get("name") == "Mossbit")


func _test_creature_and_team_models() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))
	var species: Dictionary = repository.get_creature("creature.mossbit")
	var mossbit: Dictionary = CreatureInstanceScript.create(species, 5, "test_creature_001")
	assert(mossbit.get("level") == 5)
	assert(int(mossbit.get("current_health", 0)) == int(mossbit.get("stats", {}).get("health", 0)))
	assert(mossbit.get("moves", []).has("move.vine_tap"))

	var team = PlayerTeamScript.new()
	assert(team.add_creature(mossbit).get("ok", false))
	for index in range(2, 8):
		var extra: Dictionary = CreatureInstanceScript.create(species, 2, "test_creature_%03d" % index)
		assert(team.add_creature(extra).get("ok", false))
	assert(team.collection.size() == 7, "The collection should retain creatures beyond party capacity.")
	assert(team.party_size() == PlayerTeamScript.MAX_PARTY_SIZE, "The active party must be capped at six.")
	assert(team.get_active_creature().get("instance_id") == "test_creature_001")


func _test_encounters_and_battle() -> void:
	var repository = DataRepositoryScript.new()
	assert(repository.load_all().get("ok", false))

	var encounter_service = EncounterServiceScript.new()
	encounter_service.set_seed(123456)
	var encounter: Dictionary = encounter_service.roll_encounter(repository.get_encounter_table("encounter.grove_edge"))
	assert(not encounter.is_empty(), "A valid encounter table should return a creature.")
	assert(repository.creatures.has(str(encounter.get("species_id", ""))), "Encounter species must exist.")

	var player_species: Dictionary = repository.get_creature("creature.mossbit")
	var wild_species: Dictionary = repository.get_creature("creature.pebblit")
	var player_creature: Dictionary = CreatureInstanceScript.create(player_species, 5, "test_battle_player")
	var wild_creature: Dictionary = CreatureInstanceScript.create(wild_species, 2, "test_battle_wild")
	var battle = BattleSessionScript.new()
	assert(battle.begin(player_creature, wild_creature, repository.moves, 98765).get("ok", false))

	var initial_wild_health: int = int(battle.wild.get("current_health", 0))
	var player_action: Dictionary = battle.use_player_move("move.vine_tap")
	assert(player_action.get("ok", false), "A known move should resolve.")
	assert(player_action.get("hit", false), "A 100-accuracy move should hit on a 1..100 roll.")
	assert(int(battle.wild.get("current_health", 0)) < initial_wild_health, "A successful attack should reduce wild health.")

	if battle.status == "active":
		var wild_action: Dictionary = battle.perform_wild_turn()
		assert(wild_action.get("ok", false), "The wild creature should take its turn.")
		assert(int(battle.player.get("current_health", 0)) <= int(player_creature.get("current_health", 0)))


func _test_save_round_trip() -> void:
	var profile: Dictionary = {
		"player_name": "Test Ranger",
		"encounter_count": 3,
		"team": {
			"collection": [{"instance_id": "save_test_001", "species_id": "creature.mossbit"}],
			"party_ids": ["save_test_001"]
		}
	}
	var saved: Dictionary = SaveServiceScript.save_profile(profile, TEST_SAVE_PATH)
	assert(saved.get("ok", false), "A profile should be written to the test save path.")
	var loaded: Dictionary = SaveServiceScript.load_profile(TEST_SAVE_PATH)
	assert(loaded.get("ok", false), "The test save should be readable.")
	assert(loaded.get("profile", {}).get("player_name") == "Test Ranger")
	assert(loaded.get("profile", {}).get("team", {}).get("party_ids", []).has("save_test_001"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
