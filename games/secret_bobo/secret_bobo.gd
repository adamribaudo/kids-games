extends Node2D
## Secret Bobo: the unicorn sprays water at the bad guys, who come one at a time.
## Wash all of them away to win; get touched and it's over.
##
## The picture of the level is $Level. The things you can stand on are the
## Block nodes under $Platforms, traced over the picture: they show faintly in
## the editor and are hidden in the game.

const Enemy := preload("res://games/secret_bobo/enemy.gd")
const Cat := preload("res://games/secret_bobo/cat.gd")
const Spray := preload("res://games/secret_bobo/spray.gd")

## Who turns up, in order.
const BAD_GUYS: Array[String] = ["worm", "fish", "dino"]
const LEVEL_WIDTH := 1697.0
## Where walkers come in: left end and right end of the ground.
const DOORS: Array[Vector2] = [Vector2(90, 640), Vector2(1560, 645)]
const NAMES := {"worm": "worm", "fish": "fish", "dino": "dinosaur"}

@onready var _player: PlatformerPlayer = $Player
@onready var _label: Label = $HUD/Status

var _spray: Node2D
var _beaten := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("141a3a"))
	$Platforms.hide()

	var cat := Cat.new()
	cat.friend = _player
	add_child(cat)
	move_child(cat, _player.get_index())

	_spray = Spray.new()
	add_child(_spray)
	_player.spray = _spray
	_send_in()


func _send_in() -> void:
	var left := BAD_GUYS.size() - _beaten
	_label.text = "Bad guys left  %d" % left
	if left == 0:
		Games.win("You washed them all away!")
		return
	var enemy := Enemy.new()
	enemy.kind = BAD_GUYS[_beaten]
	enemy.target = _player
	# Comes in at whichever end is further from the unicorn.
	var door := DOORS[1] if _player.position.x < LEVEL_WIDTH / 2.0 else DOORS[0]
	enemy.position = door - Vector2(0, 260) if Enemy.KINDS[enemy.kind].flies else door
	enemy.beaten.connect(_on_beaten)
	enemy.caught.connect(_on_caught.bind(enemy.kind))
	add_child(enemy)
	_spray.enemy = enemy


func _on_beaten() -> void:
	_beaten += 1
	_label.text = "Bad guys left  %d" % (BAD_GUYS.size() - _beaten)
	create_tween().tween_callback(_send_in).set_delay(1.0)


func _on_caught(kind: String) -> void:
	Games.lose("The %s got you!" % NAMES[kind])
