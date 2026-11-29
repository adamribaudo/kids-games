@tool
class_name Pickup
extends Area2D
## Something the player collects by touching it. Emits `collected` once, then pops.

signal collected

enum Look { COIN, STAR }

@export var look := Look.COIN:
	set(value):
		look = value
		queue_redraw()
@export var radius := 18.0:
	set(value):
		radius = value
		_sync()
@export var color := Color("ffd23f"):
	set(value):
		color = value
		queue_redraw()

var _shape: CollisionShape2D
var _taken := false


func _ready() -> void:
	_shape = CollisionShape2D.new()
	_shape.shape = CircleShape2D.new()
	add_child(_shape)
	_sync()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body is CharacterBody2D:
		return
	_taken = true
	collected.emit()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.chain().tween_callback(queue_free)


func _sync() -> void:
	if _shape:
		(_shape.shape as CircleShape2D).radius = radius
	queue_redraw()


func _draw() -> void:
	if look == Look.COIN:
		draw_circle(Vector2.ZERO, radius, color.darkened(0.2))
		draw_circle(Vector2.ZERO, radius * 0.75, color)
		return
	var points := PackedVector2Array()
	for i in 10:
		var reach := radius * (1.15 if i % 2 == 0 else 0.5)
		points.append(Vector2.UP.rotated(i * TAU / 10.0) * reach)
	draw_colored_polygon(points, color)
