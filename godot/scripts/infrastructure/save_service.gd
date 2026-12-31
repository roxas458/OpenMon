extends RefCounted

const SAVE_VERSION: int = 3
const SAVE_PATH: String = "user://saves/player_save.json"


static func save_profile(profile: Dictionary, save_path: String = SAVE_PATH) -> Dictionary:
	if profile.is_empty():
		return {"ok": false, "reason": "empty_profile"}
	var directory_path: String = ProjectSettings.globalize_path(save_path).get_base_dir()
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(directory_path)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		return {"ok": false, "reason": "save_directory_failed", "error": error_string(directory_error)}
	var payload: Dictionary = {
		"save_version": SAVE_VERSION,
		"game_id": "openmon",
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"profile": profile.duplicate(true)
	}
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "reason": "save_open_failed", "error": error_string(FileAccess.get_open_error())}
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		return {"ok": false, "reason": "save_write_failed", "error": error_string(write_error)}
	return {"ok": true, "path": save_path}


static func load_profile(save_path: String = SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {"ok": false, "reason": "save_not_found"}
	var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "reason": "save_open_failed", "error": error_string(FileAccess.get_open_error())}
	var parser := JSON.new()
	var parse_error: Error = parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK:
		return {"ok": false, "reason": "save_json_invalid", "line": parser.get_error_line(), "message": parser.get_error_message()}
	var payload: Variant = parser.data
	if not payload is Dictionary:
		return {"ok": false, "reason": "save_root_invalid"}
	if str(payload.get("game_id", "")) != "openmon":
		return {"ok": false, "reason": "save_game_id_mismatch"}
	var stored_version: int = int(payload.get("save_version", 0))
	if stored_version < 1 or stored_version > SAVE_VERSION:
		return {"ok": false, "reason": "save_version_unsupported"}
	var profile: Variant = payload.get("profile", {})
	if not profile is Dictionary:
		return {"ok": false, "reason": "save_profile_invalid"}
	return {"ok": true, "profile": profile.duplicate(true)}
