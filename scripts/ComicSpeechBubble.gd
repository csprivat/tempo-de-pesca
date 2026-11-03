extends Panel

var points_left := false:
	set(value):
		points_left = value
		queue_redraw()

func _ready() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	resized.connect(queue_redraw)

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5 - 4.0
	var direction := 2.65 if points_left else 0.49
	var tip := Vector2(-48, size.y * 0.78) if points_left else Vector2(size.x + 76, size.y * 0.78)
	var outline := PackedVector2Array()
	var added_tip := false
	for i in range(192):
		var angle := TAU * float(i) / 192.0
		if absf(angle - direction) < 0.10:
			if not added_tip:
				outline.append(tip)
				added_tip = true
			continue
		outline.append(center + Vector2.from_angle(angle) * radius)
	draw_colored_polygon(outline, Color("fff6df"))
	outline.append(outline[0])
	draw_polyline(outline, Color("241c15"), 4.0, true)
