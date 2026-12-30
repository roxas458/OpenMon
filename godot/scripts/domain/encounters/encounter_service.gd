extends RefCounted

var _rng := RandomNumberGenerator.new()


func set_seed(seed_value: int) -> void:
	_rng.seed = seed_value


func should_trigger(chance: float) -> bool:
	return _rng.randf() < clampf(chance, 0.0, 1.0)


func roll_encounter(table: Dictionary) -> Dictionary:
	var entries: Array = table.get("entries", [])
	var total_weight: int = 0
	for entry in entries:
		total_weight += maxi(0, int(entry.get("weight", 0)))

	if total_weight <= 0:
		return {}

	var ticket: int = _rng.randi_range(1, total_weight)
	for entry in entries:
		ticket -= maxi(0, int(entry.get("weight", 0)))
		if ticket <= 0:
			var minimum_level: int = maxi(1, int(entry.get("min_level", 1)))
			var maximum_level: int = maxi(minimum_level, int(entry.get("max_level", minimum_level)))
			return {
				"species_id": str(entry.get("species_id", "")),
				"level": _rng.randi_range(minimum_level, maximum_level)
			}

	return {}


func random_seed() -> int:
	return _rng.randi()
