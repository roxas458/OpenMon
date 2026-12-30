extends RefCounted

const BattleRulesScript = preload("res://scripts/domain/battle/battle_rules.gd")

var player: Dictionary = {}
var wild: Dictionary = {}
var move_catalog: Dictionary = {}
var player_move_uses: Dictionary = {}
var wild_move_uses: Dictionary = {}
var status: String = "inactive"
var _rng := RandomNumberGenerator.new()


func begin(player_creature: Dictionary, wild_creature: Dictionary, available_moves: Dictionary, seed_value: int) -> Dictionary:
	if player_creature.is_empty() or wild_creature.is_empty():
		return {"ok": false, "reason": "missing_combatant"}
	if int(player_creature.get("current_health", 0)) <= 0:
		return {"ok": false, "reason": "player_creature_fainted"}
	if int(wild_creature.get("current_health", 0)) <= 0:
		return {"ok": false, "reason": "wild_creature_fainted"}
	player = player_creature.duplicate(true)
	wild = wild_creature.duplicate(true)
	move_catalog = available_moves.duplicate(true)
	_rng.seed = seed_value
	player_move_uses = _make_move_uses(player)
	wild_move_uses = _make_move_uses(wild)
	status = "active"
	return {"ok": true}


func set_player_creature(creature: Dictionary) -> bool:
	if (status != "active" and status != "player_fainted") or creature.is_empty():
		return false
	if int(creature.get("current_health", 0)) <= 0:
		return false
	player = creature.duplicate(true)
	player_move_uses = _make_move_uses(player)
	status = "active"
	return true


func get_player_moves() -> Array:
	var result: Array = []
	for move_id in player.get("moves", []):
		var move: Dictionary = move_catalog.get(str(move_id), {}).duplicate(true)
		if not move.is_empty():
			move["remaining_uses"] = int(player_move_uses.get(str(move_id), 0))
			result.append(move)
	return result


func use_player_move(move_id: String) -> Dictionary:
	if status != "active":
		return {"ok": false, "reason": "battle_not_active"}
	if int(player_move_uses.get(move_id, 0)) <= 0:
		return {"ok": false, "reason": "move_unavailable"}
	if not move_catalog.has(move_id):
		return {"ok": false, "reason": "unknown_move"}
	return _apply_move(player, wild, move_catalog[move_id], player_move_uses, "player")


func perform_wild_turn() -> Dictionary:
	if status != "active":
		return {"ok": false, "reason": "battle_not_active"}
	if int(wild.get("current_health", 0)) <= 0:
		return {"ok": false, "reason": "wild_creature_fainted"}
	if int(player.get("current_health", 0)) <= 0:
		status = "lost"
		return {"ok": false, "reason": "player_creature_fainted"}
	var candidates: Array[String] = []
	for move_id in wild.get("moves", []):
		var key: String = str(move_id)
		if move_catalog.has(key) and int(wild_move_uses.get(key, 0)) > 0:
			candidates.append(key)
	if candidates.is_empty():
		status = "lost"
		return {"ok": false, "reason": "wild_has_no_usable_moves"}
	var selected_id: String = candidates[_rng.randi_range(0, candidates.size() - 1)]
	return _apply_move(wild, player, move_catalog[selected_id], wild_move_uses, "wild")


func try_capture(capture_bonus: int = 0) -> Dictionary:
	if status != "active":
		return {"ok": false, "reason": "battle_not_active"}
	var maximum: int = maxi(1, int(wild.get("stats", {}).get("health", 1)))
	var current: int = clampi(int(wild.get("current_health", maximum)), 0, maximum)
	var missing_ratio: float = 1.0 - float(current) / float(maximum)
	var chance: int = clampi(25 + roundi(missing_ratio * 60.0) + clampi(capture_bonus, 0, 30), 25, 95)
	var roll: int = _rng.randi_range(1, 100)
	var captured: bool = roll <= chance
	if captured:
		status = "captured"
	return {"ok": true, "captured": captured, "chance": chance, "roll": roll}


func try_escape() -> Dictionary:
	if status != "active":
		return {"ok": false, "reason": "battle_not_active"}
	var escaped: bool = _rng.randi_range(1, 100) <= 80
	if escaped:
		status = "escaped"
	return {"ok": true, "escaped": escaped}


func _apply_move(attacker: Dictionary, defender: Dictionary, move: Dictionary, uses: Dictionary, actor: String) -> Dictionary:
	var move_id: String = str(move.get("id", ""))
	var hit_roll: int = _rng.randi_range(1, 100)
	var result: Dictionary = BattleRulesScript.resolve_move(attacker, defender, move, hit_roll)
	if not result.get("ok", false):
		return result
	uses[move_id] = maxi(0, int(uses.get(move_id, 0)) - 1)
	defender["current_health"] = int(result.get("remaining_health", defender.get("current_health", 0)))
	if actor == "player":
		wild = defender
		player = attacker
	else:
		player = defender
		wild = attacker
	if actor == "player" and int(wild.get("current_health", 0)) <= 0:
		status = "won"
	elif actor == "wild" and int(player.get("current_health", 0)) <= 0:
		status = "player_fainted"
	return {
		"ok": true, "actor": actor, "move_id": move_id,
		"move_name": str(move.get("name", move_id)),
		"hit": bool(result.get("hit", false)),
		"damage": int(result.get("damage", 0)),
		"remaining_health": int(result.get("remaining_health", 0)),
		"fainted": bool(result.get("fainted", false)),
		"status": status
	}


func _make_move_uses(creature: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for move_id in creature.get("moves", []):
		var key: String = str(move_id)
		var move: Dictionary = move_catalog.get(key, {})
		if not move.is_empty():
			result[key] = int(move.get("uses", 1))
	return result
