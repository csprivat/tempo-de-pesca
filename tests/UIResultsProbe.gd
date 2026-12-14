extends Node

const OUTPUT := "res://.validation/ui_results"
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("UI_RESULTS_FAILED: " + label)

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func capture(file_name: String) -> void:
	await settle()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
		var prefix := "720_" if DisplayServer.window_get_size().x == 1280 else ""
		check(get_viewport().get_texture().get_image().save_png(OUTPUT.path_join(prefix + file_name)) == OK, "capture saved")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await settle()
	GameState.reset_new_game()
	var act1: Node = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(act1)
	get_tree().current_scene = act1
	await settle()
	act1._hide_instruction()
	var card: CaptureCard = act1.capture_card
	check(not card.visible, "card starts hidden")
	var inventory_count := GameState.fish_inventory.size()
	card.present("tilapia", 1.25)
	await settle()
	check(card.mouse_filter == Control.MOUSE_FILTER_IGNORE, "card cannot intercept world pointer")
	check(card.get_global_rect().end.y < act1.WATER_SURFACE_Y, "card stays above fishing area")
	check(not card.effect.sprite_frames.get_animation_loop(&"capture"), "capture effect is one-shot")
	await capture("01_capture_act1.png")
	card._process(3.1)
	check(card.visible, "capture remains available for the inventory shortcut")
	card._process(2.0)
	await get_tree().create_timer(0.2).timeout
	check(not card.visible and GameState.fish_inventory.size() == inventory_count, "card expires without inventory effects")
	GameState.act_1_completed = true
	GameState.complete_act("act_1")
	act1._show_act_completion()
	check(act1._completion_effect.visible and act1.is_act_completion_open, "act I reward effect starts with conclusion")
	await capture("02_completion_act1.png")
	act1.keep_fishing_button.pressed.emit()
	check(not act1.is_act_completion_open, "act I returns to fishing")
	act1.queue_free()
	await settle()
	GameState.complete_act("act_2")
	GameState.select_map_destination("pituacu")
	var act3: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(act3)
	get_tree().current_scene = act3
	await settle()
	act3.encounter.capture_card.present("tainha", 2.43, 48.5)
	await capture("03_capture_act3.png")
	act3.encounter.capture_card.dismiss()
	act3._apply_capture_progression("traira", FishAI.SizeClass.TROPHY, true)
	act3._resume_celebration()
	check(act3._reward_effect.visible and act3.celebration_active, "act III reward starts on actual pending achievement")
	await capture("04_celebration_act3.png")
	act3.get_node("Celebration/Panel/Continue").pressed.emit()
	check(is_instance_valid(act3._ending_cutscene) and GameState.pending_pituacu_celebration, "act III continue opens the ending and retains the pending result until the credits finish")
	act3.queue_free()
	await settle()
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.pending_mare_mansa_cutscene = true
	var cinematic: MareMansaCutscene = load("res://scenes/MareMansaCutscene.tscn").instantiate()
	get_tree().root.add_child(cinematic)
	await settle()
	cinematic.shot_animation.advance(1.0)
	await capture("05_dialogue_fabio.png")
	cinematic._last_advance_msec = -1000
	check(cinematic.request_advance(), "dialogue advances")
	cinematic.shot_animation.advance(1.0)
	await capture("06_dialogue_arthur.png")
	cinematic._last_advance_msec = -1000
	check(cinematic.request_advance(), "reward shot opens")
	cinematic.shot_animation.advance(1.0)
	check(cinematic._reward_effect.visible, "reward animation starts at gift shot")
	await capture("07_mare_mansa.png")
	cinematic._last_advance_msec = -1000
	check(cinematic.request_advance(), "reward can be accepted without waiting for decorative effect")
	await settle()
	check(GameState.has_rod("rod_fabio") and not GameState.pending_mare_mansa_cutscene and not get_tree().paused, "gift persists and resumes game")
	print("UI_RESULTS_OK" if failures == 0 else "UI_RESULTS_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
