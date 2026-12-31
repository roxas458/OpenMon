extends SceneTree

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const LocalizationScript = preload("res://scripts/ui/localization.gd")
const SettingsServiceScript = preload("res://scripts/infrastructure/settings_service.gd")
const EchoBeaconServiceScript = preload("res://scripts/domain/progression/echo_beacon_service.gd")

const TEST_SETTINGS_PATH: String = "user://openmon_030_settings_test.cfg"


func _initialize() -> void:
	_test_localization()
	_test_settings_round_trip()
	_test_beacon_progress()
	_test_expanded_world_content()
	print("OpenMon 0.3.0: all headless tests passed.")
	quit(0)


func _test_localization() -> void:
	LocalizationScript.set_language("ru")
	assert(LocalizationScript.translate_text("Settings") == "Настройки")
	assert(LocalizationScript.translate_text("Grove Edge") == "Зелёная окраина")
	assert(LocalizationScript.content_text("creature.fernling", "name", "Fernling") == "Папоротник")
	assert(LocalizationScript.content_text("creature.flintmole", "name", "Flintmole") == "Кремнекрот")
	assert(LocalizationScript.content_text("creature.cloudpup", "name", "Cloudpup") == "Облачок")
	assert(LocalizationScript.content_text("move.vine_tap", "name", "Vine Tap") == "Удар лозой")
	assert(LocalizationScript.content_text("item.field_tonic", "name", "Field Tonic") == "Походная настойка")
	assert(LocalizationScript.content_text("quest.first_bond", "name", "A First Friend") == "Первый друг")
	LocalizationScript.set_language("en")
	assert(LocalizationScript.translate_text("Settings") == "Settings")
	assert(LocalizationScript.content_text("creature.fernling", "name", "Fernling") == "Fernling")
	LocalizationScript.set_language("ru")


func _test_settings_round_trip() -> void:
	var settings := {"language": "en", "fullscreen": true, "master_volume": 0.35}
	assert(SettingsServiceScript.save_settings(settings, TEST_SETTINGS_PATH) == OK)
	var restored: Dictionary = SettingsServiceScript.load_settings(TEST_SETTINGS_PATH)
	assert(restored.get("language") == "en")
	assert(restored.get("fullscreen") == true)
	assert(is_equal_approx(float(restored.get("master_volume", 0.0)), 0.35))
	var defaults: Dictionary = SettingsServiceScript.load_settings("user://openmon_missing_settings.cfg")
	assert(defaults.get("language") == "ru")
	assert(defaults.get("fullscreen") == false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS_PATH))


func _test_beacon_progress() -> void:
	var service = EchoBeaconServiceScript.new()
	assert(service.discover("unknown").get("ok") == false)
	assert(service.discover("westroot").get("ok") == true)
	assert(service.discover("westroot").get("reason") == "already_discovered")
	assert(service.discover("stillwater").get("count") == 2)
	assert(not service.is_complete())
	assert(service.discover("fernlight").get("complete") == true)
	assert(service.is_complete())
	var restored = EchoBeaconServiceScript.new()
	restored.load_data(service.to_dict())
	assert(restored.is_complete())
	assert(restored.is_discovered("stillwater"))


func _test_expanded_world_content() -> void:
	var repository = DataRepositoryScript.new()
	var result: Dictionary = repository.load_all()
	assert(result.get("ok", false), "0.3.0 content must load: %s" % str(result.get("errors", [])))
	assert(repository.creatures.size() >= 9)
	for id in ["creature.fernling", "creature.flintmole", "creature.cloudpup"]:
		assert(repository.creatures.has(id), "New creature missing: %s" % id)
	for table_id in repository.encounter_tables:
		for entry in repository.encounter_tables[table_id].get("entries", []):
			assert(repository.creatures.has(str(entry.get("species_id", ""))))
