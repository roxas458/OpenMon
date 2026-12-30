extends CharacterBody2D

@export var move_speed: float = 210.0

const WORLD_WIDTH: float = 3800.0
const WORLD_HEIGHT: float = 1500.0
const PLAYER_RADIUS: float = 14.0


func _physics_process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
	position.x = clampf(position.x, PLAYER_RADIUS, WORLD_WIDTH - PLAYER_RADIUS)
	position.y = clampf(position.y, PLAYER_RADIUS, WORLD_HEIGHT - PLAYER_RADIUS)


func _draw() -> void:
	draw_circle(Vector2(0, 5), 14.0, Color(0.025, 0.07, 0.055, 0.35))
	draw_rect(Rect2(-9.0, -10.0, 18.0, 24.0), Color(0.22, 0.65, 0.62), true)
	draw_circle(Vector2(0.0, -15.0), 8.0, Color(0.92, 0.73, 0.58))
	draw_arc(Vector2(0.0, -15.0), 8.0, PI, TAU, 18, Color(0.12, 0.16, 0.19), 3.0)
	draw_rect(Rect2(-10.0, 9.0, 20.0, 4.0), Color(0.12, 0.16, 0.19), true)
