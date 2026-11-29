extends Node2D
## All the water drops in the air. Drops fly in a short arc and splash the
## enemy if they reach it.

const GRAVITY := 900.0
const LIFETIME := 0.55

## The bad guy on screen right now, if any. Set by the game.
var enemy: Node2D

# Each drop is [position, velocity, seconds left].
var _drops: Array[Array] = []


func emit(from: Vector2, direction: float) -> void:
	var velocity := Vector2(direction * randf_range(620.0, 760.0), randf_range(-100.0, 10.0))
	_drops.append([from, velocity, LIFETIME])


func _physics_process(delta: float) -> void:
	var target := Rect2()
	if is_instance_valid(enemy) and enemy.can_be_hit():
		target = enemy.hit_rect()
	for i in range(_drops.size() - 1, -1, -1):
		var drop := _drops[i]
		drop[1].y += GRAVITY * delta
		drop[0] += drop[1] * delta
		drop[2] -= delta
		if target.has_point(drop[0]):
			enemy.splash(signf(drop[1].x))
			_drops.remove_at(i)
		elif drop[2] <= 0.0:
			_drops.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for drop in _drops:
		var size: float = 3.0 + 4.0 * drop[2] / LIFETIME
		draw_circle(drop[0], size, Color(0.35, 0.75, 1.0, 0.9))
		draw_circle(drop[0] + Vector2(-1, -1), size * 0.45, Color(0.85, 0.97, 1.0, 0.9))
