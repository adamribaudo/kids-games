@tool
class_name Block
extends StaticBody2D
## A solid coloured rectangle: ground, a platform, a wall.
## Its position is its top-left corner. Set the size and colour in the inspector.

@export var size := Vector2(200, 40):
	set(value):
		size = value
		_sync()
@export var color := Color("5b8c5a"):
	set(value):
		color = value
		queue_redraw()

## Lets you jump up through it from underneath and land on top.
@export var one_way := false:
	set(value):
		one_way = value
		_sync()

var _shape: CollisionShape2D


func _ready() -> void:
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_sync()


func rect() -> Rect2:
	return Rect2(position, size)


func _sync() -> void:
	if _shape:
		(_shape.shape as RectangleShape2D).size = size
		_shape.position = size / 2.0
		_shape.one_way_collision = one_way
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color)
	draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, minf(8.0, size.y))), color.lightened(0.25))
