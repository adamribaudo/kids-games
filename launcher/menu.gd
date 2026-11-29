extends Control
## The first screen: one big card per game in res://games.

const CARD_SIZE := Vector2(340, 300)
const COLUMNS := 3


func _ready() -> void:
	var background := ColorRect.new()
	background.color = Color("1d2b53")
	background.set_anchors_preset(PRESET_FULL_RECT)
	add_child(background)

	var column := VBoxContainer.new()
	column.set_anchors_preset(PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 30)
	add_child(column)

	var title := Label.new()
	title.text = "Pick a game!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.custom_minimum_size.y = 170
	title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	column.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	column.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(center)

	var margin := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	center.add_child(margin)

	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 36)
	grid.add_theme_constant_override("v_separation", 36)
	margin.add_child(grid)

	var focus: Button = null
	for info in Games.list:
		var card := _card(info)
		grid.add_child(card)
		if focus == null or info.id == Games.last_id:
			focus = card
	if focus:
		focus.grab_focus.call_deferred()


func _card(info: GameInfo) -> Button:
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.add_to_group("game_cards")
	Games.style_button(card, info.color)
	card.pressed.connect(Games.play.bind(info))

	var box := VBoxContainer.new()
	box.set_anchors_preset(PRESET_FULL_RECT)
	box.set_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 24)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	box.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(box)

	var title := Label.new()
	title.text = info.title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 44)
	box.add_child(title)

	var blurb := Label.new()
	blurb.text = info.blurb
	blurb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.add_theme_font_size_override("font_size", 24)
	blurb.modulate.a = 0.9
	box.add_child(blurb)
	return card
