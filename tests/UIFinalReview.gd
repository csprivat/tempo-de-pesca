extends Node

const OUTPUT := "res://.validation/final_review"
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("UI_FINAL_FAILED: " + label)

func settle() -> void:
	for i in range(6):
		await get_tree().process_frame

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	get_viewport().push_input(event)
	event = event.duplicate()
	event.pressed = false
	get_viewport().push_input(event)
	await settle()

func capture(file_name: String) -> void:
	await settle()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
		var prefix := "720_" if DisplayServer.window_get_size().x == 1280 else ""
		get_viewport().get_texture().get_image().save_png(OUTPUT.path_join(prefix + file_name))

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await settle()
	get_tree().current_scene = null
	if "--read" in OS.get_cmdline_user_args():
		check(TranslationServer.get_locale().begins_with("en"), "language restored in separate process")
		check(is_equal_approx(AudioManager.get_preferred_level("Music"), 0.37), "music restored")
		check(is_equal_approx(AudioManager.get_preferred_level("SFX"), 0.62), "effects restored")
		check(is_equal_approx(FishingHaptics.intensity, 0.35), "controller vibration restored in a separate process")
		check(GameState.money == 71, "preferences did not alter progress")
		for bus: String in ["SFX", "Water", "Fish", "UI"]:
			check(is_equal_approx(db_to_linear(AudioManager.get_bus_volume(bus)), 0.62), "effects bus restored: " + bus)
		AudioManager.set_preferred_level("SFX", 0)
		check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "zero volume mutes")
		AudioManager.set_preferred_level("SFX", 0.62)
		check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "raising volume unmutes")
		SaveManager.delete_save()
		var preferences := ConfigFile.new()
		check(preferences.load("user://preferences.cfg") == OK and preferences.get_value("interface", "locale") == "en", "new game reset preserves preferences")
		Localization.set_language("pt_BR")
	else:
		GameState.reset_new_game()
		GameState.add_money(71)
		check(SaveManager.save_game(), "isolated progress saved")
		var main: Control = load("res://scenes/Main.tscn").instantiate()
		get_tree().root.add_child(main)
		main._on_options()
		var language := main._options_panel.find_child("LanguageSelect", true, false) as OptionButton
		language.select(0)
		language.item_selected.emit(0)
		check(main._options_panel.find_child("MusicVolume", true, false) != null, "music control retained")
		check(main._options_panel.find_child("SFXVolume", true, false) != null, "effects control retained")
		(main._options_panel.find_child("MusicVolume", true, false) as HSlider).value = 0.37
		(main._options_panel.find_child("SFXVolume", true, false) as HSlider).value = 0.62
		var vibration := main._options_panel.find_child("VibrationIntensity", true, false) as HSlider
		check(is_equal_approx(vibration.value, FishingHaptics.DEFAULT_INTENSITY), "vibration slider starts at default intensity")
		vibration.value = 0.0
		check(is_zero_approx(FishingHaptics.intensity), "zero disables controller vibration")
		vibration.value = 0.35
		check(is_equal_approx(FishingHaptics.intensity, 0.35), "vibration slider applies the selected intensity")
		await capture("01_options_pt.png")
		language.select(1)
		language.item_selected.emit(1)
		check(main.btn_maps.text == "Maps", "live translation")
		await capture("02_options_en.png")
		await key(KEY_ESCAPE)
		check(not main._options_panel.visible and main.btn_continue.has_focus(), "options escape restores focus")
		main._on_maps()
		await settle()
		await capture("03_maps_en.png")
		await key(KEY_ESCAPE)
		check(main._map_selection_panel == null and main.btn_continue.has_focus(), "map escape restores menu focus")
		main.queue_free()
		await settle()
		for entry: Dictionary in MapRegistry.get_all_map_entries():
			GameState.reset_new_game()
			GameState.complete_act("act_1")
			GameState.complete_act("act_2")
			GameState.select_map_destination(entry.map_id)
			var scene: Node = load(entry.scene_path).instantiate()
			get_tree().root.add_child(scene)
			await settle()
			var ui := scene.get_node("SharedRuntimeUI") as SharedRuntimeUI
			await key(KEY_ESCAPE)
			check(ui.current_modal == SharedRuntimeUI.Modal.PAUSE and ui.resume_button.has_focus(), "pause focus: " + entry.map_id)
			await key(KEY_SPACE)
			check(ui.current_modal == SharedRuntimeUI.Modal.NONE, "keyboard resume: " + entry.map_id)
			var phase: int = scene.current_phase if entry.map_id == "dique_do_tororo" else scene.fishing.current_phase
			check(phase == 0, "resume key does not cast: " + entry.map_id)
			await key(KEY_E)
			check(ui.current_modal == SharedRuntimeUI.Modal.NONE, "equipment shortcut removed: " + entry.map_id)
			await key(KEY_L)
			check(ui.current_modal == SharedRuntimeUI.Modal.SHOP, "shop shortcut: " + entry.map_id)
			await key(KEY_ESCAPE)
			check(ui.current_modal == SharedRuntimeUI.Modal.NONE, "shop escape: " + entry.map_id)
			check(not scene.get_node("UI/FishingFightHUD").visible, "meters hidden outside fight: " + entry.map_id)
			await capture("04_hud_" + entry.map_id + ".png")
			scene.queue_free()
			await settle()
		# Leave a known progress snapshot for the separate-process read check.
		GameState.reset_new_game()
		GameState.add_money(71)
		SaveManager.save_game()
	print("UI_FINAL_OK" if failures == 0 else "UI_FINAL_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
