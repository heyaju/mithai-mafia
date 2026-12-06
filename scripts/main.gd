extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Laddoo", "Jalebi", "Kaju", "Jamun", "Barfi", "Rasgulla"]
var board = Board.new()
var selected := -1
var moves := 25
var score := 0
var target := 1500
var points := 10
var busy := false
var ended := false
var buttons: Array[Button] = []
var status: Label
var hint: Label

func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://levels/level_001.json"))
	if data is Dictionary:
		moves = int(data.get("moves", 25))
		target = int(data.get("target_score", 1500))
		points = int(data.get("points_per_tile", 10))
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	var center := CenterContainer.new()
	margin.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	center.add_child(column)
	var title := make_label("MITHAI MAFIA", 72)
	column.add_child(title)
	column.add_child(make_label("Join the Sweet Gang!  |  Level 1", 34))
	status = make_label("", 36)
	column.add_child(status)
	var grid := GridContainer.new()
	grid.columns = Board.SIZE
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in range(Board.SIZE * Board.SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(116, 116)
		button.add_theme_font_size_override("font_size", 30)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(select_tile.bind(i))
		grid.add_child(button)
		buttons.append(button)
	hint = make_label("", 32)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	var restart := Button.new()
	restart.text = "Restart level"
	restart.custom_minimum_size.y = 100
	restart.add_theme_font_size_override("font_size", 36)
	restart.pressed.connect(restart_level)
	column.add_child(restart)
	board.start()
	hint.text = "Tap two neighboring sweets to match three."
	refresh()

func make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#592c36"))
	return label

func refresh() -> void:
	status.text = "Score %d / %d     Moves %d" % [score, target, moves]
	for i in range(buttons.size()):
		var t: int = board.cells[i]
		var button := buttons[i]
		button.text = ["L", "J", "K", "G", "B", "R"][t]
		button.tooltip_text = NAMES[t]
		var style := StyleBoxFlat.new()
		style.bg_color = COLORS[t]
		style.set_corner_radius_all(22)
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#713e43")
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(state, Color("#44252a"))
		button.disabled = busy or ended

func select_tile(index: int) -> void:
	if busy or ended:
		return
	if selected == index:
		selected = -1
		refresh()
		return
	if selected < 0 or not board.adjacent(selected, index):
		selected = index
		refresh()
		return
	var first := selected
	selected = -1
	board.swap(first, index)
	var hit: Array[int] = board.matches()
	if hit.is_empty():
		board.swap(first, index)
		hint.text = "No match. Try another swap."
		refresh()
		return
	busy = true
	moves -= 1
	while not hit.is_empty():
		score += hit.size() * points
		refresh()
		await get_tree().create_timer(0.18).timeout
		board.clear_and_refill(hit)
		hit = board.matches()
	if score >= target:
		ended = true
		hint.text = "Level complete! Sweet victory!"
	elif moves <= 0:
		ended = true
		hint.text = "Out of moves. Restart to try again."
	elif not board.has_move():
		board.shuffle_board()
		hint.text = "No moves left on board. Sweets shuffled!"
	else:
		hint.text = "Nice match! Keep going."
	busy = false
	refresh()

func restart_level() -> void:
	if busy:
		return
	get_tree().reload_current_scene()
