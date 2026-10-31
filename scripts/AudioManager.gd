extends Node

var music_players: Dictionary = {}
var sfx_players: Dictionary = {}
var _music_fades: Dictionary = {}
const PREFERENCES_PATH := "user://preferences.cfg"
const MENU_CLICK: AudioStream = preload("res://assets/audio/sfx/menu_selection_click.wav")
var _preferred_levels := {"Music": 1.0, "SFX": 1.0}

func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_ensure_bus("Water")
	_ensure_bus("Fish")
	_ensure_bus("UI")
	var preferences := ConfigFile.new()
	if preferences.load(PREFERENCES_PATH) == OK:
		for bus: String in ["Music", "SFX"]:
			var saved: Variant = preferences.get_value("audio", bus, 1.0)
			if (saved is float or saved is int) and is_finite(float(saved)):
				_preferred_levels[bus] = clampf(float(saved), 0.0, 1.0)
	for bus: String in ["Music", "SFX"]:
		_apply_preferred_level(bus)

func get_preferred_level(bus: String) -> float:
	return float(_preferred_levels.get(bus, 1.0))

func set_preferred_level(bus: String, value: float) -> Error:
	if not _preferred_levels.has(bus) or not is_finite(value):
		return ERR_INVALID_PARAMETER
	_preferred_levels[bus] = clampf(value, 0.0, 1.0)
	_apply_preferred_level(bus)
	var preferences := ConfigFile.new()
	preferences.load(PREFERENCES_PATH)
	preferences.set_value("audio", bus, _preferred_levels[bus])
	return preferences.save(PREFERENCES_PATH)

func _apply_preferred_level(bus: String) -> void:
	var level := get_preferred_level(bus)
	var buses: Array = ["SFX", "Water", "Fish", "UI"] if bus == "SFX" else ["Music"]
	for target: String in buses:
		set_bus_volume(target, linear_to_db(maxf(level, 0.0001)))
		AudioServer.set_bus_mute(AudioServer.get_bus_index(target), level <= 0.0)

func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")

func play_music(stream: AudioStream, bus: String = "Music", volume_db: float = 0.0, fade_seconds: float = 0.0) -> void:
	if stream == null:
		return
	_cancel_music_fade(bus)
	var p: AudioStreamPlayer
	if not music_players.has(bus):
		p = AudioStreamPlayer.new()
		p.bus = bus
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		music_players[bus] = p
	else:
		p = music_players[bus]
	if p.stream != stream or not p.playing:
		p.stream = stream
		p.volume_db = -60.0 if fade_seconds > 0.0 else volume_db
		p.play()
	if fade_seconds > 0.0:
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_music_fades[bus] = tween
		tween.tween_property(p, "volume_db", volume_db, fade_seconds)
	else:
		p.volume_db = volume_db

func stop_music(bus: String = "Music", fade_seconds: float = 0.0) -> void:
	_cancel_music_fade(bus)
	if not music_players.has(bus):
		return
	var p: AudioStreamPlayer = music_players[bus]
	if fade_seconds > 0.0 and p.playing:
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_music_fades[bus] = tween
		tween.tween_property(p, "volume_db", -60.0, fade_seconds)
		tween.tween_callback(p.stop)
	else:
		p.stop()

func _cancel_music_fade(bus: String) -> void:
	if _music_fades.has(bus):
		var tween: Tween = _music_fades[bus]
		if tween.is_valid():
			tween.kill()
		_music_fades.erase(bus)

func _exit_tree() -> void:
	for bus: String in music_players:
		_cancel_music_fade(bus)
		var player: AudioStreamPlayer = music_players[bus]
		player.stop()
		player.stream = null
	music_players.clear()

func play_ui_click() -> void:
	play_sfx(MENU_CLICK, "UI", -12.0)

func play_sfx(stream: AudioStream, bus: String = "SFX", volume_db: float = 0.0) -> void:
	if not stream:
		return
	var p = AudioStreamPlayer.new()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.process_mode = Node.PROCESS_MODE_ALWAYS if bus == "UI" else Node.PROCESS_MODE_INHERIT
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func set_bus_volume(bus_name: String, volume_db: float) -> void:
	var idx = AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_volume_db(idx, volume_db)

func get_bus_volume(bus_name: String) -> float:
	var idx = AudioServer.get_bus_index(bus_name)
	if idx != -1:
		return AudioServer.get_bus_volume_db(idx)
	return 0.0
