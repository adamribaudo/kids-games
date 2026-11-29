extends Node2D
## Sample top-down game: find every carrot, against the clock.
## Carrots land in new places each time, never inside a hedge (the Block nodes).

const CARROTS := 10
const FIELD := Rect2(70, 110, 1140, 540)
const CARROT_COLOR := Color("ff8c1a")

@onready var _label: Label = $HUD/Status

var _left := CARROTS
var _time := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("8ccf6b"))
	var placed: Array[Vector2] = [$Bunny.position]
	for i in CARROTS:
		var carrot := Pickup.new()
		carrot.color = CARROT_COLOR
		carrot.position = _free_spot(placed)
		placed.append(carrot.position)
		carrot.collected.connect(_on_carrot)
		add_child(carrot)


func _process(delta: float) -> void:
	_time += delta
	_label.text = "Carrots left  %d      Time  %.1f" % [_left, _time]


func _on_carrot() -> void:
	_left -= 1
	if _left == 0:
		set_process(false)
		Games.win("All the carrots!\n%.1f seconds" % _time)


## A random point in the field that is clear of hedges and of everything placed so far.
func _free_spot(placed: Array[Vector2]) -> Vector2:
	var spot := FIELD.get_center()
	for attempt in 200:
		spot = FIELD.position + Vector2(randf(), randf()) * FIELD.size
		if _is_clear(spot, placed):
			break
	return spot


func _is_clear(spot: Vector2, placed: Array[Vector2]) -> bool:
	for block: Block in $Blocks.get_children():
		if block.rect().grow(40).has_point(spot):
			return false
	for other in placed:
		if other.distance_to(spot) < 110.0:
			return false
	return true
