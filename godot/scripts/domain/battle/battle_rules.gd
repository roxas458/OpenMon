extends RefCounted
class_name BattleRules

## Deterministic battle calculations.
##
## This module deliberately has no Node, Resource, scene, input, clock, or RNG
## dependencies. The caller supplies the accuracy roll so the same inputs
## always produce the same result and can be covered by portable test cases.

static func resolve_move(
	attacker: Dictionary,
	defender: Dictionary,
	move: Dictionary,
	hit_roll: int
) -> Dictionary:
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
			"ok": true,
			"result": "miss",
			"hit": false,
			"damage": 0,
			"remaining_health": defender_health,
			"fainted": false
		}

	var damage: int = 0
	if power > 0:
		# Initial prototype formula: floor(attack * move power / (defense * 4)).
		damage = maxi(1, int(
			(float(attack_value) * float(power)) / (float(defense_value) * 4.0)
		))

	var remaining_health: int = maxi(0, defender_health - damage)
	return {
		"ok": true,
		"result": "hit",
		"hit": true,
		"damage": damage,
		"remaining_health": remaining_health,
		"fainted": remaining_health == 0
	}
