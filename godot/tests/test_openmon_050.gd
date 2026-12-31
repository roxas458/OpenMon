extends SceneTree

const SettingsServiceScript = preload("res://scripts/infrastructure/settings_service.gd")
const TEST_SETTINGS_PATH: String = "user://openmon_050_settings_test.cfg"


func _initialize() -> void:
	_test_defaults()
	_test_extended_settings_round_trip()
	print("OpenMon 0.5.0: all headless tests passed.")
	quit(0)


func _test_defaults() -> void:
	var defaults: Dictionary = SettingsServiceScript.defaults()
	assert(defaults.get("language") == "ru")
	assert(defaults.get("window_width") == 1280)
	assert(defaults.get("window_height") == 720)
	assert(defaults.get("vsync") == true)
	assert(is_equal_approx(float(defaults.get("ui_scale", 0.0)), 1.0))
	assert(is_equal_approx(float(defaults.get("master_volume", 0.0)), 0.8))


func _test_extended_settings_round_trip() -> void:
	var values := {
		"language": "en",
		"fullscreen": true,
		"window_width": 1600,
		"window_height": 900,
		"vsync": false,
		"ui_scale": 1.1,
		"master_volume": 0.45
	}
	assert(SettingsServiceScript.save_settings(values, TEST_SETTINGS_PATH) == OK)
	var restored: Dictionary = SettingsServiceScript.load_settings(TEST_SETTINGS_PATH)
	assert(restored.get("language") == "en")
	assert(restored.get("fullscreen") == true)
	assert(restored.get("window_width") == 1600)
	assert(restored.get("window_height") == 900)
	assert(restored.get("vsync") == false)
	assert(is_equal_approx(float(restored.get("ui_scale", 0.0)), 1.1))
	assert(is_equal_approx(float(restored.get("master_volume", 0.0)), 0.45))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS_PATH))
