extends RefCounted
class_name BattleRules

## Deterministic combat calculations with optional elemental modifiers.

static func resolve_move(attacker: Dictionary, defender: Dictionary, move: Dictionary, hit_roll: int) -> Dictionary:
	if hit_roll < 1 or hit_roll > 100:
		return {"ok": false, "error": "hit_roll_out_of_range"}
	if typeof(attacker.get("stats", null)) != TYPE_DICTIONARY:
		return {"ok": false, "error": "attacker_stats_missing"}
	if typeof(defender.get("stats", null)) != TYPE_DICTIONARY:
		return {"ok": false, "error": "defender_stats_missing"}
	var attacker_health: int = int(attacker.get("current_health", -1))
	var defender_health: int = int(defender.get("current_health", -1))
	if attacker_health <= 0:
		return {"ok": false, "error": "attacker_not_active"}
	if defender_health < 0:
		return {"ok": false, "error": "defender_health_missing"}
	if defender_health == 0:
		return {"ok": false, "error": "defender_already_fainted"}
	var power: int = int(move.get("power", -1))
	var accuracy: int = int(move.get("accuracy", 0))
	if power < 0:
		return {"ok": false, "error": "move_power_invalid"}
	if accuracy < 1 or accuracy > 100:
		return {"ok": false, "error": "move_accuracy_invalid"}
	var attack_key: String
	var defense_key: String
	match str(move.get("category", "")):
		"physical":
			attack_key = "power"
			defense_key = "guard"
		"focus":
			attack_key = "focus"
			defense_key = "resistance"
		_:
			return {"ok": false, "error": "unsupported_move_category"}
	var attacker_stats: Dictionary = attacker["stats"]
	var defender_stats: Dictionary = defender["stats"]
	var attack_value: int = int(attacker_stats.get(attack_key, 0))
	var defense_value: int = int(defender_stats.get(defense_key, 0))
	if attack_value <= 0:
		return {"ok": false, "error": "attacker_stat_invalid"}
	if defense_value <= 0:
		return {"ok": false, "error": "defender_stat_invalid"}
	if hit_roll > accuracy:
		return {
			"ok": true, "result": "miss", "hit": false, "damage": 0,
			"remaining_health": defender_health, "fainted": false
		}
	var damage: int = 0
	if power > 0:
		damage = maxi(1, int(float(attack_value) * float(power) / (float(defense_value) * 4.0)))
	var attacker_elements: Array = attacker.get("elements", [])
	var defender_elements: Array = defender.get("elements", [])
	var move_element: String = str(move.get("element", ""))
	if not attacker_elements.is_empty() and not move_element.is_empty():
		var multiplier: float = 1.15 if attacker_elements.has(move_element) else 1.0
		for defender_element_variant in defender_elements:
			multiplier *= _element_multiplier(move_element, str(defender_element_variant))
		damage = maxi(1, int(floor(float(damage) * multiplier)))
	var remaining_health: int = maxi(0, defender_health - damage)
	return {
		"ok": true, "result": "hit", "hit": true, "damage": damage,
		"remaining_health": remaining_health, "fainted": remaining_health == 0
	}


static func _element_multiplier(attacking_element: String, defending_element: String) -> float:
	var advantages: Dictionary = {
		"grove": "stone",
		"stone": "wind",
		"wind": "tide",
		"tide": "ember",
		"ember": "grove"
	}
	if str(advantages.get(attacking_element, "")) == defending_element:
		return 1.4
	if str(advantages.get(defending_element, "")) == attacking_element:
		return 0.75
	return 1.0
