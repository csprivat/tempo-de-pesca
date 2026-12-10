extends Node

const PREFERENCES := "user://preferences.cfg"

var fullscreen := true

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(PREFERENCES) == OK and config.has_section_key("interface", "fullscreen"):
		fullscreen = bool(config.get_value("interface", "fullscreen", true))
		_apply()
	elif DisplayServer.get_name() != "headless":
		fullscreen = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

func set_fullscreen(value: bool) -> Error:
	var config := ConfigFile.new()
	var error := config.load(PREFERENCES)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		return error
	config.set_value("interface", "fullscreen", value)
	error = config.save(PREFERENCES)
	if error == OK:
		fullscreen = value
		_apply()
	return error

func _apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() == mode:
		return
	DisplayServer.window_set_mode(mode)
	if not fullscreen:
		var screen := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var window_size := Vector2i(1280, 720).min(screen.size - Vector2i(48, 64))
		DisplayServer.window_set_size(window_size)
		DisplayServer.window_set_position(screen.position + (screen.size - window_size) / 2)
