extends Node
## Autoload "Games": the list of games, switching between them, and the
## pause / win screen every game shares.
##
## A game is a folder under res://games holding main.tscn and game.tres.
## From inside a game:
##   Games.win("You did it!")   show the win screen
##   Games.lose("Oh no!")       show the try-again screen
##   Games.restart()            start this game again
##   Games.menu()               back to the game-select screen

const GAMES_DIR := "res://games"
const MENU_SCENE := "res://launcher/menu.tscn"

var list: Array[GameInfo] = []
## The game being played, or null on the game-select screen.
var current: GameInfo = null
## The last game played, so the menu can put the focus back on it.
var last_id := ""

var _overlay: CanvasLayer
var _title: Label
var _resume: Button
var _again: Button
var _back: Button
var _over := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_add_pad_buttons()
	_scan()
	_build_overlay()


## Xbox and Nintendo pads put A and B (and X and Y) in swapped places, so a
## child pressing "A" may be pressing either. Both bottom/right buttons choose
## in menus and jump; both left/top buttons are the action button.
func _add_pad_buttons() -> void:
	var extra := {
		"ui_accept": [JOY_BUTTON_A, JOY_BUTTON_B],
		"jump": [JOY_BUTTON_A, JOY_BUTTON_B],
		"action": [JOY_BUTTON_X, JOY_BUTTON_Y],
	}
	for action: String in extra:
		for button: JoyButton in extra[action]:
			var event := InputEventJoypadButton.new()
			event.device = -1
			event.button_index = button
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
	# B now chooses, so it must not also mean "cancel".
	for event in InputMap.action_get_events("ui_cancel"):
		if event is InputEventJoypadButton:
			InputMap.action_erase_event("ui_cancel", event)


## If nothing on a menu is highlighted (say, after a mouse click on empty
## space), the first press on a pad or keyboard highlights something again.
func _input(event: InputEvent) -> void:
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventKey):
		return
	if get_viewport().gui_get_focus_owner() != null:
		return
	if _overlay.visible:
		(_again if _over else _resume).grab_focus()
	elif current == null:
		var card := get_tree().get_first_node_in_group("game_cards") as Control
		if card:
			card.grab_focus()


func _scan() -> void:
	for dir in DirAccess.get_directories_at(GAMES_DIR):
		var path := "%s/%s/game.tres" % [GAMES_DIR, dir]
		if not ResourceLoader.exists(path):
			continue
		var info := load(path) as GameInfo
		if info == null:
			continue
		info.id = dir
		list.append(info)
	list.sort_custom(func(a: GameInfo, b: GameInfo) -> bool:
		return a.order < b.order if a.order != b.order else a.title < b.title)


func play(info: GameInfo) -> void:
	current = info
	last_id = info.id
	_hide_overlay()
	get_tree().change_scene_to_file(info.scene_path())


func menu() -> void:
	current = null
	_hide_overlay()
	get_tree().change_scene_to_file(MENU_SCENE)


func restart() -> void:
	_hide_overlay()
	get_tree().reload_current_scene()


func win(message := "You did it!") -> void:
	_end(message, "Play again")


func lose(message := "Oh no!") -> void:
	_end(message, "Try again")


func _end(message: String, again: String) -> void:
	if current == null or _over:
		return
	_over = true
	_show_overlay(message, again)


func _unhandled_input(event: InputEvent) -> void:
	if current == null or _over or not event.is_action_pressed("pause"):
		return
	if _overlay.visible:
		_hide_overlay()
	else:
		_show_overlay("Paused")
	get_viewport().set_input_as_handled()


func _show_overlay(message: String, again := "Start over") -> void:
	_title.text = message
	_resume.visible = not _over
	_again.text = again
	_overlay.show()
	get_tree().paused = true
	(_again if _over else _resume).grab_focus()


func _hide_overlay() -> void:
	_over = false
	_overlay.hide()
	get_tree().paused = false


func _build_overlay() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 100
	_overlay.hide()
	add_child(_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.07, 0.15, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 64)
	box.add_child(_title)

	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	box.add_child(gap)

	_resume = _overlay_button(box, "Keep playing", Color("3fa34d"), _hide_overlay)
	_again = _overlay_button(box, "Start over", Color("4d96ff"), restart)
	_back = _overlay_button(box, "Pick another game", Color("8e6bbf"), menu)


func _overlay_button(box: Container, text: String, color: Color, pressed: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(420, 76)
	style_button(button, color)
	button.pressed.connect(pressed)
	box.add_child(button)
	return button


## Big, flat, rounded button with a thick white ring when it has the focus,
## so it is easy to see where a gamepad is pointing.
func style_button(button: Button, color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.set_corner_radius_all(18)
	normal.set_content_margin_all(18)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.12)
	var down := normal.duplicate() as StyleBoxFlat
	down.bg_color = color.darkened(0.15)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_corner_radius_all(24)
	focus.set_border_width_all(6)
	focus.set_expand_margin_all(8)
	focus.border_color = Color.WHITE
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", down)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_font_size_override("font_size", 32)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
