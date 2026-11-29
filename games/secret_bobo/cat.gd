extends Node2D
## The winged cat: flies along just behind and above the unicorn.
## Only for company; it touches nothing.

const PICTURE := preload("res://games/secret_bobo/art/cat.png")

## Who to follow. Set by the game.
var friend: PlatformerPlayer

var _sprite: MorphSprite
var _phase := 0.0


func _ready() -> void:
	_sprite = MorphSprite.make(PICTURE, 70.0, {
		"flap": 0.3, "flap_line": 0.386, "flap_left": 0.25, "flap_right": 0.63,
		"leg_swing": 0.02, "leg_line": 0.68,
	})
	add_child(_sprite)
	if friend:
		position = _spot()


func _process(delta: float) -> void:
	if friend == null:
		return
	_phase += delta * 15.0
	_sprite.phase = _phase
	_sprite.position.y = sin(_phase / 5.0) * 8.0
	var before := position.x
	position = position.lerp(_spot(), 1.0 - exp(-delta * 3.5))
	var moved := position.x - before
	if absf(moved) > 0.4:
		_sprite.flip_h = moved < 0.0
	else:
		_sprite.flip_h = friend.facing < 0.0
	_sprite.rotation = clampf(moved * 0.02, -0.25, 0.25)


func _spot() -> Vector2:
	return friend.position + Vector2(-friend.facing * 85.0, -125.0)
