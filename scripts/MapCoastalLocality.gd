extends Control

var _label_left := false

func configure(title: String, label_left: bool = false) -> void:
	_label_left = label_left
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = title
	label.position = Vector2(20, -14)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("e2d6b2"))
	label.add_theme_color_override("font_outline_color", Color(0.06, 0.18, 0.18, 0.85))
	label.add_theme_constant_override("outline_size", 5)
	if label_left:
		label.position.x = -20 - label.get_minimum_size().x
		label.position.y = -22
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	modulate.a = 0.78

func _draw() -> void:
	draw_circle(Vector2.ZERO, 9, Color("153c3c"))
	draw_arc(Vector2.ZERO, 8, 0, TAU, 32, Color("d8b76f"), 1.5, true)
	draw_circle(Vector2.ZERO, 3, Color("e2d6b2"))
	var side := -1.0 if _label_left else 1.0
	draw_line(Vector2(10 * side, 0), Vector2(17 * side, 0), Color("d8b76f"), 1, true)
