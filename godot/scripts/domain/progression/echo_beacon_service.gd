extends RefCounted

## Three fixed world discoveries; state is stored in the player save.
const BEACON_IDS: Array[String] = ["westroot", "stillwater", "fernlight"]

var discovered_ids: Array[String] = []


func discover(beacon_id: String) -> Dictionary:
	if not BEACON_IDS.has(beacon_id):
		return {"ok": false, "reason": "unknown_beacon"}
	if discovered_ids.has(beacon_id):
		return {"ok": false, "reason": "already_discovered"}
	discovered_ids.append(beacon_id)
	return {"ok": true, "count": discovered_ids.size(), "complete": is_complete()}


func is_discovered(beacon_id: String) -> bool:
	return discovered_ids.has(beacon_id)


func is_complete() -> bool:
	return discovered_ids.size() >= BEACON_IDS.size()


func to_dict() -> Dictionary:
	return {"discovered_ids": discovered_ids.duplicate()}


func load_data(data: Dictionary) -> void:
	discovered_ids.clear()
	for value in data.get("discovered_ids", []):
		var beacon_id := str(value)
		if BEACON_IDS.has(beacon_id) and not discovered_ids.has(beacon_id):
			discovered_ids.append(beacon_id)
