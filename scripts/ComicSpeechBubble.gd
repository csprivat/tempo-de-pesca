extends Panel

const PAPER := Color("fff6df")
const PAPER_EDGE := Color("d8e6df")

var points_left := false:
	set(value):
		points_left = value
		queue_redraw()

func _ready() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	resized.connect(queue_redraw)

func _draw() -> void:
	if size.x < 128 or size.y < 232:
		return
	var silhouette := _silhouette()
	for offset in [Vector2(3, 9), Vector2(2, 7), Vector2(1, 5)]:
		var shadow := silhouette.duplicate()
		for index in range(shadow.size()):
			shadow[index] += offset
		draw_colored_polygon(shadow, Color(0.12, 0.08, 0.05, 0.08))
	draw_colored_polygon(silhouette, PAPER_EDGE)
	draw_colored_polygon(_silhouette(false), PAPER)

func _silhouette(with_tail: bool = true) -> PackedVector2Array:
	var left := 24.0
	var top := 86.0
	var right := size.x - 24.0
	var bottom := size.y - (86.0 if with_tail else 102.0)
	var edge := Curve2D.new()
	edge.add_point(Vector2(left + 78, top + 3), Vector2(-46, 3), Vector2(size.x * 0.20, -7))
	edge.add_point(Vector2(right - 85, top), Vector2(-size.x * 0.21, -5), Vector2(56, 2))
	edge.add_point(Vector2(right - 1, top + 86), Vector2(-4, -54), Vector2(6, 55))
	if with_tail:
		edge.add_point(Vector2(right + 2, bottom - 126), Vector2(1, -25), Vector2(5, 12))
		edge.add_point(Vector2(right + 86, bottom - 62))
		edge.add_point(Vector2(right - 5, bottom - 82), Vector2(16, 1), Vector2(-3, 20))
	edge.add_point(Vector2(right - 61, bottom - 4), Vector2(48, -9), Vector2(-20, 4))
	edge.add_point(Vector2(left + 74, bottom - 2), Vector2(size.x * 0.20, 5), Vector2(-47, -4))
	edge.add_point(Vector2(left + 1, bottom - 79), Vector2(-1, 51), Vector2(-3, -57))
	edge.add_point(Vector2(left + 78, top + 3), Vector2(-46, 3))
	var points := edge.tessellate(5, 5.0)
	# The outline closes explicitly after the fill is drawn.
	points.resize(points.size() - 1)
	if points_left:
		for index in range(points.size()):
			points[index].x = size.x - points[index].x
	return points
