extends Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.85
	var english := TranslationServer.get_locale().begins_with("en")
	var directions := ["N", "E" if english else "L", "S", "W" if english else "O"]
	var positions := [Vector2(75, 0), Vector2(150, 75), Vector2(75, 150), Vector2(0, 75)]
	for i in range(4):
		var label := Label.new()
		label.text = directions[i]
		label.position = positions[i]
		label.size = Vector2(30, 30)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_color", Color("ead9ad"))
		label.add_theme_color_override("font_outline_color", Color("183c38"))
		label.add_theme_constant_override("outline_size", 3)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)

func _draw() -> void:
	var center := Vector2(90, 90)
	var ink := Color("183c38")
	var gold := Color("d8b76f")
	var sand := Color("ead9ad")
	draw_arc(center, 45, 0, TAU, 96, Color(gold, 0.5), 1, true)
	draw_arc(center, 48, 0, TAU, 96, Color(ink, 0.6), 1, true)
	for i in range(8):
		var angle := -PI / 2 + i * PI / 4
		var forward := Vector2(cos(angle), sin(angle))
		var side := Vector2(-forward.y, forward.x)
		var tip := center + forward * (58.0 if i % 2 == 0 else 34.0)
		var left := center + side * 8
		var right := center - side * 8
		draw_colored_polygon(PackedVector2Array([center, left, tip]), sand if i == 0 else gold)
		draw_colored_polygon(PackedVector2Array([center, right, tip]), ink)
		draw_polyline(PackedVector2Array([left, tip, right]), gold, 1, true)
	draw_circle(center, 6, ink)
	draw_arc(center, 6, 0, TAU, 32, sand, 1, true)
