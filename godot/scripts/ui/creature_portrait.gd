extends Control

const LocalizationScript = preload("res://scripts/ui/localization.gd")

## Original procedural creature portrait. This is presentation-only; species data
## remains portable JSON and the drawing is intentionally asset-free.

var display_name: String = "Unknown"
var element: String = "grove"
var level: int = 1


func set_creature(creature: Dictionary) -> void:
	var species_id: String = str(creature.get("species_id", ""))
	display_name = LocalizationScript.content_text(species_id, "name", str(creature.get("nickname", species_id)))
	level = int(creature.get("level", 1))
	var elements: Array = creature.get("elements", [])
	if elements.is_empty():
		element = "grove"
	else:
		element = str(elements[0])
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var center := Vector2(w * 0.5, h * 0.50)
	var palette: Dictionary = {
		"grove": [Color(0.12, 0.37, 0.25), Color(0.32, 0.66, 0.40), Color(0.72, 0.88, 0.55)],
		"stone": [Color(0.29, 0.34, 0.39), Color(0.56, 0.61, 0.64), Color(0.83, 0.84, 0.78)],
		"wind": [Color(0.23, 0.40, 0.56), Color(0.47, 0.72, 0.83), Color(0.82, 0.91, 0.89)],
		"tide": [Color(0.10, 0.36, 0.49), Color(0.28, 0.66, 0.75), Color(0.72, 0.92, 0.91)],
		"ember": [Color(0.48, 0.19, 0.12), Color(0.83, 0.36, 0.16), Color(1.0, 0.76, 0.35)]
	}
	var colors: Array = palette.get(element, palette["grove"])
	var dark: Color = colors[0]
	var main: Color = colors[1]
	var light: Color = colors[2]

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.10, 0.10, 0.90), true)
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(0.19, 0.31, 0.28, 0.9), false, 1.5)
	draw_ellipse_shadow(center + Vector2(0, 38), 47.0)
	draw_circle(center, 37.0, dark)
	draw_circle(center + Vector2(-3, -5), 30.0, main)
	draw_circle(center + Vector2(-11, -15), 10.0, light)
	draw_line(center + Vector2(-19, 27), center + Vector2(-26, 42), dark, 8.0, true)
	draw_line(center + Vector2(18, 27), center + Vector2(27, 40), dark, 8.0, true)

	match element:
		"grove":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-27, -26), center + Vector2(-18, -57),
				center + Vector2(-1, -35), center + Vector2(12, -62),
				center + Vector2(24, -27), center + Vector2(6, -20)
			]), light)
			draw_line(center + Vector2(-7, -24), center + Vector2(-22, -44), dark, 3.0, true)
		"stone":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-37, -8), center + Vector2(-25, -42),
				center + Vector2(-6, -32), center + Vector2(8, -49),
				center + Vector2(32, -26), center + Vector2(37, 5),
				center + Vector2(17, 27), center + Vector2(-24, 29)
			]), main)
			draw_line(center + Vector2(-18, -12), center + Vector2(0, 12), light, 3.0, true)
			draw_line(center + Vector2(3, -23), center + Vector2(19, -4), dark, 3.0, true)
		"wind":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-24, -1), center + Vector2(-67, -34),
				center + Vector2(-48, 7), center + Vector2(-23, 18)
			]), light)
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(24, -1), center + Vector2(67, -34),
				center + Vector2(48, 7), center + Vector2(23, 18)
			]), light)
			draw_arc(center + Vector2(0, -4), 48.0, PI * 1.08, PI * 1.92, 28, light, 3.0, true)
		"tide":
			draw_circle(center + Vector2(-32, -35), 8.0, light)
			draw_circle(center + Vector2(35, -25), 6.0, light)
			draw_circle(center + Vector2(40, 8), 4.0, light)
			draw_arc(center + Vector2(0, 4), 27.0, 0.2, PI - 0.2, 24, light, 3.0, true)
		"ember":
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(28, 16), center + Vector2(59, 3),
				center + Vector2(48, 31), center + Vector2(25, 34)
			]), main)
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(29, 12), center + Vector2(48, 5),
				center + Vector2(42, 23)
			]), light)
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-25, -24), center + Vector2(-8, -58),
				center + Vector2(1, -28)
			]), light)

	# Friendly face and a small highlight make the silhouettes readable at game scale.
	draw_circle(center + Vector2(-12, -2), 4.0, Color(0.97, 0.96, 0.84))
	draw_circle(center + Vector2(12, -2), 4.0, Color(0.97, 0.96, 0.84))
	draw_circle(center + Vector2(-11, -2), 1.8, Color(0.08, 0.11, 0.12))
	draw_circle(center + Vector2(13, -2), 1.8, Color(0.08, 0.11, 0.12))
	draw_arc(center + Vector2(0, 7), 8.0, 0.25, PI - 0.25, 12, dark, 2.0, true)

	var font: Font = get_theme_default_font()
	if font != null:
		draw_string(font, Vector2(8, h - 9), "%s  ·  Lv.%d" % [display_name, level],
			HORIZONTAL_ALIGNMENT_CENTER, w - 16, 14, Color(0.86, 0.93, 0.87))


func draw_ellipse_shadow(at: Vector2, radius: float) -> void:
	draw_circle(at, radius, Color(0.01, 0.025, 0.025, 0.60))
