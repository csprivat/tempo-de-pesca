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
