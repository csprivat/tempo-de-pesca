extends Panel

const PAPER := Color("fff6df")
const OUTLINE := Color("241c15")
const STROKE_WIDTH := 4

var _body_style := StyleBoxFlat.new()
var points_left := false:
	set(value):
		points_left = value
		queue_redraw()

func _ready() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_body_style.bg_color = PAPER
	_body_style.border_color = OUTLINE
	_body_style.set_border_width_all(STROKE_WIDTH)
	_body_style.set_corner_radius_all(UISkin.CORNER_RADIUS)
	resized.connect(queue_redraw)

func _draw() -> void:
	var body := Rect2(Vector2(24, 86), size - Vector2(48, 172))
	draw_style_box(_body_style, body)
	var edge := body.position.x if points_left else body.end.x
	var inward := 1.0 if points_left else -1.0
	var tip := Vector2(-48, size.y * 0.78) if points_left else Vector2(size.x + 76, size.y * 0.78)
	var upper := Vector2(edge + inward * STROKE_WIDTH * 0.5, body.end.y - 97)
	var lower := upper + Vector2(0, 40)
	# Paint the tail over the side stroke so it reads as part of the box.
	var inset := Vector2(inward * STROKE_WIDTH, 0.0)
	draw_colored_polygon(PackedVector2Array([upper + inset, upper, tip, lower, lower + inset]), PAPER)
	draw_polyline(PackedVector2Array([upper, tip, lower]), OUTLINE, STROKE_WIDTH, true)
