extends CharacterBody2D
## Top-down player: walks in any direction, no gravity.

@export var speed := 380.0
@export var radius := 26.0
@export var color := Color("f4f1ea")

var _facing := Vector2.DOWN


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = velocity.move_toward(direction * speed, speed * 10.0 * delta)
	if direction != Vector2.ZERO:
		_facing = direction.normalized()
		queue_redraw()
	move_and_slide()


func _draw() -> void:
	var side := _facing.orthogonal()
	# Ears point away from where the bunny is heading.
	for flip: float in [-1.0, 1.0]:
		var base := -_facing * radius * 0.6 + side * flip * radius * 0.45
		draw_line(base, base - _facing * radius * 1.1, color, 14.0, true)
		draw_line(base, base - _facing * radius * 1.0, Color("f7b2c4"), 6.0, true)
	draw_circle(Vector2.ZERO, radius, color)
	for flip: float in [-1.0, 1.0]:
		draw_circle(_facing * radius * 0.45 + side * flip * radius * 0.4, 4.0, Color("222222"))
	draw_circle(_facing * radius * 0.8, 4.0, Color("f7b2c4"))
