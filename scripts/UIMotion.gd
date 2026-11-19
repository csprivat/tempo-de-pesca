class_name UIMotion
extends RefCounted

const FOCUS_SECONDS := 0.12
const PANEL_SECONDS := 0.22
const CLOSE_SECONDS := 0.14
const REWARD_SECONDS := 0.34
const PREFERENCES := "user://preferences.cfg"
const ACTIVE := &"ui_motion_tween"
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
