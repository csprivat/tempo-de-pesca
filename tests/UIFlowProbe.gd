extends Node

const OUTPUT := "res://.validation/ui_flow"
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("UI_FLOW_FAILED: " + label)

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func wait_transition() -> void:
	var deadline := Time.get_ticks_msec() + 20000
	while SceneTransition.busy and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	check(not SceneTransition.busy, "transition completes before deadline")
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
	SaveManager.delete_save()
	GameState.reset_new_game()
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	get_tree().current_scene = main
	main.btn_new_game.pressed.emit()
	check(SceneTransition.busy and get_tree().paused, "new game starts protected transition")
	check(not SceneTransition._loader.visible, "loader absent on initial fade")
	check(SceneTransition.change_to("res://scenes/Main.tscn") == ERR_BUSY, "duplicate transition rejected")
	await wait_transition()
	var intro := get_tree().current_scene
	check(intro.scene_file_path == "res://scenes/Intro.tscn", "new game reaches intro")
	intro.set_process(false)
	check(intro._continue.has_focus(), "intro primary action receives focus")
	intro._process(20.0)
	check(intro.current_scene == 0, "intro waits for confirmation after revealing text")
	intro._show_scene(0)
	for index in range(intro.PASSAGES.size()):
		check(intro.current_scene == index, "intro passage order")
		intro._continue.pressed.emit()
		check(intro.text_label.visible_characters == intro.text_label.get_total_character_count(), "confirm reveals full text before advancing")
		await capture("0%d_intro.png" % (index + 1))
		intro._continue.pressed.emit()
	await wait_transition()
	var act1 := get_tree().current_scene
	check(act1.scene_file_path == "res://scenes/FishingSpot.tscn", "intro reaches act I")
	check(SaveManager.has_save() and act1.current_phase == act1.Phase.NAVIGATE, "initial save and navigation preserved")
	await capture("05_entry_act1.png")
	var dique_ui := act1.get_node("SharedRuntimeUI") as SharedRuntimeUI
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	dique_ui._input(pad)
	check(SharedRuntimeUI.control_tip("fight_hud_intro").begins_with("RT"), "fight prompt switches to controller")
	var key := InputEventKey.new()
	key.keycode = KEY_W
	key.pressed = true
	dique_ui._input(key)
	check(SharedRuntimeUI.control_tip("fight_hud_intro").begins_with("W"), "fight prompt switches back to keyboard")
	var hud: FishingFightHUD = act1.fight_hud
	hud.configure_fight(100.0, 100.0)
	hud.show_fight()
	hud.update_resistance(90.0, 30.0, true)
	check(hud._line_warning.visible and hud._fish_icon.self_modulate == UISkin.GOLD, "tension and exhaustion are indicated together")
	hud.hide_and_reset()
	check(not hud._line_warning.visible and hud._fish_icon.self_modulate == Color.WHITE, "fight reset clears both indicators")
	dique_ui.toggle_pause()
	dique_ui._options_button.pressed.emit()
	check(dique_ui.current_modal == SharedRuntimeUI.Modal.OPTIONS and get_tree().paused, "options opens during pause")
	var display := dique_ui._options_panel.find_child("DisplayMode", true, false) as OptionButton
	var initial_mode := 1 if DisplayPreferences.fullscreen else 0
	var alternate_mode := 1 - initial_mode
	display.item_selected.emit(alternate_mode)
	var preferences := ConfigFile.new()
	check(preferences.load(DisplayPreferences.PREFERENCES) == OK and preferences.get_value("interface", "fullscreen", null) == (alternate_mode == 1), "display mode persists")
	display.item_selected.emit(initial_mode)
	dique_ui._handle_cancel()
	check(dique_ui.current_modal == SharedRuntimeUI.Modal.PAUSE and get_tree().paused and dique_ui._options_button.has_focus(), "options restores pause and focus")
	dique_ui._fish_inventory_button.pressed.emit()
	check(dique_ui._fish_inventory._back.has_focus(), "empty fish collection focuses Back")
	dique_ui._handle_cancel()
	check(dique_ui._fish_inventory_button.has_focus() and get_tree().paused, "collection returns focus to pause")
	dique_ui.resume_gameplay()
	GameState.caught_fish["tilapia"] = {"count": 1, "biggest_weight": 1.0}
	check(SaveManager.save_game() and SaveManager.load_game(), "save without fish locations loads")
	_check_fish_collection(dique_ui, "tilapia", "Location not recorded" if TranslationServer.get_locale().begins_with("en") else "Local não registrado")
	dique_ui._handle_cancel()
	dique_ui.resume_gameplay()
	GameState.add_fish_to_inventory("tilapia", 1.2)
	GameState.add_fish_to_inventory("tilapia", 1.4)
	check(GameState.caught_fish["tilapia"]["map_ids"] == ["dique_do_tororo"], "repeat captures deduplicate location")
	GameState.clear_fish_inventory()
	check(SaveManager.save_game() and SaveManager.load_game(), "collection survives save reload")
	_check_fish_collection(dique_ui, "tilapia", "Dique do Tororó")
	var weights := dique_ui._fish_inventory._weights.text.replace(",", ".")
	check(weights.contains("1.00 kg") and weights.contains("1.40 kg"), "legacy single catch and new weight records appear after reload")
	await capture("05_fish_collection.png")
	dique_ui._handle_cancel()
	dique_ui.resume_gameplay()
	var first := FishingCatchTransaction.commit(GameState, SaveManager, "carpa", 0.2)
	check(first.committed and first.first_species, "capture transaction identifies a new species")
	act1.capture_card.present("carpa", 0.2, 12.0, first.first_species)
	await settle()
	check(act1.capture_card._collection_button.visible, "capture offers a link during navigation")
	act1.capture_card._collection_button.pressed.emit()
	check(dique_ui.current_modal == SharedRuntimeUI.Modal.FISH and get_tree().paused, "capture opens the collection directly")
	check(dique_ui._fish_inventory._species_name.text == act1.capture_card._species.text, "capture selects the matching species")
	dique_ui._handle_cancel()
	check(dique_ui.current_modal == SharedRuntimeUI.Modal.NONE and not get_tree().paused, "closing capture collection resumes fishing")
	act1._return_to_menu_after_act_completion()
	await wait_transition()
	check(get_tree().current_scene.scene_file_path == "res://scenes/Main.tscn", "return to menu")
	check(get_tree().current_scene.btn_continue.visible, "continue available after intro")
	get_tree().current_scene.btn_continue.pressed.emit()
	await wait_transition()
	check(get_tree().current_scene.scene_file_path == "res://scenes/FishingSpot.tscn", "continue returns to saved act")
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	for map_id: String in ["itacimirim", "pituacu"]:
		var ui := get_tree().current_scene.get_node("SharedRuntimeUI") as SharedRuntimeUI
		ui.toggle_pause()
		ui.open_map_selection()
		ui._on_map_selection_requested(map_id)
		await wait_transition()
		check(get_tree().current_scene.scene_file_path == MapRegistry.get_scene_path(map_id), "pause map routing: " + map_id)
		check(GameState.current_map_id == map_id and not get_tree().paused, "destination state: " + map_id)
		await capture("06_entry_" + map_id + ".png")
		var species_id := "carapicu" if map_id == "itacimirim" else "traira"
		GameState.add_fish_to_inventory(species_id, 1.2)
		var destination_ui := get_tree().current_scene.get_node("SharedRuntimeUI") as SharedRuntimeUI
		check(SaveManager.save_game() and SaveManager.load_game(), "first capture order survives reload")
		_check_fish_collection(destination_ui, species_id, MapRegistry.get_map_metadata(map_id)["display_name"])
		check(destination_ui._fish_inventory._list.get_child(0).text == FishData.get_species("tilapia")["name_en" if TranslationServer.get_locale().begins_with("en") else "name_pt"], "older discovery stays first")
		check(destination_ui._fish_inventory._list.get_children().back().text == destination_ui._fish_inventory._species_name.text, "new discoveries appear at the end")
		destination_ui._handle_cancel()
		destination_ui.resume_gameplay()
	check(SceneTransition.change_to("res://scenes/missing_ui_flow.tscn") == ERR_FILE_NOT_FOUND, "missing path leaves active scene intact")
	check(not SceneTransition.busy, "invalid path does not lock navigation")
	# Exercise the recovery view without corrupting any real game resources.
	check(SceneTransition.change_to("res://scenes/Intro.tscn") == OK, "skip-route setup")
	await wait_transition()
	intro = get_tree().current_scene
	intro.set_process(false)
	intro._restore_after_failure()
	check(not intro._continue.disabled and intro._retry, "intro failure permits retry")
	await capture("07_intro_retry.png")
	SceneTransition._update_loading_view(ResourceLoader.THREAD_LOAD_IN_PROGRESS, 100)
	check(not SceneTransition._loader.visible, "fast load has no spinner")
	SceneTransition._update_loading_view(ResourceLoader.THREAD_LOAD_IN_PROGRESS, 400)
	check(SceneTransition._loader.visible, "spinner requires pending resource load")
	SceneTransition._update_loading_view(ResourceLoader.THREAD_LOAD_LOADED, 400)
	check(not SceneTransition._loader.visible, "spinner hides as soon as load completes")
	SceneTransition.busy = true
	SceneTransition._path = "res://scenes/Intro.tscn"
	SceneTransition._previous_paused = false
	SceneTransition._failure = intro._restore_after_failure
	SceneTransition._shade.modulate.a = 1
	SceneTransition.show()
	SceneTransition._fail(ERR_CANT_OPEN)
	check(SceneTransition._error_panel.visible and get_tree().paused, "failed load has recoverable overlay")
	await capture("08_transition_recovery.png")
	SceneTransition._dismiss_error()
	check(not SceneTransition.busy and not get_tree().paused and intro._retry, "failure restores source interaction")
	intro.skip_button.pressed.emit()
	await wait_transition()
	check(not SceneTransition.busy and get_tree().current_scene.scene_file_path == MapRegistry.get_scene_path(GameState.current_map_id), "skip reaches selected destination")
	# Destination-driven pause must survive the reveal of the scene.
	GameState.select_map_destination("itacimirim")
	GameState.completed_act_ids.erase("act_2")
	GameState.pending_mare_mansa_cutscene = true
	check(MapRegistry.route_to_map(get_tree(), "itacimirim") == OK, "pending narrative route accepted")
	await wait_transition()
	check(get_tree().paused and get_tree().current_scene._mare_mansa_cutscene != null, "transition preserves narrative pause")
	if get_tree().current_scene._mare_mansa_cutscene != null:
		get_tree().current_scene._mare_mansa_cutscene.queue_free()
	await settle()
	get_tree().paused = false
	get_tree().current_scene.queue_free()
	await settle()
	print("UI_FLOW_OK" if failures == 0 else "UI_FLOW_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)

func _check_fish_collection(ui: SharedRuntimeUI, species_id: String, location: String) -> void:
	ui.toggle_pause()
	ui._fish_inventory_button.pressed.emit()
	var view := ui._fish_inventory
	var species := FishData.get_species(species_id)
	var english := TranslationServer.get_locale().begins_with("en")
	var species_name: String = species["name_en" if english else "name_pt"]
	for button: Button in view._list.get_children():
		if button.text == species_name:
			button.grab_focus()
			break
	check(view._species_name.text == species_name, "focus opens species card: " + species_id)
	check(view._portrait.texture is AtlasTexture, "card uses the fish sprite: " + species_id)
	check(view._locations.text.contains(location), "card displays recorded location: " + species_id)
