extends Button

var presentation := "available"
var caption: PanelContainer

func configure(title: String, detail: String, state: String) -> void:
	presentation = state
	for style in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	caption = PanelContainer.new()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := UISkin.box(0.94, 10)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	caption.add_theme_stylebox_override("panel", box)
	add_child(caption)
	var label := Label.new()
	label.text = title + "\n" + detail
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 19)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_child(label)
	caption.position = Vector2(-102, -90)
	caption.custom_minimum_size = Vector2(280, 66)
	for event in [focus_entered, focus_exited, mouse_entered, mouse_exited]:
		event.connect(queue_redraw)

func _draw() -> void:
	var center := size * 0.5
	var active := has_focus() or (is_hovered() and not disabled)
	var locked := presentation in ["locked", "unlocked_not_implemented"]
	var ink := Color("153c3c")
	var sand := Color("f5ead2")
	var gold := Color("d8b76f")
	var accent := Color("91aaa2") if locked else gold
	if presentation == "current":
		accent = Color("92cfbf")
	draw_line(Vector2(center.x, -24), Vector2(center.x, center.y - 35), sand, 1.5, true)
	draw_circle(center + Vector2(0, 4), 36, Color(0.02, 0.05, 0.05, 0.25))
	draw_circle(center, 34, ink)
	draw_arc(center, 32, 0, TAU, 64, accent, 2.5, true)
	draw_arc(center, 25, 0, TAU, 64, Color(accent, 0.4), 1.2, true)
	if active:
		draw_arc(center, 40, 0, TAU, 64, sand, 3, true)
	if locked:
		draw_arc(center + Vector2(0, -4), 8, PI, TAU, 24, accent, 2, true)
		draw_rect(Rect2(center + Vector2(-10, -4), Vector2(20, 17)), accent, false, 2)
	elif presentation == "completed":
		draw_polyline(PackedVector2Array([center + Vector2(-12, 0), center + Vector2(-3, 9), center + Vector2(14, -10)]), sand, 3, true)
	else:
		# Hook symbol in a concentric destination badge.
		draw_line(center + Vector2(2, -14), center + Vector2(2, 5), sand, 2.5, true)
		draw_arc(center + Vector2(-4, 5), 6, 0, PI, 20, sand, 2.5, true)
		draw_line(center + Vector2(-10, 5), center + Vector2(-10, 0), sand, 2.5, true)
		draw_line(center + Vector2(-10, 0), center + Vector2(-5, 4), sand, 2, true)
