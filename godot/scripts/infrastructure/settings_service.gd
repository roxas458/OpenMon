extends RefCounted

const SETTINGS_PATH: String = "user://settings.cfg"

static func defaults() -> Dictionary:
	return {
		"language": "ru",
		"fullscreen": false,
		"master_volume": 0.8
	}


static func load_settings(path: String = SETTINGS_PATH) -> Dictionary:
	var config := ConfigFile.new()
	var result: Dictionary = defaults()
	if config.load(path) != OK:
		return result
	result["language"] = "en" if str(config.get_value("game", "language", "ru")) == "en" else "ru"
	result["fullscreen"] = bool(config.get_value("display", "fullscreen", false))
	result["master_volume"] = clampf(float(config.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)
	return result


static func save_settings(settings: Dictionary, path: String = SETTINGS_PATH) -> Error:
	var config := ConfigFile.new()
	config.set_value("game", "language", "en" if str(settings.get("language", "ru")) == "en" else "ru")
	config.set_value("display", "fullscreen", bool(settings.get("fullscreen", false)))
	config.set_value("audio", "master_volume", clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0))
	return config.save(path)
