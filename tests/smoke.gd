extends SceneTree
## Plays each game with pretend button presses and checks it can be won.
##   godot --headless --fixed-fps 60 --path . -s tests/smoke.gd

var _failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var games := root.get_node("Games")
	await _frames(5)
	_check(games.list.size() >= 3, "found %d games" % games.list.size())
	for info in games.list:
		_check(ResourceLoader.exists(info.scene_path()), "%s has main.tscn" % info.id)

	# Star Hopper: hold right and hop on every landing until the big star.
	games.play(_find(games, "star_hopper"))
	await _frames(5)
	var player: CharacterBody2D = current_scene.get_node("Player")
	Input.action_press("move_right")
	for i in 1800:
		if games._over:
			break
		if player.is_on_floor():
			Input.action_press("jump")
		else:
			Input.action_release("jump")
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("jump")
	_check(games._over, "star_hopper can be finished by running right and jumping")
	_check(paused, "the win screen pauses the game")

	# Carrot Patch: carry the bunny onto each carrot.
	games.play(_find(games, "carrot_patch"))
	await _frames(5)
	var bunny: Node2D = current_scene.get_node("Bunny")
	var carrots := current_scene.get_children().filter(func(n: Node) -> bool: return n is Pickup)
	_check(carrots.size() == 10, "carrot_patch placed %d carrots" % carrots.size())
	for carrot: Node2D in carrots:
		bunny.position = carrot.position
		await _frames(4)
	_check(games._over, "carrot_patch is won once every carrot is found")

	# Secret Bobo: stand still and nobody saves you...
	games.play(_find(games, "secret_bobo"))
	await _frames(5)
	for i in 3600:
		if games._over:
			break
		await physics_frame
	_check(games._over and current_scene._beaten == 0, "secret_bobo: a bad guy catches a unicorn that does nothing")

	# ...but keep spraying towards each bad guy and all three wash away.
	games.restart()
	await _frames(5)
	var unicorn: PlatformerPlayer = current_scene.get_node("Player")
	Input.action_press("action")
	for i in 7200:
		if games._over:
			break
		var bad_guy: Variant = current_scene._spray.enemy
		if is_instance_valid(bad_guy):
			unicorn.facing = signf(bad_guy.position.x - unicorn.position.x)
		await physics_frame
	Input.action_release("action")
	_check(games._over and current_scene._beaten == 3, "secret_bobo: spraying beats all three bad guys")

	# Pause, then back to the menu.
	games.restart()
	await _frames(5)
	var press := InputEventAction.new()
	press.action = "pause"
	press.pressed = true
	Input.parse_input_event(press)
	await _frames(3)
	_check(paused, "pause button pauses")
	games.menu()
	await _frames(5)
	_check(not paused and games.current == null, "menu() leaves the game")
	_check(root.gui_get_focus_owner() is Button, "a game card has the focus on the menu")

	# Gamepad on the menu: D-pad moves the highlight, and either of the
	# bottom/right face buttons starts the game (Xbox A, Nintendo A).
	var first := root.gui_get_focus_owner()
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	_check(root.gui_get_focus_owner() != first, "D-pad moves the menu highlight")
	await _pad(JOY_BUTTON_B)
	_check(games.current != null, "right face button starts the highlighted game")
	games.menu()
	await _frames(5)
	root.gui_release_focus()
	await _pad(JOY_BUTTON_DPAD_LEFT)
	_check(root.gui_get_focus_owner() is Button, "a pad press brings back a lost highlight")
	await _pad(JOY_BUTTON_A)
	_check(games.current != null, "bottom face button starts the highlighted game")

	print("FAILED" if _failed else "ALL OK")
	quit(1 if _failed else 0)


func _find(games: Node, id: String) -> GameInfo:
	for info: GameInfo in games.list:
		if info.id == id:
			return info
	return null


func _pad(button: JoyButton) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		_failed = true
