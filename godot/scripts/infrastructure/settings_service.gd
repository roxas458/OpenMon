extends RefCounted

const SETTINGS_PATH: String = "user://settings.cfg"


static func defaults() -> Dictionary:
	return {
		"language": "ru",
		"fullscreen": false,
		"window_width": 1280,
		"window_height": 720,
		"vsync": true,
		"ui_scale": 1.0,
		"master_volume": 0.8
	}


static func load_settings(path: String = SETTINGS_PATH) -> Dictionary:
	var config := ConfigFile.new()
	var result: Dictionary = defaults()
	if config.load(path) != OK:
		return result
	result["language"] = "en" if str(config.get_value("game", "language", "ru")) == "en" else "ru"
	result["fullscreen"] = bool(config.get_value("display", "fullscreen", false))
	result["window_width"] = clampi(int(config.get_value("display", "window_width", 1280)), 1280, 1920)
	result["window_height"] = clampi(int(config.get_value("display", "window_height", 720)), 720, 1080)
	result["vsync"] = bool(config.get_value("display", "vsync", true))
	result["ui_scale"] = clampf(float(config.get_value("interface", "ui_scale", 1.0)), 0.85, 1.15)
	result["master_volume"] = clampf(float(config.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)
	return result


static func save_settings(settings: Dictionary, path: String = SETTINGS_PATH) -> Error:
	var config := ConfigFile.new()
	config.set_value("game", "language", "en" if str(settings.get("language", "ru")) == "en" else "ru")
	config.set_value("display", "fullscreen", bool(settings.get("fullscreen", false)))
	config.set_value("display", "window_width", clampi(int(settings.get("window_width", 1280)), 1280, 1920))
	config.set_value("display", "window_height", clampi(int(settings.get("window_height", 720)), 720, 1080))
	config.set_value("display", "vsync", bool(settings.get("vsync", true)))
	config.set_value("interface", "ui_scale", clampf(float(settings.get("ui_scale", 1.0)), 0.85, 1.15))
	config.set_value("audio", "master_volume", clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0))
	return config.save(path)
