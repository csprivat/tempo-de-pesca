extends Button

const CREAM := Color("dccba6")
const INK := Color("4c3928")
const CORNERS := [Vector2(18, 15), Vector2(123, 4), Vector2(151, 45), Vector2(34, 59)]

func _ready() -> void:
	tooltip_text = ""
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state: String in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	var inscription := Label.new()
	inscription.text = "Não abra"
	inscription.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UISkin.menu_command_text(inscription, 19, INK)
	inscription.position = Vector2(47, 25)
	inscription.rotation = -0.11
	add_child(inscription)

func _draw() -> void:
	var paper := PackedVector2Array(CORNERS)
	draw_set_transform(Vector2(2, 4))
	draw_colored_polygon(paper, Color(0.17, 0.12, 0.07, 0.34))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(paper, CREAM)
	draw_colored_polygon(PackedVector2Array([CORNERS[0], Vector2(78, 36), CORNERS[1]]), Color("ebdab4"))
	paper.append(paper[0])
	draw_polyline(paper, INK, 1.3, true)
	if has_focus():
		draw_polyline(paper, Color("fff4de"), 3.0, true)
