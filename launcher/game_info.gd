class_name GameInfo
extends Resource
## What the game-select screen shows for one game.
## Save one as games/<your_game>/game.tres, next to main.tscn.

@export var title := "New Game"
@export var blurb := ""
@export var color := Color("4d96ff")
## Lower numbers come first on the game-select screen.
@export var order := 100

## The game's folder name under res://games. Filled in when the list is built.
var id := ""


func scene_path() -> String:
	return "res://games/%s/main.tscn" % id
