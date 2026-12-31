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
	var old_species_name: String = str(species.get("name", "Unknown"))
	var old_nickname: String = str(updated.get("nickname", old_species_name))
	var old_status: String = str(updated.get("status", "healthy"))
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
		rebuilt["nickname"] = old_nickname if not old_nickname.is_empty() and old_nickname != old_species_name else old_species_name
		rebuilt["status"] = old_status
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


static func evolve(instance: Dictionary, source_species: Dictionary, target_species: Dictionary) -> Dictionary:
	if instance.is_empty() or source_species.is_empty() or target_species.is_empty():
		return {}
	var level: int = clampi(int(instance.get("level", 1)), 1, 100)
	var instance_id: String = str(instance.get("instance_id", ""))
	if instance_id.is_empty():
		return {}
	var evolved: Dictionary = create(target_species, level, instance_id)
	if evolved.is_empty():
		return {}
	var old_stats: Dictionary = instance.get("stats", {})
	var old_maximum: int = maxi(1, int(old_stats.get("health", 1)))
	var old_current: int = clampi(int(instance.get("current_health", old_maximum)), 0, old_maximum)
	var new_maximum: int = maxi(1, int(evolved.get("stats", {}).get("health", 1)))
	var health_ratio: float = float(old_current) / float(old_maximum)
	var minimum_health: int = 1 if old_current > 0 else 0
	evolved["current_health"] = clampi(roundi(health_ratio * float(new_maximum)), minimum_health, new_maximum)
	evolved["experience"] = maxi(0, int(instance.get("experience", 0)))
	evolved["status"] = str(instance.get("status", "healthy"))
	var source_name: String = str(source_species.get("name", ""))
	var old_nickname: String = str(instance.get("nickname", source_name))
	var target_name: String = str(target_species.get("name", "Unknown"))
	evolved["nickname"] = target_name if old_nickname.is_empty() or old_nickname == source_name else old_nickname
	var combined_moves: Array = instance.get("moves", []).duplicate(true)
	var unlocked_moves: Array[String] = []
	for move_id_variant in evolved.get("moves", []):
		var move_id: String = str(move_id_variant)
		if not combined_moves.has(move_id):
			combined_moves.append(move_id)
			unlocked_moves.append(move_id)
	evolved["moves"] = combined_moves
	evolved["new_moves_unlocked"] = unlocked_moves
	evolved["evolved_from_species_id"] = str(source_species.get("id", ""))
	return evolved
