class_name UIMotion
extends RefCounted

const FOCUS_SECONDS := 0.12
const PANEL_SECONDS := 0.22
const CLOSE_SECONDS := 0.14
const REWARD_SECONDS := 0.34
const PREFERENCES := "user://preferences.cfg"
const ACTIVE := &"ui_motion_tween"
const TEXT_REVEAL_SECONDS := 0.50
const TEXT_STAGGER_SECONDS := 0.04
const TEXT_EXIT_SECONDS := 0.20
const TEXT_RISE_PIXELS := 12.0
const TEXT_BLUR_PIXELS := 3.0
const TEXT_REVEAL_SHADER := preload("res://shaders/dialogue_text_reveal.gdshader")
const TEXT_LAYER := &"ui_motion_text_layer"
static var _loaded := false
static var reduced := false

static func load_preferences() -> void:
	if _loaded:
		return
	var config := ConfigFile.new()
	config.load(PREFERENCES)
	reduced = bool(config.get_value("interface", "reduced_motion", false))
	_loaded = true

static func set_reduced(value: bool) -> Error:
	load_preferences()
	reduced = value
	var config := ConfigFile.new()
	var error := config.load(PREFERENCES)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		return error
	config.set_value("interface", "reduced_motion", value)
	return config.save(PREFERENCES)

static func stop(control: Control) -> void:
	if control.has_meta(ACTIVE):
		var previous: Tween = control.get_meta(ACTIVE)
		if previous != null and previous.is_valid():
			previous.kill()
		control.remove_meta(ACTIVE)

static func reset(control: Control) -> void:
	stop(control)
	control.modulate.a = 1.0

static func reveal(control: Control, seconds: float = PANEL_SECONDS, start_alpha: float = 0.0) -> void:
	load_preferences()
	stop(control)
	control.modulate.a = 1.0
	if reduced or not control.is_inside_tree():
		return
	control.modulate.a = start_alpha
	var tween := control.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	control.set_meta(ACTIVE, tween)
	tween.tween_property(control, "modulate:a", 1.0, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func move(control: Control, target: Vector2, immediate: bool = false) -> void:
	load_preferences()
	stop(control)
	if reduced or immediate:
		control.position = target
		return
	var tween := control.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	control.set_meta(ACTIVE, tween)
	tween.tween_property(control, "position", target, FOCUS_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func fade_out(control: Control) -> void:
	load_preferences()
	stop(control)
	if reduced:
		control.hide()
		control.modulate.a = 1.0
		return
	var tween := control.create_tween()
	control.set_meta(ACTIVE, tween)
	tween.tween_property(control, "modulate:a", 0.0, CLOSE_SECONDS)
	tween.tween_callback(control.hide)

static func reveal_dialog(dialog: Window) -> void:
	if dialog.visible:
		for child in dialog.get_children(true):
			if child is Control:
				reveal(child)

static func reveal_text(label: Label, delay: float = 0.0) -> void:
	load_preferences()
	finish_text(label)
	if reduced or not label.is_visible_in_tree() or label.text.is_empty():
		return
	# Keep the original label in the layout and blur only a temporary copy of its glyphs.
	var copy := label.duplicate(0) as Label
	var layer := CanvasGroup.new()
	var surface := ShaderMaterial.new()
	surface.shader = TEXT_REVEAL_SHADER
	surface.set_shader_parameter(&"blur_radius", TEXT_BLUR_PIXELS)
	layer.material = surface
	layer.position.y = TEXT_RISE_PIXELS
	layer.self_modulate.a = 0.0
	label.add_child(layer)
	layer.add_child(copy)
	copy.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	copy.position = Vector2.ZERO
	copy.size = label.size
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.add_theme_font_override("font", label.get_theme_font("font"))
	copy.add_theme_font_size_override("font_size", label.get_theme_font_size("font_size"))
	copy.add_theme_color_override("font_color", label.get_theme_color("font_color"))
	copy.add_theme_constant_override("line_spacing", label.get_theme_constant("line_spacing"))
	label.self_modulate.a = 0.0
	label.set_meta(TEXT_LAYER, layer)
	var tween := label.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	label.set_meta(ACTIVE, tween)
	tween.tween_interval(delay)
	tween.tween_callback(func() -> void: copy.size = label.size)
	tween.set_parallel(true).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(layer, "position:y", 0.0, TEXT_REVEAL_SECONDS)
	tween.tween_property(layer, "self_modulate:a", 1.0, TEXT_REVEAL_SECONDS)
	tween.tween_property(surface, "shader_parameter/blur_radius", 0.0, TEXT_REVEAL_SECONDS)
	tween.chain().tween_callback(finish_text.bind(label))

static func finish_text(label: Label) -> bool:
	if not label.has_meta(TEXT_LAYER):
		return false
	stop(label)
	var layer: CanvasGroup = label.get_meta(TEXT_LAYER)
	label.remove_meta(TEXT_LAYER)
	label.remove_child(layer)
	layer.queue_free()
	label.self_modulate.a = 1.0
	return true
