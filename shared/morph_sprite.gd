class_name MorphSprite
extends Sprite2D
## A still picture that moves: legs swing, bodies ripple, wings flap (see
## morph.gdshader for the settings), and the whole thing can squash and stretch.
## Its origin is the middle of the character's feet.
##
## Expects pictures made by tools/cut_sprites.py, which leaves an empty border
## round the character for the movement to spill into.

const SHADER := preload("res://shared/morph.gdshader")
## The empty border, as a fraction of the picture's longer side.
const BORDER := 0.12 / 1.24

var phase := 0.0:
	set(value):
		phase = value
		material.set_shader_parameter("phase", value)

var _base_scale := Vector2.ONE


## `height` is how tall the character itself should be on screen.
static func make(picture: Texture2D, height: float, settings := {}) -> MorphSprite:
	var sprite := MorphSprite.new()
	sprite.texture = picture
	var shader_material := ShaderMaterial.new()
	shader_material.shader = SHADER
	sprite.material = shader_material
	for setting: String in settings:
		shader_material.set_shader_parameter(setting, settings[setting])
	var border := BORDER * maxf(picture.get_width(), picture.get_height())
	sprite.centered = false
	sprite.offset = Vector2(-picture.get_width() / 2.0, -(picture.get_height() - border))
	sprite._base_scale = Vector2.ONE * height / (picture.get_height() - border * 2.0)
	sprite.scale = sprite._base_scale
	return sprite


func set_amount(setting: String, value: float) -> void:
	material.set_shader_parameter(setting, value)


## Positive squashes it flat and wide, negative stretches it tall and thin.
func squash(amount: float) -> void:
	scale = _base_scale * Vector2(1.0 + amount, 1.0 - amount)
