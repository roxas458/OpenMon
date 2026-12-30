extends RefCounted

## Creates portable creature-instance records. These methods are deterministic.

static func create(species: Dictionary, level: int, instance_id: String) -> Dictionary:
	if species.is_empty() or instance_id.is_empty():
		return {}
	var safe_level: int = clampi(level, 1, 100)
	var stats: Dictionary = species.get("base_stats", {}).duplicate(true)
	var scale: float = 1.0 + float(safe_level - 1) * 0.08
	for stat_name in stats.keys():
		stats[stat_name] = maxi(1, roundi(float(stats[stat_name]) * scale))
	var known_moves: Array[String] = []
	for learn_entry in species.get("learnset", []):
		if int(learn_entry.get("unlock_level", 1)) <= safe_level:
			known_moves.append(str(learn_entry.get("move_id", "")))
	return {
		"instance_id": instance_id,
		"species_id": str(species.get("id", "")),
		"nickname": str(species.get("name", "Unknown")),
		"elements": species.get("elements", []).duplicate(true),
		"level": safe_level,
		"experience": 0,
		"current_health": int(stats.get("health", 1)),
		"stats": stats,
		"moves": known_moves,
		"status": "healthy"
	}


static func migrate_legacy(instance: Dictionary, species: Dictionary) -> Dictionary:
	var upgraded: Dictionary = instance.duplicate(true)
	if upgraded.is_empty() or species.is_empty():
		return upgraded
	upgraded["elements"] = species.get("elements", []).duplicate(true)
	var known_moves: Array = upgraded.get("moves", []).duplicate(true)
	var level: int = clampi(int(upgraded.get("level", 1)), 1, 100)
	for learn_entry in species.get("learnset", []):
		var move_id: String = str(learn_entry.get("move_id", ""))
		if int(learn_entry.get("unlock_level", 1)) <= level and not known_moves.has(move_id):
			known_moves.append(move_id)
	upgraded["moves"] = known_moves
	return upgraded


static func experience_to_next_level(level: int) -> int:
	return maxi(1, level * 30)


static func grant_experience(instance: Dictionary, amount: int, species: Dictionary) -> Dictionary:
	var updated: Dictionary = instance.duplicate(true)
	if updated.is_empty() or amount <= 0:
		return updated
	var old_moves: Array = updated.get("moves", []).duplicate(true)
	var old_max_health: int = int(updated.get("stats", {}).get("health", 1))
	updated["experience"] = int(updated.get("experience", 0)) + amount
	while int(updated.get("level", 1)) < 100:
		var required: int = experience_to_next_level(int(updated["level"]))
		if int(updated["experience"]) < required:
			break
		updated["experience"] = int(updated["experience"]) - required
		updated["level"] = int(updated["level"]) + 1
	var rebuilt: Dictionary = create(species, int(updated.get("level", 1)), str(updated.get("instance_id", "")))
	if not rebuilt.is_empty():
		var new_max_health: int = int(rebuilt["stats"]["health"])
		var old_health: int = int(updated.get("current_health", old_max_health))
		rebuilt["experience"] = int(updated["experience"])
		rebuilt["current_health"] = clampi(old_health + (new_max_health - old_max_health), 0, new_max_health)
		var unlocked_moves: Array[String] = []
		for move_id in rebuilt.get("moves", []):
			if not old_moves.has(move_id):
				unlocked_moves.append(str(move_id))
		rebuilt["new_moves_unlocked"] = unlocked_moves
		updated = rebuilt
	return updated


static func restore_health(instance: Dictionary) -> Dictionary:
	var restored: Dictionary = instance.duplicate(true)
	var maximum: int = int(restored.get("stats", {}).get("health", 1))
	restored["current_health"] = maximum
	restored["status"] = "healthy"
	return restored
