extends Control

var _elapsed: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	var width: float = maxf(size.x, 1.0)
	var height: float = maxf(size.y, 1.0)
	for band in range(24):
		var progress: float = float(band) / 23.0
		var shade: Color = Color("#102b2b").lerp(Color("#1d3d35"), progress)
		draw_rect(Rect2(0, height * progress, width, height / 23.0 + 1.0), shade, true)
	for ring in range(12, 0, -1):
		var radius: float = float(ring) * minf(width, height) * 0.024
		var alpha: float = 0.012 + (12.0 - float(ring)) * 0.003
		draw_circle(Vector2(width * 0.79, height * 0.31), radius, Color(0.62, 0.88, 0.73, alpha))
	draw_circle(Vector2(width * 0.79, height * 0.31), minf(width, height) * 0.064, Color("#e2d6a5", 0.92))
	draw_circle(Vector2(width * 0.805, height * 0.295), minf(width, height) * 0.061, Color("#183b37", 0.88))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, height * 0.54), Vector2(width * 0.18, height * 0.39),
		Vector2(width * 0.32, height * 0.55), Vector2(width * 0.47, height * 0.43),
		Vector2(width * 0.62, height * 0.56), Vector2(width * 0.81, height * 0.42),
		Vector2(width, height * 0.56), Vector2(width, height), Vector2(0, height)
	]), Color("#24483e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, height * 0.68), Vector2(width * 0.17, height * 0.53),
		Vector2(width * 0.34, height * 0.68), Vector2(width * 0.53, height * 0.52),
		Vector2(width * 0.72, height * 0.68), Vector2(width * 0.9, height * 0.53),
		Vector2(width, height * 0.65), Vector2(width, height), Vector2(0, height)
	]), Color("#17382f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(width * 0.70, height * 0.64), Vector2(width * 0.83, height * 0.63),
		Vector2(width, height * 0.78), Vector2(width, height * 0.91),
		Vector2(width * 0.86, height * 0.82), Vector2(width * 0.72, height * 0.73)
	]), Color("#376f70", 0.66))
	for ripple in range(9):
		var ripple_x: float = width * (0.73 + float(ripple) * 0.035)
		var ripple_y: float = height * (0.71 + float(ripple % 3) * 0.035)
		draw_line(Vector2(ripple_x, ripple_y), Vector2(ripple_x + width * 0.055, ripple_y - 4.0), Color("#a8d1b3", 0.28), 2.0, true)
	for index in range(17):
		var side: float = -0.02 if index < 9 else 0.91
		var local_index: int = index if index < 9 else index - 9
		var x: float = width * (side + float(local_index) * 0.045)
		var y: float = height * (0.83 - float(local_index % 3) * 0.045)
		_draw_pine(Vector2(x, y), height * (0.17 + float((index * 7) % 4) * 0.025))
	_draw_grove_spirit(Vector2(width * 0.80, height * 0.64), minf(width, height) * 0.24)
	for firefly in range(38):
		var phase: float = _elapsed * (0.38 + float(firefly % 5) * 0.07) + float(firefly) * 2.13
		var x: float = width * (0.53 + float((firefly * 37) % 46) / 100.0) + sin(phase) * 10.0
		var y: float = height * (0.28 + float((firefly * 19) % 57) / 100.0) + cos(phase * 0.8) * 8.0
		var glow: float = 0.42 + 0.38 * (0.5 + 0.5 * sin(phase * 1.7))
		draw_circle(Vector2(x, y), 5.5, Color(0.73, 0.91, 0.58, glow * 0.12))
		draw_circle(Vector2(x, y), 1.8, Color(0.88, 0.98, 0.68, glow))

func _draw_pine(base: Vector2, tree_height: float) -> void:
	var trunk_width: float = tree_height * 0.08
	draw_rect(Rect2(base.x - trunk_width * 0.5, base.y - tree_height * 0.42, trunk_width, tree_height * 0.42), Color("#3a4938"))
	for tier in range(4):
		var y: float = base.y - tree_height * (0.18 + float(tier) * 0.22)
		var spread: float = tree_height * (0.27 - float(tier) * 0.035)
		draw_colored_polygon(PackedVector2Array([
			Vector2(base.x, y - tree_height * 0.34),
			Vector2(base.x - spread, y + tree_height * 0.10),
			Vector2(base.x + spread, y + tree_height * 0.10)
		]), Color("#102d26") if tier % 2 == 0 else Color("#16382d"))

func _draw_grove_spirit(center: Vector2, scale_value: float) -> void:
	var s: float = scale_value / 180.0
	draw_circle(center + Vector2(0, 78 * s), 112 * s, Color(0.0, 0.02, 0.015, 0.36))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-62, -45) * s, center + Vector2(-142, -117) * s,
		center + Vector2(-116, -10) * s, center + Vector2(-42, 20) * s
	]), Color("#75a966"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(55, -54) * s, center + Vector2(138, -129) * s,
		center + Vector2(112, -15) * s, center + Vector2(39, 19) * s
	]), Color("#8bb873"))
	draw_circle(center, 95 * s, Color("#a8c987"))
	draw_circle(center + Vector2(0, 27) * s, 74 * s, Color("#83af72"))
	draw_circle(center + Vector2(-33, -17) * s, 31 * s, Color("#c7dfa1"))
	draw_circle(center + Vector2(40, -8) * s, 28 * s, Color("#96bf7f"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-48, -73) * s, center + Vector2(-30, -168) * s,
		center + Vector2(2, -98) * s, center + Vector2(30, -177) * s,
		center + Vector2(51, -72) * s, center + Vector2(0, -42) * s
	]), Color("#5d9d65"))
	draw_line(center + Vector2(-30, -145) * s, center + Vector2(-5, -79) * s, Color("#c0d99c", 0.72), 3.0 * s, true)
	draw_line(center + Vector2(30, -154) * s, center + Vector2(8, -82) * s, Color("#c0d99c", 0.72), 3.0 * s, true)
	draw_circle(center + Vector2(-29, 13) * s, 8.5 * s, Color("#243b32"))
	draw_circle(center + Vector2(29, 13) * s, 8.5 * s, Color("#243b32"))
	draw_circle(center + Vector2(-32, 10) * s, 2.4 * s, Color("#ffffff"))
	draw_circle(center + Vector2(26, 10) * s, 2.4 * s, Color("#ffffff"))
	draw_circle(center + Vector2(-54, 35) * s, 8.0 * s, Color("#d98e84", 0.56))
	draw_circle(center + Vector2(54, 35) * s, 8.0 * s, Color("#d98e84", 0.56))
	draw_arc(center + Vector2(0, 26) * s, 17.0 * s, 0.20, PI - 0.20, 24, Color("#37553e"), 3.0 * s, true)
