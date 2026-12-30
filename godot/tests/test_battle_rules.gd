extends SceneTree

const BattleRulesScript = preload("res://scripts/domain/battle/battle_rules.gd")


func _initialize() -> void:
	_run_tests()
	print("OpenMon: BattleRules tests passed.")
	quit(0)


func _run_tests() -> void:
	var attacker := {
		"id": "player.creature.001",
		"current_health": 42,
		"stats": {
			"power": 48,
			"guard": 52,
			"focus": 45,
			"resistance": 58,
			"agility": 35
		}
	}
	var defender := {
		"id": "wild.creature.001",
		"current_health": 40,
		"stats": {
			"power": 30,
			"guard": 52,
			"focus": 25,
			"resistance": 40,
			"agility": 20
		}
	}
	var move := {
		"id": "move.vine_tap",
		"category": "physical",
		"power": 35,
		"accuracy": 90
	}

	var hit: Dictionary = BattleRulesScript.resolve_move(attacker, defender, move, 75)
	assert(hit.get("ok") == true, "A valid move should resolve.")
	assert(hit.get("hit") == true, "A roll within accuracy should hit.")
	assert(hit.get("damage") == 8, "Damage should follow the documented formula.")
	assert(hit.get("remaining_health") == 32, "Damage should reduce target health.")
	assert(hit.get("fainted") == false, "A target above zero health should remain active.")
	assert(defender["current_health"] == 40, "Rules must not mutate input state.")

	var miss: Dictionary = BattleRulesScript.resolve_move(attacker, defender, move, 95)
	assert(miss.get("ok") == true, "A valid miss should not be an error.")
	assert(miss.get("hit") == false, "A roll above accuracy should miss.")
	assert(miss.get("damage") == 0, "A miss should deal no damage.")
	assert(miss.get("remaining_health") == 40, "A miss should preserve target health.")

	var invalid_roll: Dictionary = BattleRulesScript.resolve_move(attacker, defender, move, 0)
	assert(invalid_roll.get("ok") == false, "Rolls outside 1..100 must be rejected.")
	assert(invalid_roll.get("error") == "hit_roll_out_of_range")

	var fainting_defender := defender.duplicate(true)
	fainting_defender["current_health"] = 1
	var finishing_hit: Dictionary = BattleRulesScript.resolve_move(attacker, fainting_defender, move, 1)
	assert(finishing_hit.get("remaining_health") == 0, "Damage should clamp health at zero.")
	assert(finishing_hit.get("fainted") == true, "Zero health should mark the target as fainted.")
