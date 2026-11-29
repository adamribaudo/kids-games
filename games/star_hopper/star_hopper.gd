extends Node2D
## Sample platformer: collect the coins, touch the big star to finish.
## The level is the Block and Pickup nodes in main.tscn: move them, copy them, add more.

@onready var _label: Label = $HUD/Coins

var _total := 0
var _coins := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("8fd3ff"))
	for coin: Pickup in $Coins.get_children():
		_total += 1
		coin.collected.connect(_on_coin)
	$Goal.collected.connect(_on_goal)
	_update_label()


func _on_coin() -> void:
	_coins += 1
	_update_label()


func _on_goal() -> void:
	Games.win("You made it!\n%d of %d coins" % [_coins, _total])


func _update_label() -> void:
	_label.text = "Coins  %d / %d" % [_coins, _total]
