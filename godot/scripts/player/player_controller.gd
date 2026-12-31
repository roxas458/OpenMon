extends CharacterBody2D

@export var move_speed: float = 210.0

const WORLD_WIDTH: float = 3800.0
const WORLD_HEIGHT: float = 1500.0
const PLAYER_RADIUS: float = 14.0

var _walk_phase: float = 0.0
var _is_moving: bool = false


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
	position.x = clampf(position.x, PLAYER_RADIUS, WORLD_WIDTH - PLAYER_RADIUS)
	position.y = clampf(position.y, PLAYER_RADIUS, WORLD_HEIGHT - PLAYER_RADIUS)
	var was_moving: bool = _is_moving
	_is_moving = direction.length_squared() > 0.001
	if _is_moving:
		_walk_phase += delta * 11.0
	if _is_moving or was_moving:
		queue_redraw()


func _draw() -> void:
	var step: float = sin(_walk_phase) * 2.2 if _is_moving else 0.0
	var body_bob: float = absf(sin(_walk_phase * 2.0)) * 1.7 if _is_moving else 0.0

	# Soft ground shadow and traveler's boots.
	draw_set_transform(Vector2(1.0, 7.0), 0.0, Vector2(1.42, 0.48))
	draw_circle(Vector2.ZERO, 15.0, Color(0.015, 0.045, 0.035, 0.38))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(Vector2(-5.0, 7.0 + step), Vector2(-7.0, 13.0 + step), Color("#2a3028"), 5.0, true)
	draw_line(Vector2(5.0, 7.0 - step), Vector2(7.0, 13.0 - step), Color("#2a3028"), 5.0, true)
	draw_line(Vector2(-7.0, 13.0 + step), Vector2(-2.0, 13.0 + step), Color("#b58a5b"), 2.0, true)
	draw_line(Vector2(5.0, 13.0 - step), Vector2(10.0, 13.0 - step), Color("#b58a5b"), 2.0, true)

	# Small field pack, visible behind one shoulder.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10.0, -6.0 + body_bob), Vector2(-16.0, -4.0 + body_bob),
		Vector2(-15.0, 5.0 + body_bob), Vector2(-9.0, 7.0 + body_bob),
		Vector2(-7.0, -3.0 + body_bob)
	]), Color("#805b39"))
	draw_line(Vector2(-13.0, -1.0 + body_bob), Vector2(-12.0, 4.0 + body_bob), Color("#d0a36d"), 1.5, true)

	# Jacket and arms, with a warm scarf crossing the chest.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -8.0 + body_bob), Vector2(8.0, -8.0 + body_bob),
		Vector2(10.0, 5.0 + body_bob), Vector2(6.0, 9.0 + body_bob),
		Vector2(-6.0, 9.0 + body_bob), Vector2(-10.0, 5.0 + body_bob)
	]), Color("#2e766d"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -5.0 + body_bob), Vector2(-13.0, -2.0 + body_bob),
		Vector2(-12.0, 5.0 + body_bob), Vector2(-8.0, 7.0 + body_bob),
		Vector2(-6.0, 1.0 + body_bob)
	]), Color("#35675b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(8.0, -5.0 + body_bob), Vector2(13.0, -2.0 + body_bob),
		Vector2(12.0, 5.0 + body_bob), Vector2(8.0, 7.0 + body_bob),
		Vector2(6.0, 1.0 + body_bob)
	]), Color("#35675b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-4.0, -7.0 + body_bob), Vector2(2.0, -7.0 + body_bob),
		Vector2(9.0, 0.0 + body_bob), Vector2(5.0, 3.0 + body_bob),
		Vector2(-5.0, -2.0 + body_bob)
	]), Color("#dfb66e"))
	draw_line(Vector2(-5.0, 5.0 + body_bob), Vector2(5.0, 5.0 + body_bob), Color("#b8d2a0"), 1.4, true)

	# Head, hair, cap and face.
	draw_rect(Rect2(-4.0, -13.0 + body_bob, 8.0, 6.0), Color("#dca77c"))
	draw_circle(Vector2(0.0, -17.0 + body_bob), 8.2, Color("#efc29c"))
	draw_circle(Vector2(-6.0, -20.0 + body_bob), 4.0, Color("#62432f"))
	draw_circle(Vector2(6.0, -20.0 + body_bob), 4.0, Color("#62432f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, -18.0 + body_bob), Vector2(-8.0, -25.0 + body_bob),
		Vector2(-3.0, -29.0 + body_bob), Vector2(5.0, -28.0 + body_bob),
		Vector2(9.0, -22.0 + body_bob), Vector2(5.0, -21.0 + body_bob),
		Vector2(0.0, -24.0 + body_bob), Vector2(-5.0, -20.0 + body_bob)
	]), Color("#385541"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, -24.0 + body_bob), Vector2(-4.0, -31.0 + body_bob),
		Vector2(5.0, -31.0 + body_bob), Vector2(10.0, -25.0 + body_bob),
		Vector2(7.0, -23.0 + body_bob), Vector2(-7.0, -23.0 + body_bob)
	]), Color("#496e4e"))
	draw_line(Vector2(-4.0, -30.0 + body_bob), Vector2(4.0, -30.0 + body_bob), Color("#a3bb78"), 1.7, true)
	draw_circle(Vector2(-3.0, -17.0 + body_bob), 1.0, Color("#29352d"))
	draw_circle(Vector2(3.0, -17.0 + body_bob), 1.0, Color("#29352d"))
	draw_circle(Vector2(-3.5, -17.5 + body_bob), 0.4, Color("#ffffff"))
	draw_circle(Vector2(2.5, -17.5 + body_bob), 0.4, Color("#ffffff"))
	draw_arc(Vector2(0.0, -14.5 + body_bob), 2.3, 0.15, PI - 0.15, 10, Color("#a86e5e"), 1.0, true)

	# Brass clasp and leaf badge finish the explorer silhouette.
	draw_circle(Vector2(1.0, -2.0 + body_bob), 2.1, Color("#e6c77e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-1.0, -25.0 + body_bob), Vector2(0.0, -29.0 + body_bob),
		Vector2(3.0, -25.0 + body_bob), Vector2(1.0, -23.0 + body_bob)
	]), Color("#a8c987"))
