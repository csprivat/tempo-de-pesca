extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("MENU_AUDIO_FAILED: " + label)

func clicks() -> Array[AudioStreamPlayer]:
	var result: Array[AudioStreamPlayer] = []
	for child: Node in AudioManager.get_children():
		if child is AudioStreamPlayer and child.stream == AudioManager.MENU_CLICK:
			result.append(child)
	return result

func clear_clicks() -> void:
	# Dummy audio mixes in larger blocks than a real device; allow its buffer to drain.
	await get_tree().create_timer(AudioManager.MENU_CLICK.get_length() + 0.6).timeout
	await get_tree().process_frame
	check(clicks().is_empty(), "one-shot players released after playback")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	check(clicks().is_empty(), "initial focus is silent")
	var music: AudioStreamPlayer = AudioManager.music_players["Music"]
	main.btn_options.pressed.emit()
	check(main._options_panel.visible and clicks().size() == 1, "options opens with one click")
	check(clicks()[0].bus == "UI" and clicks()[0].volume_db == -12.0, "discreet UI mix")
	check(music.playing, "theme continues during menu action")
	var slider: HSlider = main._options_panel.find_child("SFXVolume", true, false)
	slider.value = 0.0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("UI")), "effects zero mutes UI")
	slider.value = 0.62
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("UI")), "effects restore unmutes UI")
	await clear_clicks()
	main._options_panel.find_child("CloseOptions", true, false).pressed.emit()
	check(not main._options_panel.visible and clicks().size() == 1, "back button plays once")
	await clear_clicks()
	main._on_options()
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	main._unhandled_input(cancel)
	check(not main._options_panel.visible and clicks().size() == 1, "keyboard back plays once")
	await clear_clicks()
	var panel: MapSelectionPanel = load("res://scenes/MapSelectionPanel.tscn").instantiate()
	get_tree().root.add_child(panel)
	panel.populate()
	check(clicks().is_empty(), "map population and focus are silent")
	panel._on_map_pressed("not_a_map")
	check(clicks().is_empty(), "rejected map is silent")
	get_tree().paused = true
	panel.btn_back.pressed.emit()
	check(clicks().size() == 1 and clicks()[0].can_process(), "UI sound plays while paused")
	panel.queue_free()
	await clear_clicks()
	check(music.playing, "paused UI does not stop theme")
	get_tree().paused = false
	main.queue_free()
	await get_tree().create_timer(1.0).timeout
	print("MENU_AUDIO_RESULT failures=%d duration=%.3f" % [failures, AudioManager.MENU_CLICK.get_length()])
	get_tree().quit(1 if failures else 0)
