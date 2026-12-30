extends RefCounted

const MAX_PARTY_SIZE: int = 6

var collection: Array = []
var party_ids: Array[String] = []


func load_data(data: Dictionary) -> void:
	collection = data.get("collection", []).duplicate(true)
	party_ids.clear()
	for instance_id in data.get("party_ids", []):
		party_ids.append(str(instance_id))
	_normalize_party()


func add_creature(creature: Dictionary) -> Dictionary:
	if creature.is_empty():
		return {"ok": false, "reason": "invalid_creature"}

	var new_id: String = str(creature.get("instance_id", ""))
	if new_id.is_empty() or _find_index(new_id) >= 0:
		return {"ok": false, "reason": "invalid_or_duplicate_instance_id"}

	collection.append(creature.duplicate(true))
	if party_ids.size() < MAX_PARTY_SIZE:
		party_ids.append(new_id)

	return {
		"ok": true,
		"in_party": party_ids.has(new_id),
		"collection_size": collection.size(),
		"party_size": party_ids.size()
	}


func get_creature(instance_id: String) -> Dictionary:
	var index: int = _find_index(instance_id)
	if index < 0:
		return {}
	return collection[index].duplicate(true)


func get_active_creature() -> Dictionary:
	for instance_id in party_ids:
		var creature: Dictionary = get_creature(instance_id)
		if not creature.is_empty() and int(creature.get("current_health", 0)) > 0:
			return creature
	return {}


func get_next_able_creature(current_instance_id: String) -> Dictionary:
	for instance_id in party_ids:
		if instance_id == current_instance_id:
			continue
		var creature: Dictionary = get_creature(instance_id)
		if not creature.is_empty() and int(creature.get("current_health", 0)) > 0:
			return creature
	return {}


func set_active(instance_id: String) -> bool:
	if not party_ids.has(instance_id):
		return false
	var creature: Dictionary = get_creature(instance_id)
	if creature.is_empty() or int(creature.get("current_health", 0)) <= 0:
		return false
	party_ids.erase(instance_id)
	party_ids.push_front(instance_id)
	return true


func update_creature(creature: Dictionary) -> bool:
	var instance_id: String = str(creature.get("instance_id", ""))
	var index: int = _find_index(instance_id)
	if index < 0:
		return false
	collection[index] = creature.duplicate(true)
	return true


func heal_party() -> void:
	for index in range(collection.size()):
		var creature: Dictionary = collection[index].duplicate(true)
		var maximum: int = int(creature.get("stats", {}).get("health", 1))
		creature["current_health"] = maximum
		creature["status"] = "healthy"
		collection[index] = creature


func to_dict() -> Dictionary:
	return {
		"collection": collection.duplicate(true),
		"party_ids": party_ids.duplicate()
	}


func party_size() -> int:
	return party_ids.size()


func _find_index(instance_id: String) -> int:
	for index in range(collection.size()):
		if str(collection[index].get("instance_id", "")) == instance_id:
			return index
	return -1


func _normalize_party() -> void:
	var normalized: Array[String] = []
	for instance_id in party_ids:
		if normalized.size() >= MAX_PARTY_SIZE:
			break
		if _find_index(instance_id) >= 0 and not normalized.has(instance_id):
			normalized.append(instance_id)
	party_ids = normalized
