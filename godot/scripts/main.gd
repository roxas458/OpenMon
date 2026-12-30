extends Node2D

const WORLD_WIDTH: float = 2200.0
const WORLD_HEIGHT: float = 1500.0
const ENCOUNTER_DISTANCE: float = 115.0
const ENCOUNTER_CHANCE: float = 0.14

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")
const PlayerTeamScript = preload("res://scripts/domain/team/player_team.gd")
const EncounterServiceScript = preload("res://scripts/domain/encounters/encounter_service.gd")
const BattleSessionScript = preload("res://scripts/domain/battle/battle_session.gd")
const SaveServiceScript = preload("res://scripts/infrastructure/save_service.gd")

@onready var player: CharacterBody2D = $Player

var repository
var team
var encounter_service
var battle_session

var next_instance_index: int = 1
var encounter_count: int = 0
var player_name: String = "Ranger"
var current_location: String = "Grove Edge"
var distance_since_encounter: float = 0.0
var _autosave_elapsed: float = 0.0
var last_player_position: Vector2 = Vector2.ZERO
var status_message: String = "Explore the grass. Wild creatures may appear as you walk."

var ui_layer: CanvasLayer
var hud_title: Label
var location_label: Label
var team_label: Label
var message_label: Label
var battle_panel: PanelContainer
var battle_title: Label
var battle_status_label: Label
var battle_log_label: Label
var battle_move_container: HBoxContainer
var battle_action_container: HBoxContainer


func _ready() -> void:
	repository = DataRepositoryScript.new()
	team = PlayerTeamScript.new()
	encounter_service = EncounterServiceScript.new()
	encounter_service.set_seed(Time.get_ticks_usec())

	var load_result: Dictionary = repository.load_all()
	if not load_result.get("ok", false):
		status_message = "Game data error: " + str(load_result.get("errors", []))
		push_error(status_message)
		_build_ui()
		_refresh_hud()
		return

	_load_or_create_profile()
	_build_ui()
	last_player_position = player.position
	_refresh_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if battle_session != null or repository == null or repository.creatures.is_empty():
		return

	_autosave_elapsed += delta
	if _autosave_elapsed >= 20.0:
		_autosave_elapsed = 0.0
		_save_game()

	var current_position: Vector2 = player.position
	distance_since_encounter += current_position.distance_to(last_player_position)
	last_player_position = current_position

	if distance_since_encounter >= ENCOUNTER_DISTANCE:
		distance_since_encounter = 0.0
		if encounter_service.should_trigger(ENCOUNTER_CHANCE):
			_start_random_encounter()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(WORLD_WIDTH, WORLD_HEIGHT)), Color(0.12, 0.25, 0.17), true)

	for x in range(30, int(WORLD_WIDTH), 90):
		for y in range(30, int(WORLD_HEIGHT), 90):
			var shade: Color = Color(0.14, 0.29, 0.19) if ((int(x / 90) + int(y / 90)) % 2 == 0) else Color(0.13, 0.27, 0.18)
			draw_rect(Rect2(Vector2(x, y), Vector2(88, 88)), shade, true)

	# A winding pale trail through the test area.
	var trail_points: PackedVector2Array = PackedVector2Array([
		Vector2(0, 920), Vector2(420, 860), Vector2(760, 900),
		Vector2(1120, 760), Vector2(1510, 790), Vector2(1900, 620),
		Vector2(2200, 590)
	])
	for index in range(trail_points.size() - 1):
		draw_line(trail_points[index], trail_points[index + 1], Color(0.48, 0.43, 0.30), 74.0, true)
		draw_line(trail_points[index], trail_points[index + 1], Color(0.58, 0.52, 0.36), 3.0, true)

	# Pond and shore.
	draw_circle(Vector2(1740, 1120), 185.0, Color(0.10, 0.22, 0.19))
	draw_circle(Vector2(1740, 1120), 165.0, Color(0.18, 0.43, 0.54))
	draw_arc(Vector2(1740, 1120), 165.0, 0.0, TAU, 96, Color(0.36, 0.66, 0.70), 4.0)

	# Stylized trees around the edges of the clearing.
	for row in range(5):
		for column in range(9):
			var tree_position: Vector2 = Vector2(110 + column * 245 + (row % 2) * 55, 90 + row * 300)
			if tree_position.distance_to(Vector2(1740, 1120)) < 260.0:
				continue
			if tree_position.distance_to(Vector2(920, 730)) < 250.0:
				continue
			draw_circle(tree_position + Vector2(0, 12), 34.0, Color(0.04, 0.11, 0.07, 0.45))
			draw_circle(tree_position, 38.0, Color(0.08, 0.20, 0.12))
			draw_circle(tree_position + Vector2(-9, -8), 25.0, Color(0.19, 0.37, 0.19))
			draw_circle(tree_position + Vector2(13, 4), 22.0, Color(0.14, 0.31, 0.16))

	# Small flowers and grass tufts.
	for index in range(42):
		var flower_position: Vector2 = Vector2(75 + (index * 137) % 2020, 75 + (index * 211) % 1340)
		if flower_position.distance_to(Vector2(1740, 1120)) > 205.0:
			draw_circle(flower_position, 3.0, Color(0.82, 0.79, 0.57, 0.8))


func _load_or_create_profile() -> void:
	var loaded: Dictionary = SaveServiceScript.load_profile()
	if loaded.get("ok", false):
		var profile: Dictionary = loaded.get("profile", {})
		team.load_data(profile.get("team", {}))
		player_name = str(profile.get("player_name", "Ranger"))
		current_location = str(profile.get("location", "Grove Edge"))
		encounter_count = int(profile.get("encounter_count", 0))
		next_instance_index = maxi(1, int(profile.get("next_instance_index", 1)))
		var saved_x: float = float(profile.get("player_x", 920.0))
		var saved_y: float = float(profile.get("player_y", 730.0))
		player.position = Vector2(clampf(saved_x, 30.0, WORLD_WIDTH - 30.0), clampf(saved_y, 30.0, WORLD_HEIGHT - 30.0))
		if team.get_active_creature().is_empty():
			_add_starter_if_needed()
		status_message = "Welcome back, %s. Your progress was restored." % player_name
	else:
		player.position = Vector2(920.0, 730.0)
		_add_starter_if_needed()
		status_message = "Welcome to Grove Edge. Your adventure has begun."


func _add_starter_if_needed() -> void:
	if not team.collection.is_empty():
		return
	var species: Dictionary = repository.get_creature("creature.mossbit")
	var starter: Dictionary = CreatureInstanceScript.create(species, 5, _next_instance_id())
	team.add_creature(starter)


func _next_instance_id() -> String:
	var new_id: String = "player_creature_%06d" % next_instance_index
	next_instance_index += 1
	return new_id


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_layer.add_child(root)

	var top_panel: PanelContainer = _make_panel()
	top_panel.anchor_left = 0.02
	top_panel.anchor_top = 0.02
	top_panel.anchor_right = 0.46
	top_panel.anchor_bottom = 0.17
	root.add_child(top_panel)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 4)
	top_panel.add_child(top_box)

	hud_title = _make_label("OPENMON  /  GROVE EDGE", 19, Color(0.82, 0.94, 0.87))
	top_box.add_child(hud_title)
	location_label = _make_label("Loading world...", 13, Color(0.69, 0.79, 0.73))
	top_box.add_child(location_label)

	var team_panel: PanelContainer = _make_panel()
	team_panel.anchor_left = 0.69
	team_panel.anchor_top = 0.02
	team_panel.anchor_right = 0.98
	team_panel.anchor_bottom = 0.22
	root.add_child(team_panel)
	var team_box := VBoxContainer.new()
	team_box.add_theme_constant_override("separation", 5)
	team_panel.add_child(team_box)
	team_label = _make_label("Your team", 14, Color(0.83, 0.91, 0.85))
	team_box.add_child(team_label)

	var team_actions := HBoxContainer.new()
	team_box.add_child(team_actions)
	team_actions.add_child(_make_button("Switch", _switch_world_creature))
	team_actions.add_child(_make_button("Rest", _rest_team))
	team_actions.add_child(_make_button("Save", _save_game))

	var bottom_panel: PanelContainer = _make_panel()
	bottom_panel.anchor_left = 0.02
	bottom_panel.anchor_top = 0.83
	bottom_panel.anchor_right = 0.98
	bottom_panel.anchor_bottom = 0.98
	root.add_child(bottom_panel)
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 3)
	bottom_panel.add_child(bottom_box)
	message_label = _make_label(status_message, 14, Color(0.91, 0.92, 0.84))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom_box.add_child(message_label)
	var controls_label := _make_label("Move: WASD / Arrow keys     •     Walk through grass to find creatures     •     Save: top-right", 11, Color(0.61, 0.72, 0.66))
	bottom_box.add_child(controls_label)

	battle_panel = _make_panel()
	battle_panel.anchor_left = 0.5
	battle_panel.anchor_top = 0.5
	battle_panel.anchor_right = 0.5
	battle_panel.anchor_bottom = 0.5
	battle_panel.offset_left = -270
	battle_panel.offset_top = -205
	battle_panel.offset_right = 270
	battle_panel.offset_bottom = 205
	battle_panel.visible = false
	battle_panel.z_index = 20
	root.add_child(battle_panel)

	var battle_box := VBoxContainer.new()
	battle_box.add_theme_constant_override("separation", 8)
	battle_panel.add_child(battle_box)
	battle_title = _make_label("A wild creature appeared!", 20, Color(0.90, 0.93, 0.82))
	battle_box.add_child(battle_title)
	battle_status_label = _make_label("", 13, Color(0.68, 0.84, 0.75))
	battle_box.add_child(battle_status_label)
	battle_log_label = _make_label("Choose your action.", 13, Color(0.88, 0.88, 0.82))
	battle_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_box.add_child(battle_log_label)

	battle_move_container = HBoxContainer.new()
	battle_move_container.add_theme_constant_override("separation", 6)
	battle_box.add_child(battle_move_container)
	battle_action_container = HBoxContainer.new()
	battle_action_container.add_theme_constant_override("separation", 6)
	battle_box.add_child(battle_action_container)


func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.065, 0.94)
	style.border_color = Color(0.28, 0.49, 0.39, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12.0
	style.content_margin_top = 9.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 9.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(92, 32)
	button.add_theme_font_size_override("font_size", 12)
	button.pressed.connect(callback)
	return button


func _refresh_hud() -> void:
	if not is_instance_valid(team_label):
		return

	location_label.text = "Location: %s   |   Encounters: %d" % [current_location, encounter_count]
	var active: Dictionary = team.get_active_creature()
	if active.is_empty():
		team_label.text = "TEAM  •  %d collected / %d in party\nNo able creature. Rest to recover." % [team.collection.size(), team.party_size()]
	else:
		var maximum: int = int(active.get("stats", {}).get("health", 1))
		team_label.text = "TEAM  •  %d collected / %d in party\n%s  Lv.%d   HP %d/%d" % [
			team.collection.size(),
			team.party_size(),
			str(active.get("nickname", "Creature")),
			int(active.get("level", 1)),
			int(active.get("current_health", 0)),
			maximum
		]
	message_label.text = status_message


func _start_random_encounter() -> void:
	if battle_session != null:
		return
	var table: Dictionary = repository.get_encounter_table("encounter.grove_edge")
	var encounter: Dictionary = encounter_service.roll_encounter(table)
	if encounter.is_empty():
		return

	var species: Dictionary = repository.get_creature(str(encounter.get("species_id", "")))
	var active: Dictionary = team.get_active_creature()
	if species.is_empty() or active.is_empty():
		status_message = "Your team needs to rest before exploring further."
		_refresh_hud()
		return

	encounter_count += 1
	var wild_id: String = "wild_encounter_%06d" % encounter_count
	var wild: Dictionary = CreatureInstanceScript.create(species, int(encounter.get("level", 1)), wild_id)
	battle_session = BattleSessionScript.new()
	var battle_result: Dictionary = battle_session.begin(active, wild, repository.moves, encounter_service.random_seed())
	if not battle_result.get("ok", false):
		battle_session = null
		return

	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	distance_since_encounter = 0.0
	battle_panel.visible = true
	battle_log_label.text = "A wild %s appeared! Choose a move or try to befriend it." % species.get("name", "creature")
	_refresh_battle_ui()
	_refresh_hud()


func _refresh_battle_ui() -> void:
	if battle_session == null:
		return

	battle_title.text = "Wild %s  •  Level %d" % [
		str(battle_session.wild.get("nickname", "Creature")),
		int(battle_session.wild.get("level", 1))
	]
	var wild_max: int = int(battle_session.wild.get("stats", {}).get("health", 1))
	var player_max: int = int(battle_session.player.get("stats", {}).get("health", 1))
	battle_status_label.text = "Wild HP %d/%d     |     %s HP %d/%d" % [
		int(battle_session.wild.get("current_health", 0)),
		wild_max,
		str(battle_session.player.get("nickname", "Your creature")),
		int(battle_session.player.get("current_health", 0)),
		player_max
	]

	for child in battle_move_container.get_children():
		battle_move_container.remove_child(child)
		child.queue_free()
	for move in battle_session.get_player_moves():
		var move_id: String = str(move.get("id", ""))
		var remaining: int = int(move.get("remaining_uses", 0))
		var move_button: Button = _make_button(
			"%s\n%d uses" % [str(move.get("name", move_id)), remaining],
			_on_player_move.bind(move_id)
		)
		move_button.disabled = remaining <= 0 or battle_session.status != "active"
		battle_move_container.add_child(move_button)

	for child in battle_action_container.get_children():
		battle_action_container.remove_child(child)
		child.queue_free()

	var capture_button: Button = _make_button("Befriend", _on_capture_pressed)
	capture_button.disabled = battle_session.status != "active"
	battle_action_container.add_child(capture_button)

	var current_id: String = str(battle_session.player.get("instance_id", ""))
	var next_creature: Dictionary = team.get_next_able_creature(current_id)
	var switch_button: Button = _make_button("Switch", _on_switch_pressed)
	switch_button.disabled = next_creature.is_empty() or battle_session.status != "active"
	battle_action_container.add_child(switch_button)
	var run_button: Button = _make_button("Run", _on_run_pressed)
	run_button.disabled = battle_session.status != "active"
	battle_action_container.add_child(run_button)


func _on_player_move(move_id: String) -> void:
	if battle_session == null:
		return
	var action: Dictionary = battle_session.use_player_move(move_id)
	if not action.get("ok", false):
		battle_log_label.text = "That move cannot be used."
		return

	battle_log_label.text = _format_battle_action(action)
	team.update_creature(battle_session.player)
	if battle_session.status == "won":
		_finish_battle("won")
		return

	_run_wild_turn()


func _on_capture_pressed() -> void:
	if battle_session == null:
		return
	var result: Dictionary = battle_session.try_capture()
	if not result.get("ok", false):
		return
	if result.get("captured", false):
		var captured: Dictionary = battle_session.wild.duplicate(true)
		captured["instance_id"] = _next_instance_id()
		var add_result: Dictionary = team.add_creature(captured)
		if add_result.get("ok", false):
			_finish_battle("captured")
		else:
			battle_session.status = "active"
			battle_log_label.text = "The creature was ready to join, but the collection could not accept it."
			_refresh_battle_ui()
	else:
		battle_log_label.text = "It resisted the bond (%d%% chance). The wild creature acts!" % int(result.get("chance", 0))
		_run_wild_turn()


func _on_run_pressed() -> void:
	if battle_session == null:
		return
	var result: Dictionary = battle_session.try_escape()
	if result.get("escaped", false):
		_finish_battle("escaped")
	else:
		battle_log_label.text = "You could not get away. The wild creature acts!"
		_run_wild_turn()


func _on_switch_pressed() -> void:
	if battle_session == null:
		return
	var current_id: String = str(battle_session.player.get("instance_id", ""))
	var next_creature: Dictionary = team.get_next_able_creature(current_id)
	if next_creature.is_empty():
		return
	team.update_creature(battle_session.player)
	team.set_active(str(next_creature.get("instance_id", "")))
	battle_session.set_player_creature(team.get_active_creature())
	battle_log_label.text = "You sent out %s. The wild creature gets a turn!" % battle_session.player.get("nickname", "your creature")
	_run_wild_turn()


func _run_wild_turn() -> void:
	if battle_session == null:
		return
	if battle_session.status != "active":
		if battle_session.status == "player_fainted":
			_handle_player_fainted()
		elif battle_session.status == "lost":
			_finish_battle("lost")
		return

	var action: Dictionary = battle_session.perform_wild_turn()
	team.update_creature(battle_session.player)
	if action.get("ok", false):
		battle_log_label.text = _format_battle_action(action)
	if battle_session.status == "player_fainted":
		_handle_player_fainted()
	elif battle_session.status == "lost":
		_finish_battle("lost")
	else:
		_save_game()
		_refresh_battle_ui()


func _handle_player_fainted() -> void:
	var fainted_name: String = str(battle_session.player.get("nickname", "Your creature"))
	team.update_creature(battle_session.player)
	var next_creature: Dictionary = team.get_next_able_creature(str(battle_session.player.get("instance_id", "")))
	if next_creature.is_empty():
		battle_session.status = "lost"
		_finish_battle("lost")
		return

	team.set_active(str(next_creature.get("instance_id", "")))
	battle_session.set_player_creature(team.get_active_creature())
	battle_log_label.text = "%s is exhausted. Go, %s!" % [fainted_name, battle_session.player.get("nickname", "next creature")]
	_save_game()
	_refresh_battle_ui()


func _format_battle_action(action: Dictionary) -> String:
	var actor_name: String = str(battle_session.player.get("nickname", "Your creature"))
	if str(action.get("actor", "")) == "wild":
		actor_name = str(battle_session.wild.get("nickname", "Wild creature"))
	if action.get("hit", false):
		return "%s used %s! It dealt %d damage." % [
			actor_name,
			str(action.get("move_name", "a move")),
			int(action.get("damage", 0))
		]
	return "%s used %s, but missed." % [actor_name, str(action.get("move_name", "a move"))]


func _finish_battle(outcome: String) -> void:
	if battle_session == null:
		return

	if outcome == "won":
		var winning_creature: Dictionary = battle_session.player
		var species: Dictionary = repository.get_creature(str(winning_creature.get("species_id", "")))
		var reward: int = 12 + int(battle_session.wild.get("level", 1)) * 8
		var updated: Dictionary = CreatureInstanceScript.grant_experience(winning_creature, reward, species)
		team.update_creature(updated)
		status_message = "%s won the encounter and gained %d experience." % [updated.get("nickname", "Your creature"), reward]
	elif outcome == "captured":
		status_message = "%s joined your collection!" % str(battle_session.wild.get("nickname", "The creature"))
	elif outcome == "escaped":
		status_message = "You returned safely to exploring Grove Edge."
	else:
		status_message = "Your team is exhausted. Use Rest before exploring again."

	battle_panel.visible = false
	battle_session = null
	player.set_physics_process(true)
	last_player_position = player.position
	distance_since_encounter = 0.0
	_save_game()
	_refresh_hud()


func _switch_world_creature() -> void:
	if battle_session != null:
		return
	var active: Dictionary = team.get_active_creature()
	if active.is_empty():
		status_message = "No healthy creature is available. Use Rest."
		_refresh_hud()
		return
	var next_creature: Dictionary = team.get_next_able_creature(str(active.get("instance_id", "")))
	if next_creature.is_empty():
		status_message = "There is no other healthy creature in your party."
	else:
		team.set_active(str(next_creature.get("instance_id", "")))
		status_message = "%s is now your active companion." % str(next_creature.get("nickname", "Your creature"))
	_save_game()
	_refresh_hud()


func _rest_team() -> void:
	if battle_session != null:
		return
	team.heal_party()
	status_message = "Your team has rested and recovered all health."
	_save_game()
	_refresh_hud()


func _save_game() -> void:
	if repository == null or team == null:
		return
	var profile: Dictionary = {
		"player_name": player_name,
		"location": current_location,
		"player_x": player.position.x,
		"player_y": player.position.y,
		"encounter_count": encounter_count,
		"next_instance_index": next_instance_index,
		"team": team.to_dict()
	}
	var result: Dictionary = SaveServiceScript.save_profile(profile)
	if result.get("ok", false):
		if is_instance_valid(message_label):
			message_label.text = status_message + "  •  Saved"
	else:
		push_warning("OpenMon save failed: %s" % result.get("reason", "unknown_error"))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
		get_tree().quit()
