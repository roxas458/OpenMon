extends RefCounted

## Data-driven quest progression. Rewards are returned to the application layer.

var definitions: Dictionary = {}
var active_quest: Dictionary = {}
var completed_ids: Array[String] = []


func configure(quest_definitions: Dictionary) -> void:
	definitions = quest_definitions.duplicate(true)


func load_data(data: Dictionary) -> void:
	active_quest = data.get("active_quest", {}).duplicate(true)
	completed_ids.clear()
	for quest_id in data.get("completed_ids", []):
		var key: String = str(quest_id)
		if definitions.has(key) and not completed_ids.has(key):
			completed_ids.append(key)
	if not active_quest.is_empty():
		var active_id: String = str(active_quest.get("id", ""))
		if not definitions.has(active_id) or completed_ids.has(active_id):
			active_quest.clear()
		else:
			var definition: Dictionary = definitions[active_id]
			var target: int = maxi(1, int(definition.get("objective_target", 1)))
			var progress: int = clampi(int(active_quest.get("progress", 0)), 0, target)
			active_quest["progress"] = progress
			active_quest["status"] = "ready" if progress >= target else "active"


func get_active_quest() -> Dictionary:
	return active_quest.duplicate(true)


func get_definition(quest_id: String) -> Dictionary:
	return definitions.get(quest_id, {}).duplicate(true)


func get_available_quest() -> Dictionary:
	if not active_quest.is_empty():
		return {}
	var ids: Array = definitions.keys()
	ids.sort()
	for quest_id_variant in ids:
		var quest_id: String = str(quest_id_variant)
		if completed_ids.has(quest_id):
			continue
		var definition: Dictionary = definitions[quest_id]
		var prerequisite: String = str(definition.get("prerequisite_id", ""))
		if not prerequisite.is_empty() and not completed_ids.has(prerequisite):
			continue
		return definition.duplicate(true)
	return {}


func accept(quest_id: String) -> Dictionary:
	if not active_quest.is_empty():
		return {"ok": false, "reason": "quest_already_active"}
	if completed_ids.has(quest_id) or not definitions.has(quest_id):
		return {"ok": false, "reason": "quest_unavailable"}
	var definition: Dictionary = definitions[quest_id]
	var prerequisite: String = str(definition.get("prerequisite_id", ""))
	if not prerequisite.is_empty() and not completed_ids.has(prerequisite):
		return {"ok": false, "reason": "prerequisite_incomplete"}
	active_quest = {"id": quest_id, "progress": 0, "status": "active"}
	return {"ok": true, "quest": definition.duplicate(true)}


func record_event(event_type: String, amount: int = 1) -> Dictionary:
	if active_quest.is_empty() or amount <= 0:
		return {"ok": false, "updated": false}
	var quest_id: String = str(active_quest.get("id", ""))
	var definition: Dictionary = definitions.get(quest_id, {})
	if definition.is_empty() or str(definition.get("objective_type", "")) != event_type:
		return {"ok": true, "updated": false}
	var target: int = maxi(1, int(definition.get("objective_target", 1)))
	var current: int = mini(target, int(active_quest.get("progress", 0)) + amount)
	active_quest["progress"] = current
	if current >= target:
		active_quest["status"] = "ready"
	return {
		"ok": true, "updated": true, "quest_id": quest_id,
		"quest_name": str(definition.get("name", quest_id)),
		"progress": current, "target": target, "ready": current >= target
	}


func claim_reward() -> Dictionary:
	if active_quest.is_empty() or str(active_quest.get("status", "")) != "ready":
		return {"ok": false, "reason": "quest_not_ready"}
	var quest_id: String = str(active_quest.get("id", ""))
	var definition: Dictionary = definitions.get(quest_id, {})
	if definition.is_empty():
		return {"ok": false, "reason": "quest_definition_missing"}
	if not completed_ids.has(quest_id):
		completed_ids.append(quest_id)
	active_quest.clear()
	return {
		"ok": true,
		"quest_id": quest_id,
		"quest_name": str(definition.get("name", quest_id)),
		"rewards": definition.get("rewards", {}).duplicate(true)
	}


func to_dict() -> Dictionary:
	return {"active_quest": active_quest.duplicate(true), "completed_ids": completed_ids.duplicate()}
