extends CharacterBody2D
## A bad guy. Heads slowly for the unicorn; water pushes it back and wears it
## down. Emits `caught` if it touches the unicorn, `beaten` when it is washed away.

signal beaten
signal caught

## To add a bad guy: cut its picture with tools/cut_sprites.py and add a line here.
##   height: how tall it is on screen     size: the box that can be hit
##   speed: pixels a second               health: splashes it takes
##   flies: heads straight for you through the air instead of walking
##   faces_right: which way the picture looks
##   morph: movement settings for shared/morph.gdshader
const KINDS := {
	"worm": {
		"picture": preload("res://games/secret_bobo/art/worm.png"),
		"height": 100.0, "size": Vector2(80, 80), "speed": 55.0, "health": 30,
		"flies": false, "faces_right": false, "pace": 6.0,
		"morph": {"ripple": 0.035, "ripple_length": 0.4, "ripple_from": 0.3, "ripple_to": 0.6},
	},
	"fish": {
		"picture": preload("res://games/secret_bobo/art/fish.png"),
		"height": 85.0, "size": Vector2(100, 70), "speed": 85.0, "health": 45,
		"flies": true, "faces_right": true, "pace": 9.0,
		"morph": {"ripple": 0.04, "ripple_length": 0.9, "ripple_from": 0.75, "ripple_to": 0.1},
	},
	"dino": {
		"picture": preload("res://games/secret_bobo/art/dino.png"),
		"height": 145.0, "size": Vector2(90, 125), "speed": 65.0, "health": 70,
		"flies": false, "faces_right": true, "pace": 8.0,
		"morph": {"leg_swing": 0.04, "leg_line": 0.73, "leg_split": 0.585},
	},
}

const GRAVITY := 2200.0
const JUMP_SPEED := 900.0
## Sideways speed while in the air, so a jump clears a gap.
const AIR_SPEED := 260.0
const PUSH_PER_SPLASH := 45.0
const MAX_PUSH := 250.0

var kind := "worm"
var target: PlatformerPlayer
var health := 1

var _info: Dictionary
var _sprite: MorphSprite
# Holds the picture, so popping in and washing away never resize the physics body.
var _look: Node2D
var _start := Vector2.ZERO
var _push := 0.0
var _wet := 0.0
var _phase := 0.0
var _jump_wait := 0.0
var _arriving := true
var _done := false


func _ready() -> void:
	_info = KINDS[kind]
	health = _info.health
	_start = position
	# Walks on the level but does not shove the unicorn about.
	collision_layer = 0
	if _info.flies:
		collision_mask = 0
	else:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = _info.size
		shape.shape = box
		shape.position = Vector2(0, -_info.size.y / 2.0)
		add_child(shape)
	_sprite = MorphSprite.make(_info.picture, _info.height, _info.morph)
	_look = Node2D.new()
	add_child(_look)
	_look.add_child(_sprite)
	# Pops in, and cannot hurt or be hurt until it has.
	_look.scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(_look, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: _arriving = false)


func can_be_hit() -> bool:
	return not _done and not _arriving


func hit_rect() -> Rect2:
	var size: Vector2 = _info.size
	return Rect2(global_position - Vector2(size.x / 2.0, size.y), size)


func splash(direction: float) -> void:
	if not can_be_hit():
		return
	_push = clampf(_push + direction * PUSH_PER_SPLASH, -MAX_PUSH, MAX_PUSH)
	_wet = 1.0
	health -= 1
	queue_redraw()
	if health <= 0:
		_wash_away()


func _physics_process(delta: float) -> void:
	if _done or target == null:
		return
	var to := target.global_position - global_position
	var direction := signf(to.x) if absf(to.x) > 6.0 else 0.0
	_push = move_toward(_push, 0.0, 500.0 * delta)
	_jump_wait -= delta

	if _info.flies:
		var aim := to + Vector2(0, _info.size.y / 2.0 - target.size.y / 2.0)
		velocity = aim.normalized() * _info.speed + Vector2(_push, 0)
	else:
		var on_floor := is_on_floor()
		velocity.x = direction * (_info.speed if on_floor else AIR_SPEED) + _push
		velocity.y += GRAVITY * delta
		if on_floor and _jump_wait <= 0.0 and direction != 0.0 and _should_jump(to, direction):
			velocity.y = -JUMP_SPEED
			_jump_wait = 0.9
	move_and_slide()
	if position.y > 1000.0:
		position = _start
		velocity = Vector2.ZERO

	_animate(delta, direction)
	if not _arriving and hit_rect().grow(-8.0).intersects(_target_rect()):
		_done = true
		caught.emit()


## Jump at walls, when the unicorn is up above, and over a gap at the same height.
func _should_jump(to: Vector2, direction: float) -> bool:
	if is_on_wall():
		return true
	if to.y < -70.0 and absf(to.x) < 280.0:
		return true
	# The unicorn is below: just walk off the edge and drop down.
	if to.y > 40.0:
		return false
	var ahead := global_position + Vector2(direction * (_info.size.x / 2.0 + 12.0), -10.0)
	var ray := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0, 70.0), 1)
	ray.exclude = [target.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _target_rect() -> Rect2:
	var size := target.size * 0.8
	return Rect2(target.global_position - Vector2(size.x / 2.0, target.size.y * 0.9), size)


func _animate(delta: float, direction: float) -> void:
	_phase += delta * _info.pace
	_sprite.phase = _phase
	if direction != 0.0:
		_sprite.flip_h = (direction > 0.0) != _info.faces_right
	_wet = move_toward(_wet, 0.0, delta * 3.0)
	_sprite.modulate = Color.WHITE.lerp(Color(0.5, 0.8, 1.0), _wet * 0.7)
	match kind:
		"worm":
			# Bunches up and stretches out as it crawls.
			_sprite.scale.x = _sprite._base_scale.x * (1.0 + 0.07 * sin(_phase))
		"dino":
			_sprite.rotation = sin(_phase) * 0.06
		"fish":
			_sprite.position.y = sin(_phase * 0.5) * 6.0


func _wash_away() -> void:
	_done = true
	queue_redraw()
	var tween := create_tween().set_parallel()
	tween.tween_property(_look, "rotation", TAU * signf(_push if _push != 0.0 else 1.0), 0.6)
	tween.tween_property(_look, "scale", Vector2.ZERO, 0.6).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "position", position + Vector2(_push, -120.0), 0.6)
	tween.chain().tween_callback(func() -> void:
		beaten.emit()
		queue_free())


## Health bar above its head.
func _draw() -> void:
	if _done or _info.is_empty():
		return
	var width := 70.0
	var top: float = -_info.height - 22.0
	var left := health / float(_info.health)
	draw_rect(Rect2(-width / 2.0 - 2.0, top - 2.0, width + 4.0, 12.0), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(-width / 2.0, top, width * left, 8.0), Color("ff5d73"))
