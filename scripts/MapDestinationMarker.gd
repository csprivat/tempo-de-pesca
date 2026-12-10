extends Button

const Motion = preload("res://scripts/UIMotion.gd")
const CAPTION_ORIGIN := Vector2(-102, -90)
const CAPTION_LIFT := 6.0

var _highlight := 0.0
var _highlight_tween: Tween
var _caption_style: StyleBoxFlat

var presentation := "available"
var caption: PanelContainer

func configure(title: String, detail: String, state: String) -> void:
	presentation = state
	for style in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	caption = PanelContainer.new()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_style = UISkin.menu_theme().get_stylebox("normal", "Button").duplicate() as StyleBoxFlat
	var box := _caption_style
	box.bg_color = Color("fff4de")
	box.set_border_width_all(2)
	box.border_color = Color("d1bfa1")
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	caption.add_theme_stylebox_override("panel", box)
	add_child(caption)
	var text := VBoxContainer.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_constant_override("separation", 2)
	caption.add_child(text)
	var name_label := Label.new()
	name_label.text = title
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UISkin.menu_command_text(name_label, 23, UISkin.PAPER_INK)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_child(name_label)
	var status := Label.new()
	status.text = detail
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UISkin.menu_command_text(status, 18, Color("425d53"))
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_child(status)
	caption.position = CAPTION_ORIGIN
	caption.custom_minimum_size = Vector2(280, 66)
	for event in [focus_entered, focus_exited, mouse_entered, mouse_exited]:
		event.connect(refresh_highlight)

func _has_point(point: Vector2) -> bool:
	if Rect2(Vector2.ZERO, size).has_point(point):
		return true
	if not is_instance_valid(caption):
		return false
	var reserved_caption := Rect2(CAPTION_ORIGIN - Vector2(0, CAPTION_LIFT), caption.size + Vector2(0, CAPTION_LIFT))
	var connector := Rect2(size.x * 0.5 - 10.0, reserved_caption.end.y, 20.0, -reserved_caption.end.y)
	return reserved_caption.has_point(point) or connector.has_point(point)

func refresh_highlight() -> void:
	Motion.load_preferences()
	if _highlight_tween != null and _highlight_tween.is_valid():
		_highlight_tween.kill()
	var target := 1.0 if not disabled and (is_hovered() or has_focus()) else 0.0
	if Motion.reduced or disabled or is_equal_approx(_highlight, target):
		_set_highlight(target)
		return
	_highlight_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_highlight_tween.tween_method(_set_highlight, _highlight, target, Motion.FOCUS_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _set_highlight(value: float) -> void:
	_highlight = value
	_caption_style.border_color = Color("d1bfa1").lerp(Color("356461"), value)
	var lift := 0.0 if Motion.reduced else CAPTION_LIFT * value
	caption.position = CAPTION_ORIGIN - Vector2(0, lift)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var highlight := 0.0 if disabled else _highlight
	var locked := presentation in ["locked", "unlocked_not_implemented"]
	var ink := Color("202528")
	var sand := UISkin.MENU_TEXT
	var accent := Color("aaa9a4") if locked else UISkin.MENU_TEXT
	draw_line(Vector2(center.x, caption.position.y + caption.size.y), Vector2(center.x, center.y - 35), sand, 1.5, true)
	draw_circle(center + Vector2(0, 4), 36, Color(0.02, 0.05, 0.05, 0.25))
	draw_circle(center, 34, ink.lerp(Color("3d3b39"), highlight))
	draw_arc(center, 32, 0, TAU, 64, accent, 2.5, true)
	draw_arc(center, 25, 0, TAU, 64, Color(accent, 0.4), 1.2, true)
	if highlight > 0.0:
		var radius := 40.0 if Motion.reduced else lerpf(35.0, 41.0, highlight)
		draw_arc(center, radius, 0, TAU, 64, Color(UISkin.MENU_ACCENT, highlight), 4.0 if has_focus() else 3.0, true)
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
