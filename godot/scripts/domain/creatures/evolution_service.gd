extends RefCounted

const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")


func try_evolve(instance: Dictionary, species_catalog: Dictionary) -> Dictionary:
	if instance.is_empty():
		return {"ok": false, "reason": "missing_creature"}
	var source_id: String = str(instance.get("species_id", ""))
	var source_species: Dictionary = species_catalog.get(source_id, {})
	if source_species.is_empty():
		return {"ok": false, "reason": "source_species_missing"}
	var evolution: Dictionary = source_species.get("evolution", {})
	if evolution.is_empty():
		return {"ok": true, "evolved": false, "reason": "no_evolution"}
	var required_level: int = int(evolution.get("unlock_level", 0))
	if int(instance.get("level", 1)) < required_level:
		return {"ok": true, "evolved": false, "reason": "level_too_low", "required_level": required_level}
	var target_id: String = str(evolution.get("target_species_id", ""))
	var target_species: Dictionary = species_catalog.get(target_id, {})
	if target_species.is_empty():
		return {"ok": false, "reason": "target_species_missing"}
	var evolved: Dictionary = CreatureInstanceScript.evolve(instance, source_species, target_species)
	if evolved.is_empty():
		return {"ok": false, "reason": "evolution_failed"}
	return {
		"ok": true,
		"evolved": true,
		"from_species_id": source_id,
		"to_species_id": target_id,
		"creature": evolved
	}
