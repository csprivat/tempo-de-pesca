extends Node

const PREFERENCES_PATH := "user://preferences.cfg"
const DEFAULT_INTENSITY := 0.70
const AXIS_ACTIVITY_THRESHOLD := 0.5

var intensity: float = DEFAULT_INTENSITY
var _active_joypad: int = -1

func _ready() -> void:
	var preferences := ConfigFile.new()
	if preferences.load(PREFERENCES_PATH) == OK:
		var saved: Variant = preferences.get_value("controls", "vibration", DEFAULT_INTENSITY)
		if (saved is float or saved is int) and is_finite(float(saved)):
			intensity = clampf(float(saved), 0.0, 1.0)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_active_joypad = event.device
	elif event is InputEventJoypadMotion and absf(event.axis_value) >= AXIS_ACTIVITY_THRESHOLD:
		_active_joypad = event.device
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		_active_joypad = -1

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if not connected and device == _active_joypad:
		_active_joypad = -1

func set_intensity(value: float) -> Error:
	if not is_finite(value):
		return ERR_INVALID_PARAMETER
	intensity = clampf(value, 0.0, 1.0)
	if is_zero_approx(intensity) and _active_joypad in Input.get_connected_joypads():
		Input.stop_joy_vibration(_active_joypad)
	var preferences := ConfigFile.new()
	preferences.load(PREFERENCES_PATH)
	preferences.set_value("controls", "vibration", intensity)
	return preferences.save(PREFERENCES_PATH)

func play_bite() -> void:
	_play_pulse(0.32, 0.10, 0.09)

func play_line_break() -> void:
	_play_pulse(0.55, 0.85, 0.23)

func _play_pulse(weak: float, strong: float, duration: float) -> void:
	if intensity <= 0.0 or _active_joypad not in Input.get_connected_joypads():
		return
	Input.start_joy_vibration(_active_joypad, weak * intensity, strong * intensity, duration)
