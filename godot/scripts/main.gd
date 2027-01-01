extends Node2D

const WORLD_WIDTH: float = 5200.0
const WORLD_HEIGHT: float = 1500.0
const ENCOUNTER_DISTANCE: float = 115.0
const ENCOUNTER_CHANCE: float = 0.14

const DataRepositoryScript = preload("res://scripts/infrastructure/game_data_repository.gd")
const CreatureInstanceScript = preload("res://scripts/domain/creatures/creature_instance.gd")
const PlayerTeamScript = preload("res://scripts/domain/team/player_team.gd")
const EncounterServiceScript = preload("res://scripts/domain/encounters/encounter_service.gd")
const BattleSessionScript = preload("res://scripts/domain/battle/battle_session.gd")
const SaveServiceScript = preload("res://scripts/infrastructure/save_service.gd")
const QuestServiceScript = preload("res://scripts/domain/progression/quest_service.gd")
const InventoryServiceScript = preload("res://scripts/domain/inventory/inventory_service.gd")
const CreaturePortraitScript = preload("res://scripts/ui/creature_portrait.gd")
const LocalizationScript = preload("res://scripts/ui/localization.gd")
const SettingsServiceScript = preload("res://scripts/infrastructure/settings_service.gd")
const EchoBeaconServiceScript = preload("res://scripts/domain/progression/echo_beacon_service.gd")
const EvolutionServiceScript = preload("res://scripts/domain/creatures/evolution_service.gd")
const RegionAccessServiceScript = preload("res://scripts/domain/world/region_access_service.gd")
const MenuBackdropScript = preload("res://scripts/ui/menu_backdrop.gd")
const OpenMonTheme = preload("res://ui/openmon_theme.tres")
const OpenMonFont = preload("res://fonts/NunitoSans[YTLC,opsz,wdth,wght].ttf")
const WINDOW_RESOLUTIONS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1440, 810), Vector2i(1600, 900), Vector2i(1920, 1080)]

const ECHO_BEACONS = [
	{"id": "westroot", "position": Vector2(560.0, 480.0), "name": "Westroot Beacon"},
	{"id": "stillwater", "position": Vector2(1740.0, 1120.0), "name": "Stillwater Beacon"},
	{"id": "fernlight", "position": Vector2(3200.0, 410.0), "name": "Fernlight Beacon"}
]

const CAMPKEEPER_POSITION: Vector2 = Vector2(920.0, 600.0)
const FENKEEPER_POSITION: Vector2 = Vector2(4590.0, 770.0)
const FIELD_TONIC_ID: String = "item.field_tonic"
const BOND_SEED_ID: String = "item.bond_seed"
const FIELD_TONIC_COST: int = 20
const BOND_SEED_COST: int = 25

@onready var player: CharacterBody2D = $Player

var repository
var team
var encounter_service
var battle_session
var quest_service
var inventory_service
var echo_beacon_service
var evolution_service
var settings: Dictionary = {}
var has_existing_save: bool = false
var echo_reward_claimed: bool = false
var credits: int = 0
var capture_bonus: int = 0

var next_instance_index: int = 1
var encounter_count: int = 0
var player_name: String = "Ranger"
var current_location: String = "Grove Edge"
var distance_since_encounter: float = 0.0
var _autosave_elapsed: float = 0.0
var _moonfen_gate_hint_shown: bool = false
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
var journal_panel: PanelContainer
var journal_body_label: Label
var inventory_panel: PanelContainer
var inventory_body_label: Label
var context_hint_label: Label
var player_portrait: Control
var wild_portrait: Control
var settings_panel: PanelContainer
var title_panel: PanelContainer
var starter_panel: PanelContainer
var atlas_panel: PanelContainer
var atlas_body_label: Label
var language_option: OptionButton
var fullscreen_option: CheckButton
var volume_slider: HSlider
var resolution_option: OptionButton
var vsync_option: CheckButton
var ui_scale_option: OptionButton
var menu_backdrop: Control
var hud_panels: Array[Control] = []
var ui_root: Control


func _ready() -> void:
	settings = SettingsServiceScript.load_settings()
	LocalizationScript.set_language(str(settings.get("language", "ru")))
	_apply_display_settings()
	_apply_audio_settings()

	var world_camera: Camera2D = $Player/Camera2D
	world_camera.limit_left = 0
	world_camera.limit_top = 0
	world_camera.limit_right = int(WORLD_WIDTH)
	world_camera.limit_bottom = int(WORLD_HEIGHT)

	repository = DataRepositoryScript.new()
	team = PlayerTeamScript.new()
	encounter_service = EncounterServiceScript.new()
	encounter_service.set_seed(Time.get_ticks_usec())
	quest_service = QuestServiceScript.new()
	inventory_service = InventoryServiceScript.new()
	echo_beacon_service = EchoBeaconServiceScript.new()
	evolution_service = EvolutionServiceScript.new()

	var load_result: Dictionary = repository.load_all()
	if not load_result.get("ok", false):
		status_message = _tr("Game data error: ") + str(load_result.get("errors", []))
		push_error(status_message)
		_build_ui()
		_refresh_hud()
		return

	quest_service.configure(repository.quests)
	inventory_service.configure(repository.items)
	_load_or_create_profile()
	_build_ui()
	_show_title_screen()
	last_player_position = player.position
	_refresh_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_menu") and battle_session == null:
		if settings_panel != null and settings_panel.visible:
			_close_settings()
		elif journal_panel != null and journal_panel.visible:
			_close_overlays()
		elif inventory_panel != null and inventory_panel.visible:
			_close_overlays()
		elif atlas_panel != null and atlas_panel.visible:
			_close_overlays()
		elif title_panel == null or not title_panel.visible:
			_open_settings()
		return

	if title_panel != null and title_panel.visible:
		return
	if settings_panel != null and settings_panel.visible:
		return
	if battle_session != null or repository == null or repository.creatures.is_empty():
		return

	if journal_panel != null and journal_panel.visible:
		return
	if inventory_panel != null and inventory_panel.visible:
		return
	if atlas_panel != null and atlas_panel.visible:
		return
	if starter_panel != null and starter_panel.visible:
		return
	if Input.is_action_just_pressed("atlas"):
		_toggle_atlas()
		return
	if Input.is_action_just_pressed("journal"):
		_toggle_journal()
		return
	if Input.is_action_just_pressed("inventory"):
		_toggle_inventory()
		return
	if Input.is_action_just_pressed("interact"):
		if player.position.distance_to(CAMPKEEPER_POSITION) <= 92.0:
			_interact_campkeeper()
		elif player.position.distance_to(FENKEEPER_POSITION) <= 104.0 and current_location == "Moonfen Marsh":
			_interact_fenkeeper()
		else:
			var beacon_id: String = _nearest_beacon_id()
			if not beacon_id.is_empty():
				_interact_echo_beacon(beacon_id)

	if context_hint_label != null:
		var near_campkeeper: bool = player.position.distance_to(CAMPKEEPER_POSITION) <= 92.0
		var near_fenkeeper: bool = player.position.distance_to(FENKEEPER_POSITION) <= 104.0 and current_location == "Moonfen Marsh"
		var nearby_beacon: String = _nearest_beacon_id()
		context_hint_label.visible = near_campkeeper or near_fenkeeper or not nearby_beacon.is_empty()
		if near_campkeeper:
			context_hint_label.text = _tr("Press E to speak with Nara")
		elif near_fenkeeper:
			context_hint_label.text = _tr("Press E to rest with Yara")
		elif not nearby_beacon.is_empty():
			context_hint_label.text = _tr("Press E to listen to the beacon")

	_autosave_elapsed += delta
	if _autosave_elapsed >= 20.0:
		_autosave_elapsed = 0.0
		_save_game()

	var current_position: Vector2 = player.position
	var moonfen_unlocked: bool = RegionAccessServiceScript.is_moonfen_unlocked(echo_beacon_service.discovered_ids.size(), quest_service.completed_ids.has("quest.new_form"))
	if current_position.x >= RegionAccessServiceScript.MOONFEN_START_X and not moonfen_unlocked:
		player.position.x = RegionAccessServiceScript.MOONFEN_START_X - 18.0
		player.velocity.x = 0.0
		current_position = player.position
		if not _moonfen_gate_hint_shown:
			status_message = _tr("The Moonfen causeway opens after the three beacons sing and Nara records your companion's awakening.")
			_refresh_hud()
			_moonfen_gate_hint_shown = true
	elif current_position.x < RegionAccessServiceScript.MOONFEN_START_X - 80.0:
		_moonfen_gate_hint_shown = false
	var next_location: String = RegionAccessServiceScript.location_for_x(current_position.x, echo_beacon_service.discovered_ids.size(), quest_service.completed_ids.has("quest.new_form"))
	if current_location != next_location:
		current_location = next_location
		status_message = _tr("You arrived at %s.") % _location_name(current_location)
		_refresh_hud()
		if current_location == "Moonfen Marsh":
			_record_quest_event("visit_region")
	distance_since_encounter += current_position.distance_to(last_player_position)
	last_player_position = current_position

	if distance_since_encounter >= ENCOUNTER_DISTANCE:
		distance_since_encounter = 0.0
		if encounter_service.should_trigger(ENCOUNTER_CHANCE):
			_start_random_encounter()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(WORLD_WIDTH, WORLD_HEIGHT)), Color("#263b2d"), true)
	for band in range(15):
		var band_y: float = float(band) * WORLD_HEIGHT / 15.0
		var shade: Color = Color("#2a4533").lerp(Color("#1e352c"), float(band) / 15.0)
		draw_rect(Rect2(0, band_y, WORLD_WIDTH, WORLD_HEIGHT / 15.0 + 1.0), shade, true)
	for patch in range(42):
		var patch_position := Vector2(45 + (patch * 271) % 3690, 40 + (patch * 193) % 1390)
		var patch_color: Color = Color("#35543a") if patch % 2 == 0 else Color("#304b35")
		draw_circle(patch_position, 34.0 + float(patch % 5) * 7.0, Color(patch_color.r, patch_color.g, patch_color.b, 0.23))
	draw_rect(Rect2(Vector2(3860.0, 0.0), Vector2(1340.0, WORLD_HEIGHT)), Color("#263c3a"), true)
	for marsh_band in range(9):
		var marsh_y: float = float(marsh_band) * WORLD_HEIGHT / 9.0
		draw_rect(Rect2(Vector2(3860.0, marsh_y), Vector2(1340.0, WORLD_HEIGHT / 9.0 + 1.0)), Color("#294443").lerp(Color("#203638"), float(marsh_band) / 9.0), true)
	for blade in range(360):
		var grass_position := Vector2(18 + (blade * 149) % 3760, 22 + (blade * 239) % 1450)
		if grass_position.x >= 3860.0 or grass_position.distance_to(Vector2(1740, 1120)) < 205.0 or grass_position.distance_to(Vector2(2950, 1150)) < 220.0:
			continue
		var grass_tone: Color = Color("#8da96a", 0.50) if blade % 3 == 0 else Color("#668d58", 0.56)
		draw_line(grass_position, grass_position + Vector2(-4, -10 - (blade % 5)), grass_tone, 2.0, true)
		if blade % 4 == 0:
			draw_line(grass_position + Vector2(3, 0), grass_position + Vector2(7, -8), Color("#a3b87a", 0.38), 1.5, true)
	var trail_points := PackedVector2Array([
		Vector2(-20, 922), Vector2(420, 862), Vector2(760, 902),
		Vector2(1120, 762), Vector2(1510, 792), Vector2(1900, 622),
		Vector2(2200, 592), Vector2(2460, 692), Vector2(2810, 612),
		Vector2(3180, 762), Vector2(3500, 692), Vector2(3820, 722), Vector2(4050, 760), Vector2(4350, 690), Vector2(4700, 820), Vector2(5140, 760)
	])
	for index in range(trail_points.size() - 1):
		draw_line(trail_points[index] + Vector2(0, 9), trail_points[index + 1] + Vector2(0, 9), Color("#15291e", 0.34), 122.0, true)
		draw_line(trail_points[index], trail_points[index + 1], Color("#716344"), 116.0, true)
		draw_line(trail_points[index], trail_points[index + 1], Color("#9b8760"), 98.0, true)
		draw_line(trail_points[index], trail_points[index + 1], Color("#b09a6b", 0.54), 2.0, true)
	_draw_pond(Vector2(1740, 1120), 180.0, Color("#3d8290"))
	_draw_pond(Vector2(2950, 1150), 198.0, Color("#347984"))
	for row in range(5):
		for column in range(9):
			var tree_position := Vector2(110 + column * 245 + (row % 2) * 55, 90 + row * 300)
			if tree_position.distance_to(Vector2(1740, 1120)) < 265.0 or tree_position.distance_to(Vector2(920, 730)) < 265.0:
				continue
			_draw_tree(tree_position, 0.82 + float((row + column) % 3) * 0.12, (row + column) % 4)
	for row in range(5):
		for column in range(7):
			var forest_position := Vector2(2320 + column * 225 + (row % 2) * 50, 100 + row * 290)
			if forest_position.distance_to(Vector2(2950, 1150)) < 252.0:
				continue
			_draw_tree(forest_position, 1.0 + float((row + column) % 3) * 0.13, (row + column + 1) % 4)
	for index in range(76):
		var fern_position := Vector2(2260 + (index * 113) % 1480, 75 + (index * 179) % 1330)
		draw_line(fern_position, fern_position + Vector2(-8, -16), Color("#739c68", 0.70), 2.4, true)
		draw_line(fern_position, fern_position + Vector2(0, -21), Color("#9db47a", 0.68), 2.4, true)
		draw_line(fern_position, fern_position + Vector2(9, -15), Color("#638d60", 0.72), 2.4, true)
	for flower_index in range(74):
		var flower_position := Vector2(75 + (flower_index * 137) % 2020, 75 + (flower_index * 211) % 1340)
		if flower_position.distance_to(Vector2(1740, 1120)) > 205.0:
			_draw_flower(flower_position, flower_index % 4)
	for stone_index in range(32):
		var stone_position := Vector2(120 + (stone_index * 311) % 3650, 100 + (stone_index * 173) % 1300)
		if stone_position.distance_to(Vector2(920, 620)) > 280.0:
			draw_circle(stone_position + Vector2(2, 4), 8.0, Color("#15251e", 0.35))
			draw_circle(stone_position, 7.0, Color("#7d8870", 0.74))
			draw_arc(stone_position + Vector2(-1, -1), 5.0, PI, TAU, 16, Color("#bdc0a0", 0.45), 1.3)
	draw_rect(Rect2(Vector2(1630, 1094), Vector2(220, 42)), Color("#352a1e"), true)
	draw_rect(Rect2(Vector2(1634, 1092), Vector2(212, 34)), Color("#926f45"), true)
	for plank in range(9):
		draw_line(Vector2(1644 + plank * 24, 1094), Vector2(1644 + plank * 24, 1128), Color("#d0a873", 0.78), 3.0, true)
	draw_line(Vector2(1630, 1091), Vector2(1850, 1091), Color("#d9bd87"), 4.0, true)
	for beacon in ECHO_BEACONS:
		_draw_beacon(beacon["position"], echo_beacon_service != null and echo_beacon_service.is_discovered(str(beacon["id"])))
	_draw_field_station()
	_draw_moonfen_environment()
	if OpenMonFont != null:
		draw_string(OpenMonFont, Vector2(220, 210), _tr("Grove Edge").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#c4d9ac", 0.90))
		draw_string(OpenMonFont, Vector2(2500, 210), _tr("Fernwood Trail").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#a5c9c4", 0.90))
		draw_string(OpenMonFont, Vector2(4100, 210), _tr("Moonfen Marsh").to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("#a9c5c2", 0.92))


func _draw_moonfen_environment() -> void:
	_draw_pond(Vector2(4200.0, 390.0), 154.0, Color("#376f78"))
	_draw_pond(Vector2(4870.0, 1115.0), 188.0, Color("#285e67"))
	_draw_pond(Vector2(4460.0, 1260.0), 88.0, Color("#3d7775"))
	for tree_index in range(9):
		var willow_position := Vector2(3950.0 + float((tree_index * 151) % 1190), 110.0 + float((tree_index * 197) % 1220))
		if willow_position.distance_to(Vector2(4200.0, 390.0)) < 188.0 or willow_position.distance_to(Vector2(4870.0, 1115.0)) < 220.0:
			continue
		_draw_marsh_willow(willow_position, 0.78 + float(tree_index % 3) * 0.12)
	for reed_index in range(112):
		var reed_position := Vector2(3890.0 + float((reed_index * 113) % 1290), 35.0 + float((reed_index * 181) % 1420))
		if reed_position.distance_to(Vector2(4200.0, 390.0)) < 180.0 or reed_position.distance_to(Vector2(4870.0, 1115.0)) < 216.0:
			continue
		var reed_height: float = 12.0 + float(reed_index % 5) * 3.0
		draw_line(reed_position, reed_position + Vector2(-4.0, -reed_height), Color("#8da77a", 0.72), 2.2, true)
		draw_line(reed_position, reed_position + Vector2(2.0, -reed_height - 5.0), Color("#b1b886", 0.68), 2.0, true)
		if reed_index % 3 == 0:
			draw_line(reed_position + Vector2(2.0, -reed_height - 5.0), reed_position + Vector2(3.0, -reed_height - 13.0), Color("#b28a5d", 0.82), 2.6, true)
	for plank_index in range(17):
		var plank_x: float = 3890.0 + float(plank_index) * 76.0
		var plank_y: float = 744.0 + sin(float(plank_index) * 0.42) * 22.0
		draw_rect(Rect2(Vector2(plank_x, plank_y), Vector2(68.0, 18.0)), Color("#604a35"), true)
		draw_line(Vector2(plank_x + 5.0, plank_y + 2.0), Vector2(plank_x + 60.0, plank_y + 2.0), Color("#c29d69", 0.72), 2.0, true)
	_draw_fenkeeper_station()


func _draw_marsh_willow(position: Vector2, tree_scale: float) -> void:
	draw_circle(position + Vector2(8.0, 24.0 * tree_scale), 33.0 * tree_scale, Color("#0d2424", 0.35))
	draw_line(position, position + Vector2(0.0, -54.0 * tree_scale), Color("#665542"), 10.0 * tree_scale, true)
	for branch in range(5):
		var offset: float = float(branch - 2) * 13.0 * tree_scale
		draw_line(position + Vector2(0.0, -36.0 * tree_scale), position + Vector2(offset, -76.0 * tree_scale), Color("#80684a"), 3.0 * tree_scale, true)
		draw_line(position + Vector2(offset, -76.0 * tree_scale), position + Vector2(offset - 4.0, -46.0 * tree_scale), Color("#7d9a79", 0.82), 2.0 * tree_scale, true)
	draw_circle(position + Vector2(-12.0, -70.0 * tree_scale), 29.0 * tree_scale, Color("#2d6258", 0.92))
	draw_circle(position + Vector2(14.0, -64.0 * tree_scale), 26.0 * tree_scale, Color("#3b7566", 0.88))
	draw_circle(position + Vector2(0.0, -91.0 * tree_scale), 22.0 * tree_scale, Color("#63876c", 0.84))
	draw_circle(position + Vector2(18.0, -83.0 * tree_scale), 4.0 * tree_scale, Color("#c3d49a", 0.72))


func _draw_fenkeeper_station() -> void:
	draw_rect(Rect2(Vector2(4490.0, 680.0), Vector2(178.0, 100.0)), Color("#263b36"))
	draw_rect(Rect2(Vector2(4502.0, 690.0), Vector2(154.0, 87.0)), Color("#765c42"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(4478.0, 694.0), Vector2(4580.0, 624.0), Vector2(4684.0, 694.0),
		Vector2(4668.0, 706.0), Vector2(4580.0, 653.0), Vector2(4494.0, 706.0)
	]), Color("#354f49"))
	draw_rect(Rect2(Vector2(4558.0, 724.0), Vector2(42.0, 53.0)), Color("#3d3830"))
	draw_rect(Rect2(Vector2(4564.0, 730.0), Vector2(30.0, 38.0)), Color("#d9b879", 0.75))
	draw_circle(Vector2(4580.0, 697.0), 15.0, Color("#efd3a1", 0.13))
	draw_circle(Vector2(4580.0, 697.0), 6.0, Color("#e8cb83"))
	for dock_index in range(8):
		draw_rect(Rect2(Vector2(4440.0 + float(dock_index) * 42.0, 794.0), Vector2(38.0, 12.0)), Color("#8d704d"))
	draw_circle(FENKEEPER_POSITION + Vector2(0.0, 22.0), 16.0, Color("#102b29", 0.48))
	draw_rect(Rect2(FENKEEPER_POSITION + Vector2(-12.0, -1.0), Vector2(24.0, 36.0)), Color("#527b72"))
	draw_line(FENKEEPER_POSITION + Vector2(-3.0, 3.0), FENKEEPER_POSITION + Vector2(12.0, 13.0), Color("#d6bf83"), 4.0, true)
	draw_circle(FENKEEPER_POSITION + Vector2(0.0, -17.0), 12.0, Color("#d5a77f"))
	draw_arc(FENKEEPER_POSITION + Vector2(0.0, -20.0), 13.0, PI, TAU, 22, Color("#463b32"), 4.0, true)
	draw_circle(FENKEEPER_POSITION + Vector2(0.0, -32.0), 5.0, Color("#a9b98a"))


func _draw_pond(center: Vector2, radius: float, water_color: Color) -> void:
	draw_circle(center + Vector2(0, 12), radius + 16.0, Color("#102820", 0.48))
	draw_circle(center, radius + 9.0, Color("#62775c"))
	draw_circle(center, radius, water_color)
	draw_circle(center + Vector2(-32, -40), radius * 0.70, Color("#79b5b4", 0.14))
	draw_arc(center, radius * 0.80, 0.0, TAU, 96, Color("#acd5c7", 0.55), 3.0, true)
	draw_arc(center + Vector2(-8, 4), radius * 0.58, 0.0, TAU, 96, Color("#b7e0ce", 0.34), 2.0, true)
	for ripple in range(5):
		var ripple_y: float = center.y - 66.0 + float(ripple) * 29.0
		draw_line(Vector2(center.x - 52.0 + ripple * 8.0, ripple_y), Vector2(center.x + 38.0 + ripple * 7.0, ripple_y), Color("#d1e8cc", 0.36), 2.0, true)
	draw_circle(center + Vector2(-44, -30), 5.0, Color("#e0e8c7", 0.74))


func _draw_tree(position: Vector2, tree_scale: float, variant: int) -> void:
	var shadow := position + Vector2(4.0, 20.0 * tree_scale)
	draw_set_transform(shadow, 0.0, Vector2(1.48 * tree_scale, 0.46 * tree_scale))
	draw_circle(Vector2.ZERO, 36.0, Color("#081a12", 0.40))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(position + Vector2(0, 18.0 * tree_scale), position + Vector2(0, -45.0 * tree_scale), Color("#604a31"), 12.0 * tree_scale, true)
	draw_line(position + Vector2(-2, -4.0 * tree_scale), position + Vector2(-22.0 * tree_scale, -28.0 * tree_scale), Color("#80613a"), 5.0 * tree_scale, true)
	var base: Color = Color("#254c34") if variant % 2 == 0 else Color("#1d493f")
	var highlight: Color = Color("#4c7850") if variant % 2 == 0 else Color("#367063")
	draw_circle(position + Vector2(-4, -43.0 * tree_scale), 42.0 * tree_scale, Color("#132f22"))
	draw_circle(position + Vector2(-13.0 * tree_scale, -53.0 * tree_scale), 35.0 * tree_scale, base)
	draw_circle(position + Vector2(17.0 * tree_scale, -42.0 * tree_scale), 31.0 * tree_scale, base.darkened(0.08))
	draw_circle(position + Vector2(-25.0 * tree_scale, -28.0 * tree_scale), 24.0 * tree_scale, highlight)
	draw_circle(position + Vector2(7.0 * tree_scale, -66.0 * tree_scale), 22.0 * tree_scale, highlight.lightened(0.08))
	draw_arc(position + Vector2(-10.0 * tree_scale, -54.0 * tree_scale), 30.0 * tree_scale, PI, TAU * 0.95, 32, Color("#99b878", 0.40), 2.0 * tree_scale, true)
	if variant == 1:
		draw_circle(position + Vector2(25.0 * tree_scale, -66.0 * tree_scale), 7.0 * tree_scale, Color("#dfbd76", 0.88))


func _draw_flower(position: Vector2, variant: int) -> void:
	var petal_color: Color = Color("#e8d59b") if variant % 2 == 0 else Color("#dcaab0")
	for petal in range(4):
		var angle: float = float(petal) * PI * 0.5
		var offset := Vector2(cos(angle), sin(angle)) * 4.0
		draw_circle(position + offset, 2.8, petal_color)
	draw_circle(position, 2.2, Color("#c6a85b"))


func _draw_beacon(position: Vector2, discovered: bool) -> void:
	var glow: Color = Color("#8be0bd", 0.12) if not discovered else Color("#edcd84", 0.18)
	draw_circle(position, 94.0, glow)
	draw_circle(position, 72.0, Color("#6aab8a", 0.09))
	draw_arc(position, 68.0, 0.0, TAU, 72, Color("#a9e3c7", 0.52), 3.0, true)
	draw_circle(position + Vector2(0, 22), 34.0, Color("#142a22"))
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(-22, 38), position + Vector2(-20, -38),
		position + Vector2(-12, -55), position + Vector2(12, -55),
		position + Vector2(20, -38), position + Vector2(22, 38)
	]), Color("#526e5d"))
	draw_rect(Rect2(position + Vector2(-19, -15), Vector2(38, 11)), Color("#78977a"))
	draw_rect(Rect2(position + Vector2(-25, 37), Vector2(50, 9)), Color("#9a8b64"))
	draw_circle(position + Vector2(0, -58), 11.0, Color("#b3f0d7") if not discovered else Color("#f0d28a"))
	draw_circle(position + Vector2(0, -58), 5.0, Color("#f4ffdf"))


func _draw_field_station() -> void:
	draw_rect(Rect2(Vector2(805, 544), Vector2(232, 114)), Color("#342a1e"))
	draw_rect(Rect2(Vector2(816, 552), Vector2(210, 98)), Color("#8f6941"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(790, 558), Vector2(922, 486), Vector2(1054, 558),
		Vector2(1038, 574), Vector2(922, 516), Vector2(806, 574)
	]), Color("#4a5f45"))
	draw_rect(Rect2(Vector2(842, 577), Vector2(48, 73)), Color("#503a2a"))
	draw_rect(Rect2(Vector2(849, 584), Vector2(34, 66)), Color("#b18a57"))
	draw_rect(Rect2(Vector2(924, 576), Vector2(67, 45)), Color("#445b4a"))
	draw_rect(Rect2(Vector2(933, 584), Vector2(50, 37)), Color("#edc88a"))
	draw_rect(Rect2(Vector2(808, 660), Vector2(228, 7)), Color("#c29a62"))
	for post in range(6):
		var x: float = 795.0 + post * 44.0
		draw_line(Vector2(x, 650), Vector2(x, 684), Color("#9c845b"), 5.0, true)
	draw_line(Vector2(795, 664), Vector2(1015, 664), Color("#c1a06b"), 4.0, true)
	draw_circle(CAMPKEEPER_POSITION + Vector2(0, 24), 18.0, Color("#10271e", 0.55))
	draw_rect(Rect2(CAMPKEEPER_POSITION + Vector2(-13, -2), Vector2(26, 40)), Color("#bd8752"))
	draw_rect(Rect2(CAMPKEEPER_POSITION + Vector2(-14, 14), Vector2(28, 7)), Color("#557e60"))
	draw_circle(CAMPKEEPER_POSITION + Vector2(0, -16), 14.0, Color("#e8bb91"))
	draw_arc(CAMPKEEPER_POSITION + Vector2(0, -18), 14.0, PI, TAU, 22, Color("#4d3626"), 5.0, true)
	draw_rect(Rect2(CAMPKEEPER_POSITION + Vector2(-15, -31), Vector2(30, 7)), Color("#45664b"))


func _load_or_create_profile() -> void:
	var loaded: Dictionary = SaveServiceScript.load_profile()
	has_existing_save = bool(loaded.get("ok", false))
	if loaded.get("ok", false):
		var profile: Dictionary = loaded.get("profile", {})
		echo_beacon_service.load_data(profile.get("echo_beacons", {}))
		echo_reward_claimed = bool(profile.get("echo_reward_claimed", false))
		team.load_data(profile.get("team", {}))
		for creature_index in range(team.collection.size()):
			var legacy_creature: Dictionary = team.collection[creature_index]
			var legacy_species: Dictionary = repository.get_creature(str(legacy_creature.get("species_id", "")))
			team.collection[creature_index] = CreatureInstanceScript.migrate_legacy(legacy_creature, legacy_species)
		quest_service.load_data(profile.get("quests", {}))
		inventory_service.load_data(profile.get("inventory", {}))
		credits = maxi(0, int(profile.get("credits", 0)))
		if not profile.has("inventory"):
			inventory_service.add(FIELD_TONIC_ID, 2)
			inventory_service.add(BOND_SEED_ID, 1)
		player_name = str(profile.get("player_name", "Ranger"))
		current_location = str(profile.get("location", "Grove Edge"))
		encounter_count = int(profile.get("encounter_count", 0))
		next_instance_index = maxi(1, int(profile.get("next_instance_index", 1)))
		var saved_x: float = float(profile.get("player_x", 920.0))
		var saved_y: float = float(profile.get("player_y", 730.0))
		player.position = Vector2(clampf(saved_x, 30.0, WORLD_WIDTH - 30.0), clampf(saved_y, 30.0, WORLD_HEIGHT - 30.0))
		if team.get_active_creature().is_empty():
			_add_starter_if_needed()
		status_message = _tr("Welcome back, %s. Your progress was restored.") % player_name
	else:
		player.position = Vector2(920.0, 730.0)
		credits = 0
		inventory_service.add(FIELD_TONIC_ID, 3)
		inventory_service.add(BOND_SEED_ID, 2)
		status_message = _tr("Welcome to Grove Edge. Find Nara at the field station to begin your first task.")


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
	ui_root = root
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	root.theme = OpenMonTheme
	root.resized.connect(_apply_ui_scale)
	ui_layer.add_child(root)
	menu_backdrop = Control.new()
	menu_backdrop.set_script(MenuBackdropScript)
	menu_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_backdrop.visible = false
	root.add_child(menu_backdrop)

	var top_panel: PanelContainer = _make_panel()
	top_panel.anchor_left = 0.02
	top_panel.anchor_top = 0.02
	top_panel.anchor_right = 0.46
	top_panel.anchor_bottom = 0.17
	root.add_child(top_panel)
	hud_panels.append(top_panel)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 4)
	top_panel.add_child(top_box)

	hud_title = _make_label("OPENMON  /  " + _location_name("Grove Edge").to_upper(), 19, Color(0.82, 0.94, 0.87))
	top_box.add_child(hud_title)
	location_label = _make_label(_tr("Loading world..."), 13, Color(0.69, 0.79, 0.73))
	top_box.add_child(location_label)

	var team_panel: PanelContainer = _make_panel()
	team_panel.anchor_left = 0.69
	team_panel.anchor_top = 0.02
	team_panel.anchor_right = 0.98
	team_panel.anchor_bottom = 0.30
	root.add_child(team_panel)
	hud_panels.append(team_panel)
	var team_box := VBoxContainer.new()
	team_box.add_theme_constant_override("separation", 5)
	team_panel.add_child(team_box)
	team_label = _make_label(_tr("Your team"), 14, Color(0.83, 0.91, 0.85))
	team_box.add_child(team_label)

	var team_actions := HBoxContainer.new()
	team_box.add_child(team_actions)
	team_actions.add_child(_make_button(_tr("Switch"), _switch_world_creature))
	team_actions.add_child(_make_button(_tr("Rest"), _rest_team))
	team_actions.add_child(_make_button(_tr("Save"), _save_game))
	var menu_actions := HBoxContainer.new()
	menu_actions.add_theme_constant_override("separation", 6)
	team_box.add_child(menu_actions)
	menu_actions.add_child(_make_button(_tr("Journal [J]"), _toggle_journal))
	menu_actions.add_child(_make_button(_tr("Pack [I]"), _toggle_inventory))
	var utility_actions := HBoxContainer.new()
	utility_actions.add_theme_constant_override("separation", 6)
	team_box.add_child(utility_actions)
	utility_actions.add_child(_make_button(_tr("Atlas [K]"), _toggle_atlas))
	utility_actions.add_child(_make_button(_tr("Settings"), _open_settings))

	var bottom_panel: PanelContainer = _make_panel()
	bottom_panel.anchor_left = 0.02
	bottom_panel.anchor_top = 0.83
	bottom_panel.anchor_right = 0.98
	bottom_panel.anchor_bottom = 0.98
	root.add_child(bottom_panel)
	hud_panels.append(bottom_panel)
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 3)
	bottom_panel.add_child(bottom_box)
	message_label = _make_label(status_message, 14, Color(0.91, 0.92, 0.84))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom_box.add_child(message_label)
	var controls_label := _make_label(_tr("Move: WASD / Arrows    •    E: interact    •    J: journal    •    I: pack    •    Esc: settings"), 11, Color(0.61, 0.72, 0.66))
	bottom_box.add_child(controls_label)
	context_hint_label = _make_label(_tr("Press E to speak with Nara"), 12, Color(0.91, 0.78, 0.44))
	context_hint_label.visible = false
	bottom_box.add_child(context_hint_label)

	battle_panel = _make_panel()
	battle_panel.anchor_left = 0.5
	battle_panel.anchor_top = 0.5
	battle_panel.anchor_right = 0.5
	battle_panel.anchor_bottom = 0.5
	battle_panel.offset_left = -340
	battle_panel.offset_top = -235
	battle_panel.offset_right = 340
	battle_panel.offset_bottom = 235
	battle_panel.visible = false
	battle_panel.z_index = 20
	root.add_child(battle_panel)

	var battle_box := VBoxContainer.new()
	battle_box.add_theme_constant_override("separation", 8)
	battle_panel.add_child(battle_box)
	battle_title = _make_label(_tr("A wild creature appeared!"), 20, Color(0.90, 0.93, 0.82))
	battle_box.add_child(battle_title)

	var portrait_row := HBoxContainer.new()
	portrait_row.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait_row.add_theme_constant_override("separation", 18)
	battle_box.add_child(portrait_row)
	player_portrait = Control.new()
	player_portrait.set_script(CreaturePortraitScript)
	player_portrait.custom_minimum_size = Vector2(285, 145)
	portrait_row.add_child(player_portrait)
	wild_portrait = Control.new()
	wild_portrait.set_script(CreaturePortraitScript)
	wild_portrait.custom_minimum_size = Vector2(285, 145)
	portrait_row.add_child(wild_portrait)

	battle_status_label = _make_label("", 13, Color(0.68, 0.84, 0.75))
	battle_box.add_child(battle_status_label)
	battle_log_label = _make_label(_tr("Choose your action."), 13, Color(0.88, 0.88, 0.82))
	battle_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_box.add_child(battle_log_label)

	battle_move_container = HBoxContainer.new()
	battle_move_container.add_theme_constant_override("separation", 6)
	battle_box.add_child(battle_move_container)
	battle_action_container = HBoxContainer.new()
	battle_action_container.add_theme_constant_override("separation", 6)
	battle_box.add_child(battle_action_container)

	journal_panel = _make_panel()
	journal_panel.anchor_left = 0.5
	journal_panel.anchor_top = 0.5
	journal_panel.anchor_right = 0.5
	journal_panel.anchor_bottom = 0.5
	journal_panel.offset_left = -290
	journal_panel.offset_top = -205
	journal_panel.offset_right = 290
	journal_panel.offset_bottom = 205
	journal_panel.visible = false
	journal_panel.z_index = 30
	root.add_child(journal_panel)
	var journal_box := VBoxContainer.new()
	journal_box.add_theme_constant_override("separation", 10)
	journal_panel.add_child(journal_box)
	journal_box.add_child(_make_label(_tr("FIELD JOURNAL"), 20, Color(0.90, 0.93, 0.82)))
	journal_body_label = _make_label("", 14, Color(0.78, 0.86, 0.80))
	journal_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_body_label.custom_minimum_size = Vector2(540, 270)
	journal_box.add_child(journal_body_label)
	journal_box.add_child(_make_button(_tr("Close"), _close_overlays))

	inventory_panel = _make_panel()
	inventory_panel.anchor_left = 0.5
	inventory_panel.anchor_top = 0.5
	inventory_panel.anchor_right = 0.5
	inventory_panel.anchor_bottom = 0.5
	inventory_panel.offset_left = -260
	inventory_panel.offset_top = -185
	inventory_panel.offset_right = 260
	inventory_panel.offset_bottom = 185
	inventory_panel.visible = false
	inventory_panel.z_index = 30
	root.add_child(inventory_panel)
	var inventory_box := VBoxContainer.new()
	inventory_box.add_theme_constant_override("separation", 10)
	inventory_panel.add_child(inventory_box)
	inventory_box.add_child(_make_label(_tr("TRAIL PACK"), 20, Color(0.90, 0.93, 0.82)))
	inventory_body_label = _make_label("", 14, Color(0.78, 0.86, 0.80))
	inventory_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_body_label.custom_minimum_size = Vector2(480, 210)
	inventory_box.add_child(inventory_body_label)
	inventory_box.add_child(_make_button(_tr("Use Field Tonic"), _on_field_tonic_pressed))
	inventory_box.add_child(_make_button(_tr("Buy Field Tonic · %d credits") % FIELD_TONIC_COST, _on_buy_tonic_pressed))
	inventory_box.add_child(_make_button(_tr("Buy Bond Seed · %d credits") % BOND_SEED_COST, _on_buy_seed_pressed))
	inventory_box.add_child(_make_button(_tr("Close"), _close_overlays))

	atlas_panel = _make_panel()
	atlas_panel.anchor_left = 0.5
	atlas_panel.anchor_top = 0.5
	atlas_panel.anchor_right = 0.5
	atlas_panel.anchor_bottom = 0.5
	atlas_panel.offset_left = -300
	atlas_panel.offset_top = -245
	atlas_panel.offset_right = 300
	atlas_panel.offset_bottom = 245
	atlas_panel.visible = false
	atlas_panel.z_index = 32
	root.add_child(atlas_panel)
	var atlas_box := VBoxContainer.new()
	atlas_box.add_theme_constant_override("separation", 8)
	atlas_panel.add_child(atlas_box)
	atlas_box.add_child(_make_label(_tr("CREATURE ATLAS"), 20, Color(0.90, 0.93, 0.82)))
	atlas_body_label = _make_label("", 14, Color(0.78, 0.86, 0.80))
	atlas_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var atlas_scroll := ScrollContainer.new()
	atlas_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	atlas_scroll.custom_minimum_size = Vector2(550, 330)
	atlas_scroll.add_child(atlas_body_label)
	atlas_box.add_child(atlas_scroll)
	atlas_box.add_child(_make_button(_tr("Close"), _close_overlays))

	settings_panel = _make_panel()
	settings_panel.anchor_left = 0.5
	settings_panel.anchor_top = 0.5
	settings_panel.anchor_right = 0.5
	settings_panel.anchor_bottom = 0.5
	settings_panel.offset_left = -310
	settings_panel.offset_top = -285
	settings_panel.offset_right = 310
	settings_panel.offset_bottom = 285
	settings_panel.visible = false
	settings_panel.z_index = 60
	root.add_child(settings_panel)
	var settings_box := VBoxContainer.new()
	settings_box.add_theme_constant_override("separation", 11)
	settings_panel.add_child(settings_box)
	var settings_heading := _make_label(_tr("SETTINGS"), 26, Color(0.92, 0.96, 0.88))
	settings_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_box.add_child(settings_heading)
	var language_row := HBoxContainer.new()
	language_row.add_child(_make_label(_tr("Language"), 15, Color(0.78, 0.86, 0.80)))
	language_option = OptionButton.new()
	language_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_option.add_item("Русский")
	language_option.add_item("English")
	language_option.select(0 if LocalizationScript.language == "ru" else 1)
	language_option.item_selected.connect(_on_language_selected)
	language_row.add_child(language_option)
	settings_box.add_child(language_row)
	settings_box.add_child(_make_label(_tr("Display"), 17, Color(0.86, 0.92, 0.82)))
	var resolution_row := HBoxContainer.new()
	resolution_row.add_child(_make_label(_tr("Window size"), 14, Color(0.78, 0.86, 0.80)))
	resolution_option = OptionButton.new()
	resolution_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for resolution in WINDOW_RESOLUTIONS:
		resolution_option.add_item("%d × %d" % [resolution.x, resolution.y])
	resolution_option.select(_current_resolution_index())
	resolution_option.item_selected.connect(_on_resolution_selected)
	resolution_row.add_child(resolution_option)
	settings_box.add_child(resolution_row)
	resolution_option.disabled = bool(settings.get("fullscreen", false))
	fullscreen_option = CheckButton.new()
	fullscreen_option.text = _tr("Fullscreen")
	fullscreen_option.button_pressed = bool(settings.get("fullscreen", false))
	fullscreen_option.toggled.connect(_on_fullscreen_toggled)
	settings_box.add_child(fullscreen_option)
	vsync_option = CheckButton.new()
	vsync_option.text = _tr("Vertical sync")
	vsync_option.button_pressed = bool(settings.get("vsync", true))
	vsync_option.toggled.connect(_on_vsync_toggled)
	settings_box.add_child(vsync_option)
	settings_box.add_child(_make_label(_tr("Interface"), 17, Color(0.86, 0.92, 0.82)))
	var scale_row := HBoxContainer.new()
	scale_row.add_child(_make_label(_tr("Interface scale"), 14, Color(0.78, 0.86, 0.80)))
	ui_scale_option = OptionButton.new()
	ui_scale_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_scale_option.add_item(_tr("Small"))
	ui_scale_option.add_item(_tr("Normal"))
	ui_scale_option.add_item(_tr("Large"))
	ui_scale_option.select(_current_ui_scale_index())
	ui_scale_option.item_selected.connect(_on_ui_scale_selected)
	scale_row.add_child(ui_scale_option)
	settings_box.add_child(scale_row)
	settings_box.add_child(_make_label(_tr("Audio"), 17, Color(0.86, 0.92, 0.82)))
	var volume_row := HBoxContainer.new()
	volume_row.add_child(_make_label(_tr("Master volume"), 14, Color(0.78, 0.86, 0.80)))
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = float(settings.get("master_volume", 0.8))
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_row.add_child(volume_slider)
	settings_box.add_child(volume_row)
	var help := _make_label(_tr("Move: WASD / Arrows    •    E: interact    •    J: journal    •    I: pack    •    K: atlas    •    Esc: settings"), 12, Color(0.61, 0.72, 0.66))
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings_box.add_child(help)
	settings_box.add_child(_make_button(_tr("Close"), _close_settings))
	title_panel = _make_panel()
	title_panel.anchor_left = 0.045
	title_panel.anchor_top = 0.075
	title_panel.anchor_right = 0.515
	title_panel.anchor_bottom = 0.925
	title_panel.z_index = 50
	root.add_child(title_panel)
	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 16)
	title_panel.add_child(title_box)
	var eyebrow := _make_label(_tr("AN ORIGINAL CREATURE ADVENTURE"), 12, Color(0.58, 0.82, 0.68))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(eyebrow)
	var logo := _make_label("OPENMON", 62, Color(0.91, 0.97, 0.87))
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(logo)
	var subtitle := _make_label(_tr("THE RESONANCE"), 17, Color(0.88, 0.75, 0.43))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(subtitle)
	var intro := _make_label(_tr("The old song is fading..."), 22, Color(0.91, 0.92, 0.82))
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(intro)
	var description := _make_label(_tr("Explore the wilds, befriend its creatures and restore the three resonance beacons."), 15, Color(0.72, 0.82, 0.75))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.custom_minimum_size = Vector2(440, 58)
	title_box.add_child(description)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(180, 2)
	divider.color = Color(0.49, 0.70, 0.52, 0.72)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_box.add_child(divider)
	var details := _make_label(_tr("12 SPECIES  •  5 ELEMENTS  •  A WORLD TO DISCOVER"), 12, Color(0.60, 0.72, 0.64))
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(details)
	var begin_text: String = _tr("CONTINUE JOURNEY") if has_existing_save else _tr("BEGIN ADVENTURE")
	var begin_button := _make_button(begin_text, _resume_game)
	begin_button.custom_minimum_size = Vector2(340, 50)
	title_box.add_child(begin_button)
	var settings_button := _make_button(_tr("Settings"), _open_settings)
	settings_button.custom_minimum_size = Vector2(340, 46)
	title_box.add_child(settings_button)
	var quit_button := _make_button(_tr("Quit"), _quit_game)
	quit_button.custom_minimum_size = Vector2(340, 46)
	title_box.add_child(quit_button)
	var version_label := _make_label(_tr("VERSION 0.5.0  •  THE AWAKENING"), 10, Color(0.49, 0.63, 0.55))
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(version_label)
	starter_panel = _make_panel()
	starter_panel.anchor_left = 0.5
	starter_panel.anchor_top = 0.5
	starter_panel.anchor_right = 0.5
	starter_panel.anchor_bottom = 0.5
	starter_panel.offset_left = -355
	starter_panel.offset_top = -225
	starter_panel.offset_right = 355
	starter_panel.offset_bottom = 225
	starter_panel.visible = false
	starter_panel.z_index = 55
	root.add_child(starter_panel)
	var starter_box := VBoxContainer.new()
	starter_box.alignment = BoxContainer.ALIGNMENT_CENTER
	starter_box.add_theme_constant_override("separation", 14)
	starter_panel.add_child(starter_box)
	var starter_heading := _make_label(_tr("Choose your first companion"), 24, Color(0.90, 0.95, 0.87))
	starter_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	starter_box.add_child(starter_heading)
	var starter_intro := _make_label(_tr("Each path grows in a different way. You can only choose once."), 13, Color(0.72, 0.83, 0.75))
	starter_intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	starter_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	starter_box.add_child(starter_intro)
	var starter_row := HBoxContainer.new()
	starter_row.alignment = BoxContainer.ALIGNMENT_CENTER
	starter_row.add_theme_constant_override("separation", 16)
	starter_box.add_child(starter_row)
	for starter_id in ["creature.mossbit", "creature.pebblit", "creature.breezlet"]:
		var starter_species: Dictionary = repository.get_creature(starter_id)
		var starter_card := VBoxContainer.new()
		starter_card.custom_minimum_size = Vector2(190, 185)
		starter_card.alignment = BoxContainer.ALIGNMENT_CENTER
		starter_card.add_theme_constant_override("separation", 7)
		var preview := Control.new()
		preview.set_script(CreaturePortraitScript)
		preview.custom_minimum_size = Vector2(170, 105)
		preview.call("set_creature", CreatureInstanceScript.create(starter_species, 5, "preview_" + starter_id))
		starter_card.add_child(preview)
		var starter_name := _make_label(_content_name(starter_species), 16, Color(0.88, 0.94, 0.86))
		starter_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		starter_card.add_child(starter_name)
		var choose_button := _make_button(_tr("Choose this companion"), _choose_starter.bind(starter_id))
		choose_button.custom_minimum_size = Vector2(170, 42)
		starter_card.add_child(choose_button)
		starter_row.add_child(starter_card)
	starter_box.add_child(_make_button(_tr("Back"), _show_title_screen))
	call_deferred("_apply_ui_scale")


func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.075, 0.064, 0.91)
	style.border_color = Color(0.35, 0.58, 0.43, 0.76)
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0.0, 0.018, 0.012, 0.52)
	style.shadow_size = 22
	style.shadow_offset = Vector2(0, 8)
	style.content_margin_left = 24.0
	style.content_margin_top = 22.0
	style.content_margin_right = 24.0
	style.content_margin_bottom = 22.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.02, 0.015, 0.45))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _make_button(value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(92, 38)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(0.88, 0.94, 0.86))
	button.add_theme_color_override("font_hover_color", Color(0.98, 0.90, 0.67))
	button.add_theme_color_override("font_pressed_color", Color(0.98, 0.96, 0.88))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.075, 0.17, 0.135, 0.96)
	normal.border_color = Color(0.27, 0.47, 0.35, 0.96)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(11)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	normal.content_margin_top = 9
	normal.content_margin_bottom = 9
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.25, 0.18, 1.0)
	hover.border_color = Color(0.56, 0.75, 0.49, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.16, 0.28, 0.19, 1.0)
	pressed.border_color = Color(0.82, 0.70, 0.42, 1.0)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.055, 0.09, 0.075, 0.75)
	disabled.border_color = Color(0.18, 0.25, 0.20, 0.65)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", hover)
	button.pressed.connect(callback)
	return button


func _refresh_hud() -> void:
	if not is_instance_valid(team_label):
		return

	hud_title.text = "OPENMON  /  " + _location_name(current_location).to_upper()
	location_label.text = _tr("Location: %s   |   Sightings: %d   |   Credits: %d") % [_location_name(current_location), encounter_count, credits]
	var active: Dictionary = team.get_active_creature()
	if active.is_empty():
		team_label.text = _tr("TEAM  •  %d collected / %d in party\nNo able creature. Rest to recover.") % [team.collection.size(), team.party_size()]
	else:
		var maximum: int = int(active.get("stats", {}).get("health", 1))
		team_label.text = _tr("TEAM  •  %d collected / %d in party\n%s  Lv.%d   HP %d/%d") % [
			team.collection.size(),
			team.party_size(),
			_creature_display_name(active),
			int(active.get("level", 1)),
			int(active.get("current_health", 0)),
			maximum
		]
	message_label.text = status_message

func _start_random_encounter() -> void:
	if battle_session != null:
		return
	var table_id: String = RegionAccessServiceScript.encounter_table_id(current_location)
	var table: Dictionary = repository.get_encounter_table(table_id)
	var encounter: Dictionary = encounter_service.roll_encounter(table)
	if encounter.is_empty():
		return

	var species: Dictionary = repository.get_creature(str(encounter.get("species_id", "")))
	var active: Dictionary = team.get_active_creature()
	if species.is_empty() or active.is_empty():
		status_message = _tr("Your team needs to rest before exploring further.")
		_refresh_hud()
		return

	encounter_count += 1
	var wild_id: String = "wild_encounter_%06d" % encounter_count
	var wild: Dictionary = CreatureInstanceScript.create(species, int(encounter.get("level", 1)), wild_id)
	capture_bonus = 0
	battle_session = BattleSessionScript.new()
	var battle_result: Dictionary = battle_session.begin(active, wild, repository.moves, encounter_service.random_seed())
	if not battle_result.get("ok", false):
		battle_session = null
		return

	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	distance_since_encounter = 0.0
	battle_panel.visible = true
	battle_log_label.text = _tr("A wild %s appeared! Choose a move or try to befriend it.") % _content_name(species)
	_refresh_battle_ui()
	_refresh_hud()
	_record_quest_event("encounter")

func _refresh_battle_ui() -> void:
	if battle_session == null:
		return

	battle_title.text = _tr("Wild %s  •  Level %d") % [
		_creature_display_name(battle_session.wild),
		int(battle_session.wild.get("level", 1))
	]
	player_portrait.call("set_creature", battle_session.player)
	wild_portrait.call("set_creature", battle_session.wild)
	var wild_max: int = int(battle_session.wild.get("stats", {}).get("health", 1))
	var player_max: int = int(battle_session.player.get("stats", {}).get("health", 1))
	battle_status_label.text = _tr("Wild HP %d/%d     |     %s HP %d/%d") % [
		int(battle_session.wild.get("current_health", 0)),
		wild_max,
		_creature_display_name(battle_session.player),
		int(battle_session.player.get("current_health", 0)),
		player_max
	]

	for child in battle_move_container.get_children():
		battle_move_container.remove_child(child)
		child.queue_free()
	for move in battle_session.get_player_moves():
		var move_id: String = str(move.get("id", ""))
		var remaining: int = int(move.get("remaining_uses", 0))
		var move_name: String = LocalizationScript.content_text(move_id, "name", str(move.get("name", move_id)))
		var move_button: Button = _make_button(
			_tr("%s\n%d uses") % [move_name, remaining],
			_on_player_move.bind(move_id)
		)
		move_button.disabled = remaining <= 0 or battle_session.status != "active"
		battle_move_container.add_child(move_button)

	for child in battle_action_container.get_children():
		battle_action_container.remove_child(child)
		child.queue_free()

	var capture_button: Button = _make_button(_tr("Befriend"), _on_capture_pressed)
	capture_button.disabled = battle_session.status != "active"
	battle_action_container.add_child(capture_button)

	var current_id: String = str(battle_session.player.get("instance_id", ""))
	var next_creature: Dictionary = team.get_next_able_creature(current_id)
	var switch_button: Button = _make_button(_tr("Switch"), _on_switch_pressed)
	switch_button.disabled = next_creature.is_empty() or battle_session.status != "active"
	battle_action_container.add_child(switch_button)
	var run_button: Button = _make_button(_tr("Run"), _on_run_pressed)
	run_button.disabled = battle_session.status != "active"
	battle_action_container.add_child(run_button)

	var tonic_button: Button = _make_button(_tr("Tonic x%d") % inventory_service.count(FIELD_TONIC_ID), _on_battle_tonic_pressed)
	var active_health: int = int(battle_session.player.get("current_health", 0))
	var active_maximum: int = int(battle_session.player.get("stats", {}).get("health", 1))
	tonic_button.disabled = battle_session.status != "active" or inventory_service.count(FIELD_TONIC_ID) <= 0 or active_health >= active_maximum
	battle_action_container.add_child(tonic_button)

	var seed_button: Button = _make_button(_tr("Bond Seed x%d") % inventory_service.count(BOND_SEED_ID), _on_bond_seed_pressed)
	seed_button.disabled = battle_session.status != "active" or inventory_service.count(BOND_SEED_ID) <= 0 or capture_bonus >= 30
	battle_action_container.add_child(seed_button)

func _on_player_move(move_id: String) -> void:
	if battle_session == null:
		return
	var action: Dictionary = battle_session.use_player_move(move_id)
	if not action.get("ok", false):
		battle_log_label.text = _tr("That move cannot be used.")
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
	var result: Dictionary = battle_session.try_capture(capture_bonus)
	capture_bonus = 0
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
			battle_log_label.text = _tr("The creature was ready to join, but the collection could not accept it.")
			_refresh_battle_ui()
	else:
		battle_log_label.text = _tr("It resisted the bond (%d%% chance). The wild creature acts!") % int(result.get("chance", 0))
		_run_wild_turn()


func _on_run_pressed() -> void:
	if battle_session == null:
		return
	var result: Dictionary = battle_session.try_escape()
	if result.get("escaped", false):
		_finish_battle("escaped")
	else:
		battle_log_label.text = _tr("You could not get away. The wild creature acts!")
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
	battle_log_label.text = _tr("You sent out %s. The wild creature gets a turn!") % _creature_display_name(battle_session.player)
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
	var fainted_name: String = _creature_display_name(battle_session.player)
	team.update_creature(battle_session.player)
	var next_creature: Dictionary = team.get_next_able_creature(str(battle_session.player.get("instance_id", "")))
	if next_creature.is_empty():
		battle_session.status = "lost"
		_finish_battle("lost")
		return

	team.set_active(str(next_creature.get("instance_id", "")))
	battle_session.set_player_creature(team.get_active_creature())
	battle_log_label.text = _tr("%s is exhausted. Go, %s!") % [fainted_name, _creature_display_name(battle_session.player)]
	_save_game()
	_refresh_battle_ui()


func _format_battle_action(action: Dictionary) -> String:
	var actor: Dictionary = battle_session.player
	if str(action.get("actor", "")) == "wild":
		actor = battle_session.wild
	var actor_name: String = _creature_display_name(actor)
	var move_id: String = str(action.get("move_id", ""))
	var move_name: String = LocalizationScript.content_text(move_id, "name", str(action.get("move_name", "a move")))
	if action.get("hit", false):
		return _tr("%s used %s! It dealt %d damage.") % [
			actor_name,
			move_name,
			int(action.get("damage", 0))
		]
	return _tr("%s used %s, but missed.") % [actor_name, move_name]

func _finish_battle(outcome: String) -> void:
	if battle_session == null:
		return

	if outcome == "won":
		var winning_creature: Dictionary = battle_session.player
		var reward: int = 12 + int(battle_session.wild.get("level", 1)) * 8
		var growth: Dictionary = _grant_experience_and_evolve(winning_creature, reward)
		var updated: Dictionary = growth.get("creature", winning_creature)
		team.update_creature(updated)
		var evolution_message: String = ""
		if growth.get("evolved", false):
			evolution_message = "\n" + _tr("Evolution unlocked: %s → %s!") % [
				_content_name(repository.get_creature(str(growth.get("from_species_id", "")))),
				_content_name(repository.get_creature(str(growth.get("to_species_id", ""))))
			]
			_record_quest_event("evolve")
		_record_quest_event("win")
		status_message = _tr("%s won the encounter and gained %d experience.") % [_creature_display_name(updated), reward] + evolution_message
		if not updated.get("new_moves_unlocked", []).is_empty():
			status_message += _tr(" New move learned!")
	elif outcome == "captured":
		status_message = _tr("%s joined your collection!") % _creature_display_name(battle_session.wild)
		_record_quest_event("capture")
	elif outcome == "escaped":
		status_message = _tr("You returned safely to exploring Grove Edge.")
	else:
		status_message = _tr("Your team is exhausted. Use Rest before exploring again.")

	battle_panel.visible = false
	battle_session = null
	capture_bonus = 0
	player.set_physics_process(true)
	last_player_position = player.position
	distance_since_encounter = 0.0
	_save_game()
	_refresh_hud()

func _grant_experience_and_evolve(creature: Dictionary, amount: int) -> Dictionary:
	var source_species: Dictionary = repository.get_creature(str(creature.get("species_id", "")))
	var updated: Dictionary = CreatureInstanceScript.grant_experience(creature, amount, source_species)
	var evolution: Dictionary = evolution_service.try_evolve(updated, repository.creatures)
	if evolution.get("ok", false) and evolution.get("evolved", false):
		return {
			"creature": evolution.get("creature", updated),
			"evolved": true,
			"from_species_id": evolution.get("from_species_id", ""),
			"to_species_id": evolution.get("to_species_id", "")
		}
	return {"creature": updated, "evolved": false}


func _switch_world_creature() -> void:
	if battle_session != null:
		return
	var active: Dictionary = team.get_active_creature()
	if active.is_empty():
		status_message = _tr("No healthy creature is available. Use Rest.")
		_refresh_hud()
		return
	var next_creature: Dictionary = team.get_next_able_creature(str(active.get("instance_id", "")))
	if next_creature.is_empty():
		status_message = _tr("There is no other healthy creature in your party.")
	else:
		team.set_active(str(next_creature.get("instance_id", "")))
		status_message = _tr("%s is now your active companion.") % _creature_display_name(next_creature)
	_save_game()
	_refresh_hud()


func _rest_team() -> void:
	if battle_session != null:
		return
	team.heal_party()
	status_message = _tr("Your team has rested and recovered all health.")
	_save_game()
	_refresh_hud()


func _toggle_journal() -> void:
	if journal_panel == null or battle_session != null:
		return
	journal_panel.visible = not journal_panel.visible
	inventory_panel.visible = false
	atlas_panel.visible = false
	if journal_panel.visible:
		_refresh_journal()
	player.set_physics_process(not journal_panel.visible)


func _toggle_inventory() -> void:
	if inventory_panel == null or battle_session != null:
		return
	inventory_panel.visible = not inventory_panel.visible
	journal_panel.visible = false
	atlas_panel.visible = false
	if inventory_panel.visible:
		_refresh_inventory()
	player.set_physics_process(not inventory_panel.visible)


func _toggle_atlas() -> void:
	if atlas_panel == null or battle_session != null:
		return
	atlas_panel.visible = not atlas_panel.visible
	journal_panel.visible = false
	inventory_panel.visible = false
	if atlas_panel.visible:
		_refresh_atlas()
	player.set_physics_process(not atlas_panel.visible)


func _refresh_atlas() -> void:
	if atlas_body_label == null or repository == null or team == null:
		return
	var owned: Dictionary = {}
	for creature in team.collection:
		var species_id: String = str(creature.get("species_id", ""))
		if not species_id.is_empty():
			owned[species_id] = int(owned.get(species_id, 0)) + 1
	var species_ids: Array = repository.creatures.keys()
	species_ids.sort()
	var lines: PackedStringArray = []
	var discovered_count: int = 0
	for species_id_variant in species_ids:
		var species_id: String = str(species_id_variant)
		var species: Dictionary = repository.get_creature(species_id)
		if owned.has(species_id):
			discovered_count += 1
			lines.append("✓  %s  ×%d" % [_content_name(species), int(owned[species_id])])
		else:
			lines.append("—  %s" % _tr("Unknown species"))
	atlas_body_label.text = _tr("Collected %d / %d species") % [discovered_count, species_ids.size()] + "\n\n" + "\n".join(lines)


func _close_overlays() -> void:
	if journal_panel != null:
		journal_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if atlas_panel != null:
		atlas_panel.visible = false
	if battle_session == null:
		player.set_physics_process(true)


func _refresh_journal() -> void:
	if journal_body_label == null or quest_service == null:
		return
	var lines: PackedStringArray = PackedStringArray()
	var active: Dictionary = quest_service.get_active_quest()
	if not active.is_empty():
		var definition: Dictionary = quest_service.get_definition(str(active.get("id", "")))
		var quest_name: String = _content_name(definition)
		var quest_description: String = _content_description(definition)
		var target: int = int(definition.get("objective_target", 1))
		lines.append(quest_name)
		lines.append(quest_description)
		lines.append(_tr("Progress: %d / %d") % [int(active.get("progress", 0)), target])
		var status_text: String = ("ready" if LocalizationScript.language == "en" else "готово") if str(active.get("status", "active")) == "ready" else ("active" if LocalizationScript.language == "en" else "выполняется")
		lines.append(_tr("Status: %s") % status_text)
	else:
		var available: Dictionary = quest_service.get_available_quest()
		if not available.is_empty():
			lines.append(_tr("No active task."))
			lines.append(_tr("Return to Nara at the field station to accept: %s") % _content_name(available))
		else:
			lines.append(_tr("No active task. You have completed every available field assignment."))
	lines.append("")
	lines.append(_tr("Completed assignments: %d / %d") % [quest_service.completed_ids.size(), quest_service.definitions.size()])
	for quest_id in quest_service.completed_ids:
		var completed: Dictionary = quest_service.get_definition(quest_id)
		lines.append("✓ " + _content_name(completed))
	lines.append("")
	lines.append(_tr("Resonance beacons: %d / 3") % echo_beacon_service.discovered_ids.size())
	lines.append(_tr("Find the three ancient beacons. Each one holds a memory of the world before the Quieting."))
	journal_body_label.text = "\n".join(lines)

func _refresh_inventory() -> void:
	if inventory_body_label == null or inventory_service == null:
		return
	var lines: PackedStringArray = PackedStringArray()
	lines.append(_tr("Credits: %d") % credits)
	lines.append("")
	var item_ids: Array = inventory_service.catalog.keys()
	item_ids.sort()
	for item_id_variant in item_ids:
		var item_id: String = str(item_id_variant)
		var definition: Dictionary = inventory_service.get_definition(item_id)
		lines.append("%s  x%d" % [_content_name(definition), inventory_service.count(item_id)])
		lines.append(_content_description(definition))
	lines.append("")
	lines.append(_tr("Bond Seeds can be used during a battle to improve your next bonding attempt."))
	lines.append(_tr("Resonance beacons: %d / 3") % echo_beacon_service.discovered_ids.size())
	inventory_body_label.text = "\n".join(lines)

func _interact_campkeeper() -> void:
	if not quest_service.get_active_quest().is_empty():
		var active: Dictionary = quest_service.get_active_quest()
		var definition: Dictionary = quest_service.get_definition(str(active.get("id", "")))
		status_message = _tr("Nara: Keep going — %s is at %d progress.") % [
			_content_name(definition),
			int(active.get("progress", 0))
		]
		_refresh_journal()
		journal_panel.visible = true
		player.set_physics_process(false)
		_refresh_hud()
		return
	var available: Dictionary = quest_service.get_available_quest()
	if available.is_empty():
		status_message = _tr("Nara: The grove is in good hands. Thank you for your help.")
	else:
		var accepted: Dictionary = quest_service.accept(str(available.get("id", "")))
		if accepted.get("ok", false):
			var task_message: String = _tr("Nara gave you a task: %s.") % _content_name(available)
			if echo_beacon_service.discovered_ids.is_empty() and quest_service.completed_ids.is_empty():
				task_message = _tr("Nara: The old song once travelled from beacon to beacon. Since the Quieting, creatures have grown restless. Find the three beacons and learn what silenced them.") + "\n" + task_message
			status_message = task_message
			_save_game()
			_refresh_journal()
			journal_panel.visible = true
			player.set_physics_process(false)
		else:
			status_message = _tr("Nara: I cannot offer another task right now.")
	_refresh_hud()

func _interact_fenkeeper() -> void:
	if team == null:
		return
	const REST_COST: int = 25
	if credits < REST_COST:
		status_message = _tr("Yara can restore your whole team for 25 credits. You do not have enough yet.")
		_refresh_hud()
		return
	credits -= REST_COST
	team.heal_party()
	status_message = _tr("Yara restored every companion for 25 credits. The marsh feels less dangerous already.")
	_refresh_hud()
	_refresh_inventory()
	_save_game()


func _record_quest_event(event_type: String) -> void:
	if quest_service == null:
		return
	var progress: Dictionary = quest_service.record_event(event_type)
	if not progress.get("updated", false):
		return
	if progress.get("ready", false):
		var completed: Dictionary = quest_service.claim_reward()
		if completed.get("ok", false):
			var rewards: Dictionary = completed.get("rewards", {})
			var item_rewards: Dictionary = rewards.get("items", {})
			for item_id in item_rewards:
				inventory_service.add(str(item_id), int(item_rewards[item_id]))
			var credit_reward: int = maxi(0, int(rewards.get("credits", 0)))
			credits += credit_reward
			var completed_definition: Dictionary = repository.get_quest(str(completed.get("quest_id", "")))
			status_message = _tr("Assignment complete: %s. +%d credits.") % [
				_content_name(completed_definition),
				credit_reward
			]
	else:
		status_message = _tr("Task updated: %s  (%d / %d).") % [
			_content_name(repository.get_quest(str(progress.get("quest_id", "")))),
			int(progress.get("progress", 0)),
			int(progress.get("target", 1))
		]
	_refresh_journal()
	_refresh_inventory()
	_save_game()

func _on_field_tonic_pressed() -> void:
	if battle_session != null:
		return
	var active: Dictionary = team.get_active_creature()
	if active.is_empty():
		status_message = _tr("You need a healthy companion before using a tonic.")
		_refresh_hud()
		return
	var definition: Dictionary = inventory_service.get_definition(FIELD_TONIC_ID)
	var maximum: int = int(active.get("stats", {}).get("health", 1))
	var current: int = int(active.get("current_health", 0))
	var healed: int = mini(maximum, current + int(definition.get("heal_amount", 0))) - current
	if healed <= 0:
		status_message = _tr("Your active companion is already at full health.")
		_refresh_hud()
		return
	if not inventory_service.consume(FIELD_TONIC_ID):
		status_message = _tr("You do not have a Field Tonic.")
		_refresh_hud()
		return
	active["current_health"] = current + healed
	team.update_creature(active)
	status_message = _tr("%s recovered %d health.") % [_creature_display_name(active), healed]
	_save_game()
	_refresh_hud()
	_refresh_inventory()


func _on_buy_tonic_pressed() -> void:
	_purchase_item(FIELD_TONIC_ID, FIELD_TONIC_COST)


func _on_buy_seed_pressed() -> void:
	_purchase_item(BOND_SEED_ID, BOND_SEED_COST)


func _purchase_item(item_id: String, cost: int) -> void:
	if credits < cost:
		status_message = _tr("You need %d more credits for that item.") % (cost - credits)
		_refresh_hud()
		return
	if not inventory_service.add(item_id, 1):
		status_message = _tr("Your pack cannot hold any more of that item.")
		_refresh_hud()
		return
	credits -= cost
	status_message = _tr("Purchased %s for %d credits.") % [_content_name(inventory_service.get_definition(item_id)), cost]
	_save_game()
	_refresh_hud()
	_refresh_inventory()


func _on_battle_tonic_pressed() -> void:
	if battle_session == null or battle_session.status != "active":
		return
	var definition: Dictionary = inventory_service.get_definition(FIELD_TONIC_ID)
	var creature: Dictionary = battle_session.player.duplicate(true)
	var maximum: int = int(creature.get("stats", {}).get("health", 1))
	var current: int = int(creature.get("current_health", 0))
	var healed: int = mini(maximum, current + int(definition.get("heal_amount", 0))) - current
	if healed <= 0 or not inventory_service.consume(FIELD_TONIC_ID):
		return
	creature["current_health"] = current + healed
	battle_session.player = creature
	team.update_creature(creature)
	battle_log_label.text = _tr("%s used a Field Tonic and recovered %d health. The wild creature gets a turn.") % [_creature_display_name(creature), healed]
	_refresh_battle_ui()
	_run_wild_turn()


func _on_bond_seed_pressed() -> void:
	if battle_session == null or battle_session.status != "active" or capture_bonus >= 30:
		return
	if not inventory_service.consume(BOND_SEED_ID):
		return
	var bonus: int = int(inventory_service.get_definition(BOND_SEED_ID).get("capture_bonus", 15))
	capture_bonus = mini(30, capture_bonus + bonus)
	battle_log_label.text = _tr("The Bond Seed brightens the connection. Your next bonding attempt gains +%d%%.") % capture_bonus
	_refresh_battle_ui()
	_run_wild_turn()


func _save_game() -> void:
	if repository == null or team == null:
		return
	if not has_existing_save and team.collection.is_empty():
		return
	var profile: Dictionary = {
		"player_name": player_name,
		"location": current_location,
		"player_x": player.position.x,
		"player_y": player.position.y,
		"encounter_count": encounter_count,
		"next_instance_index": next_instance_index,
		"credits": credits,
		"inventory": inventory_service.to_dict(),
		"quests": quest_service.to_dict(),
		"echo_beacons": echo_beacon_service.to_dict(),
		"echo_reward_claimed": echo_reward_claimed,
		"team": team.to_dict()
	}
	var result: Dictionary = SaveServiceScript.save_profile(profile)
	if result.get("ok", false):
		if is_instance_valid(message_label):
			message_label.text = status_message + "  •  " + _tr("Saved")
	else:
		push_warning("OpenMon save failed: %s" % result.get("reason", "unknown_error"))



func _tr(key: String) -> String:
	return LocalizationScript.translate_text(key)


func _content_name(definition: Dictionary) -> String:
	var content_id: String = str(definition.get("id", ""))
	var fallback: String = str(definition.get("name", content_id))
	return LocalizationScript.content_text(content_id, "name", fallback)


func _content_description(definition: Dictionary) -> String:
	var content_id: String = str(definition.get("id", ""))
	var fallback: String = str(definition.get("description", ""))
	return LocalizationScript.content_text(content_id, "description", fallback)


func _creature_display_name(creature: Dictionary) -> String:
	var species_id: String = str(creature.get("species_id", ""))
	var species: Dictionary = repository.get_creature(species_id) if repository != null else {}
	var base_name: String = str(species.get("name", creature.get("nickname", "Creature")))
	var nickname: String = str(creature.get("nickname", base_name))
	if nickname == base_name or nickname.is_empty():
		return LocalizationScript.content_text(species_id, "name", base_name)
	return nickname


func _location_name(value: String) -> String:
	return _tr(value)


func _nearest_beacon_id() -> String:
	if echo_beacon_service == null:
		return ""
	var best_id: String = ""
	var best_distance: float = 92.0
	for beacon in ECHO_BEACONS:
		var beacon_id: String = str(beacon["id"])
		if echo_beacon_service.is_discovered(beacon_id):
			continue
		var distance: float = player.position.distance_to(beacon["position"])
		if distance <= best_distance:
			best_distance = distance
			best_id = beacon_id
	return best_id


func _interact_echo_beacon(beacon_id: String) -> void:
	var result: Dictionary = echo_beacon_service.discover(beacon_id)
	if not result.get("ok", false):
		return
	var beacon_name: String = ""
	for beacon in ECHO_BEACONS:
		if str(beacon["id"]) == beacon_id:
			beacon_name = _tr(str(beacon["name"]))
			break
	credits += 25
	var active: Dictionary = team.get_active_creature()
	var evolution_message: String = ""
	if not active.is_empty():
		var growth: Dictionary = _grant_experience_and_evolve(active, 20)
		var improved: Dictionary = growth.get("creature", active)
		team.update_creature(improved)
		if growth.get("evolved", false):
			evolution_message = "\n" + _tr("Evolution unlocked: %s → %s!") % [
				_content_name(repository.get_creature(str(growth.get("from_species_id", "")))),
				_content_name(repository.get_creature(str(growth.get("to_species_id", ""))))
			]
			_record_quest_event("evolve")
	status_message = _tr("Beacon discovered: %s. +25 credits and 20 experience.") % beacon_name + evolution_message
	if echo_beacon_service.is_complete() and not echo_reward_claimed:
		echo_reward_claimed = true
		credits += 100
		inventory_service.add(FIELD_TONIC_ID, 2)
		status_message += "\n" + _tr("All three beacons are singing again! Nara's reward: +100 credits and 2 tonics.")
	queue_redraw()
	_refresh_hud()
	_refresh_journal()
	_refresh_inventory()
	_save_game()


func _apply_display_settings() -> void:
	var fullscreen: bool = bool(settings.get("fullscreen", false))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if not fullscreen:
		var width: int = clampi(int(settings.get("window_width", 1280)), 1280, 1920)
		var height: int = clampi(int(settings.get("window_height", 720)), 720, 1080)
		var window_size := Vector2i(width, height)
		DisplayServer.window_set_size(window_size)
		var screen_size: Vector2i = DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_position(Vector2i(maxi(0, (screen_size.x - width) / 2), maxi(0, (screen_size.y - height) / 2)))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(settings.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)


func _apply_ui_scale() -> void:
	if ui_root == null:
		return
	var scale_value: float = clampf(float(settings.get("ui_scale", 1.0)), 0.85, 1.15)
	for child in ui_root.get_children():
		if child == menu_backdrop or not (child is Control):
			continue
		var control := child as Control
		control.pivot_offset = control.size * 0.5
		control.scale = Vector2.ONE * scale_value


func _current_resolution_index() -> int:
	var width: int = int(settings.get("window_width", 1280))
	var height: int = int(settings.get("window_height", 720))
	for index in range(WINDOW_RESOLUTIONS.size()):
		if WINDOW_RESOLUTIONS[index] == Vector2i(width, height):
			return index
	return 0


func _current_ui_scale_index() -> int:
	var scale_value: float = float(settings.get("ui_scale", 1.0))
	if scale_value < 0.95:
		return 0
	if scale_value > 1.05:
		return 2
	return 1


func _apply_audio_settings() -> void:
	var volume: float = clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0)
	if AudioServer.get_bus_count() > 0:
		AudioServer.set_bus_volume_linear(0, volume)
		AudioServer.set_bus_mute(0, volume <= 0.001)


func _persist_settings() -> void:
	var result: Error = SettingsServiceScript.save_settings(settings)
	if result != OK:
		push_warning("Could not save OpenMon settings: %s" % error_string(result))


func _on_language_selected(index: int) -> void:
	var selected_language: String = "ru" if index == 0 else "en"
	if str(settings.get("language", "ru")) == selected_language:
		return
	_save_game()
	settings["language"] = selected_language
	_persist_settings()
	get_tree().reload_current_scene()


func _on_fullscreen_toggled(enabled: bool) -> void:
	settings["fullscreen"] = enabled
	if is_instance_valid(resolution_option):
		resolution_option.disabled = enabled
	_apply_display_settings()
	_persist_settings()


func _on_resolution_selected(index: int) -> void:
	if index < 0 or index >= WINDOW_RESOLUTIONS.size():
		return
	var resolution: Vector2i = WINDOW_RESOLUTIONS[index]
	settings["window_width"] = resolution.x
	settings["window_height"] = resolution.y
	_apply_display_settings()
	_persist_settings()


func _on_vsync_toggled(enabled: bool) -> void:
	settings["vsync"] = enabled
	_apply_display_settings()
	_persist_settings()


func _on_ui_scale_selected(index: int) -> void:
	var values: Array[float] = [0.90, 1.0, 1.10]
	settings["ui_scale"] = values[clampi(index, 0, values.size() - 1)]
	_apply_ui_scale()
	_persist_settings()


func _on_volume_changed(value: float) -> void:
	settings["master_volume"] = clampf(value, 0.0, 1.0)
	_apply_audio_settings()
	_persist_settings()


func _open_settings() -> void:
	if settings_panel == null or battle_session != null:
		return
	settings_panel.visible = true
	player.set_physics_process(false)


func _close_settings() -> void:
	if settings_panel != null:
		settings_panel.visible = false
	if (title_panel == null or not title_panel.visible) and (starter_panel == null or not starter_panel.visible):
		if battle_session == null:
			player.set_physics_process(true)


func _set_game_hud_visible(visible: bool) -> void:
	for panel in hud_panels:
		if is_instance_valid(panel):
			panel.visible = visible


func _show_title_screen() -> void:
	if starter_panel != null:
		starter_panel.visible = false
	if title_panel != null:
		title_panel.visible = true
	if menu_backdrop != null:
		menu_backdrop.visible = true
		menu_backdrop.set_process(true)
	_set_game_hud_visible(false)
	player.set_physics_process(false)


func _resume_game() -> void:
	title_panel.visible = false
	settings_panel.visible = false
	if not has_existing_save:
		_show_starter_selection()
		return
	if menu_backdrop != null:
		menu_backdrop.visible = false
		menu_backdrop.set_process(false)
	_set_game_hud_visible(true)
	player.set_physics_process(true)
	var display_player_name: String = "Следопыт" if LocalizationScript.language == "ru" and player_name == "Ranger" else player_name
	status_message = _tr("Welcome back, %s. Your progress was restored.") % display_player_name
	_refresh_hud()


func _show_starter_selection() -> void:
	if starter_panel == null:
		return
	if menu_backdrop != null:
		menu_backdrop.visible = true
		menu_backdrop.set_process(true)
	starter_panel.visible = true
	player.set_physics_process(false)


func _choose_starter(species_id: String) -> void:
	if has_existing_save or not team.collection.is_empty():
		return
	var species: Dictionary = repository.get_creature(species_id)
	if species.is_empty() or not species.get("tags", []).has("starter_candidate"):
		status_message = _tr("That starter is unavailable.")
		_refresh_hud()
		return
	var starter: Dictionary = CreatureInstanceScript.create(species, 5, _next_instance_id())
	if not team.add_creature(starter).get("ok", false):
		status_message = _tr("That starter is unavailable.")
		_refresh_hud()
		return
	has_existing_save = true
	starter_panel.visible = false
	if menu_backdrop != null:
		menu_backdrop.visible = false
		menu_backdrop.set_process(false)
	_set_game_hud_visible(true)
	player.set_physics_process(true)
	status_message = _tr("Welcome to Grove Edge. Find Nara at the field station to begin your first task.")
	_save_game()
	_refresh_hud()


func _quit_game() -> void:
	_save_game()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
		get_tree().quit()
