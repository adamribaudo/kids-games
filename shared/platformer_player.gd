class_name PlatformerPlayer
extends CharacterBody2D
## Run-and-jump player for side-on games. Its position is the middle of its feet.
## Forgiving on purpose: a late jump still counts just after walking off a ledge,
## an early one still counts just before landing, and falling out of the level
## puts you back on the last ground you stood on.

@export var speed := 420.0
@export var jump_speed := 820.0
@export var gravity := 2200.0
@export var size := Vector2(48, 56)
@export var color := Color("ff7b54")
## Turn off when a script that extends this one brings its own picture.
@export var draw_body := true
## Fall below this y and you go back to the last safe ground.
@export var fall_limit := 1000.0

const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12

var _coyote := 0.0
var _buffer := 0.0
var _safe := Vector2.ZERO
## 1 when looking right, -1 when looking left.
var facing := 1.0


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	shape.shape = box
	shape.position = Vector2(0, -size.y / 2.0)
	add_child(shape)
	_safe = position


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, direction * speed, speed * 10.0 * delta)
	if direction != 0.0 and signf(direction) != facing:
		facing = signf(direction)
		queue_redraw()

	velocity.y += gravity * delta
	_coyote -= delta
	_buffer -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer = JUMP_BUFFER
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = -jump_speed
		_buffer = 0.0
		_coyote = 0.0
	# Letting go early makes a shorter hop.
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	move_and_slide()

	if is_on_floor():
		_coyote = COYOTE_TIME
		if get_last_slide_collision() and get_floor_normal().is_equal_approx(Vector2.UP):
			_safe = position
	if position.y > fall_limit:
		position = _safe
		velocity = Vector2.ZERO


func _draw() -> void:
	if not draw_body:
		return
	var body := Rect2(-size.x / 2.0, -size.y, size.x, size.y)
	draw_rect(body, color)
	var eye_y := -size.y * 0.68
	for offset in [0.05, 0.3]:
		var eye := Vector2(facing * size.x * offset, eye_y)
		draw_circle(eye, 6.0, Color.WHITE)
		draw_circle(eye + Vector2(facing * 2.0, 0), 3.0, Color("222222"))
