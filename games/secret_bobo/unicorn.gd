extends PlatformerPlayer
## The unicorn: runs and jumps like any platformer player, and sprays water
## while the action button is held.

const PICTURE := preload("res://games/secret_bobo/art/unicorn.png")
const DROPS_PER_SECOND := 26.0

## Where the water goes. Set by the game.
var spray: Node2D

var _sprite: MorphSprite
var _phase := 0.0
var _swing := 0.0
var _squash := 0.0
var _owed_drops := 0.0
var _was_on_floor := true


func _ready() -> void:
	draw_body = false
	# On its own layer, so bad guys walk into it instead of standing on it.
	collision_layer = 2
	super()
	_sprite = MorphSprite.make(PICTURE, 108.0, {"leg_line": 0.64, "leg_split": 0.54})
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	super(delta)
	_animate(delta)
	if spray and Input.is_action_pressed("action"):
		_owed_drops += DROPS_PER_SECOND * delta
		while _owed_drops >= 1.0:
			_owed_drops -= 1.0
			spray.emit(global_position + Vector2(facing * 44.0, -62.0), facing)


func _animate(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		_squash = 0.22
	_was_on_floor = on_floor
	_squash = move_toward(_squash, 0.0, delta * 1.2)

	var bob := 0.0
	if not on_floor:
		# Legs stretched out front and back for the leap.
		_phase = PI / 2.0
		_swing = move_toward(_swing, 0.07, delta)
	elif absf(velocity.x) > 40.0:
		_phase += delta * 16.0
		_swing = move_toward(_swing, 0.075, delta)
		bob = absf(sin(_phase)) * 5.0
	else:
		_swing = move_toward(_swing, 0.0, delta * 0.5)

	_sprite.phase = _phase
	_sprite.set_amount("leg_swing", _swing)
	_sprite.position.y = -bob
	_sprite.flip_h = facing < 0.0
	var breathing := sin(Time.get_ticks_msec() / 400.0) * 0.015
	var leap := -0.06 if not on_floor else 0.0
	_sprite.squash(_squash + breathing + leap)
