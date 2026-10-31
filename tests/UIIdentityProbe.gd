extends Node

const OUTPUT := "res://.validation/ui_identity"
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("UI_IDENTITY_FAILED: " + label)

func settle() -> void:
	for i in range(6):
		await get_tree().process_frame

func capture(file_name: String) -> void:
	await settle()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
		var prefix := "720_" if DisplayServer.window_get_size().x == 1280 else ""
		get_viewport().get_texture().get_image().save_png(OUTPUT.path_join(prefix + file_name))

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		push_error("UI probe requires an isolated .validation user profile")
		get_tree().quit(1)
		return
	await settle()
	SaveManager.delete_save()
	GameState.reset_new_game()
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await settle()
	check(not main.btn_continue.visible and not main.btn_maps.visible, "new game has no empty save actions")
	check(main.btn_new_game.theme_type_variation == &"Button", "new game is primary without save")
	await capture("01_title_new_game.png")
	check(SaveManager.save_game(), "isolated save created")
	main._refresh_save_actions()
	check(main.btn_continue.visible and main.btn_maps.visible, "save actions available")
	main._focus_primary()
	await capture("02_title_continue.png")
	main.btn_new_game.pressed.emit()
	check(main._new_game_confirmation.visible and SaveManager.has_save(), "new game asks before replacing save")
	main._new_game_confirmation.hide()
	main._on_options()
	main._select_language(1)
	check(main.btn_maps.text == "Maps", "menu language selection updates labels")
	main._select_language(0)
	await capture("03_options.png")
	main._close_options()
	main.queue_free()
	await settle()
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	GameState.unlock_rod("rod_fabio")
	GameState.equip_rod("rod_fabio")
	GameState.pending_mare_mansa_cutscene = false
	GameState.pending_pituacu_celebration = false
	GameState.select_map_destination("pituacu")
	var scene: Node = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await settle()
	var ui: SharedRuntimeUI = scene.get_node("SharedRuntimeUI")
	var fight: FishingFightHUD = scene.get_node("UI/FishingFightHUD")
	check(not fight.visible, "fight meters hidden during navigation")
	check(not scene.get_node("UI/LocationLabel").visible, "map name hidden")
	check(ui._hud_bait_label.get_theme_font_size("font_size") == 18, "bait type size")
	check(ui.pause_button.get_theme_font_size("font_size") == 18, "menu type size")
	check(ui.pause_button.get_global_rect().end.y < 200, "menu stays above fishing area")
	check(ui.pause_button.get_global_rect().size.x < 150, "menu remains compact")
	check(is_equal_approx(ui.get_node("ActionUI/HUD/MinimalHUDBackground").get_theme_stylebox("panel").bg_color.a, 0.42), "HUD transparency")
	await capture("04_pituacu_navigation.png")
	ui.pause_button.pressed.emit()
	check(get_tree().paused and ui.current_modal == SharedRuntimeUI.Modal.PAUSE, "menu pauses gameplay")
	await capture("05_pause.png")
	ui.equipment_button.pressed.emit()
	check(ui.current_modal == SharedRuntimeUI.Modal.EQUIPMENT, "equipment opens from pause")
	check(ui._equipment_panel._entry_buttons.size() == 8, "equipment catalog intact")
	await capture("06_equipment.png")
	check(ui._equipment_panel.get_node("CenterContainer/PanelContainer").get_global_rect().end.x <= 1920, "equipment fits screen")
	ui._equipment_panel.close_requested.emit()
	check(ui.current_modal == SharedRuntimeUI.Modal.PAUSE, "equipment returns to pause")
	ui.get_node("PauseUI/PauseMenu/Panel/Margin/VBox/ShopFromPause").pressed.emit()
	check(ui.current_modal == SharedRuntimeUI.Modal.SHOP and not get_tree().paused, "shop opens through menu")
	await capture("07_shop.png")
	GameState.add_money(200)
	ui.dough_button.pressed.emit()
	check(GameState.money == 170 and GameState.current_bait == "massa", "real shop purchase preserved")
	ui.dough_button.pressed.emit()
	check(GameState.money == 170, "owned bait is not charged twice")
	check(ui._hud_bait_label.text == tr("bait_massa"), "HUD reflects selected bait")
	ui.close_shop_button.pressed.emit()
	check(ui.current_modal == SharedRuntimeUI.Modal.NONE, "shop closes")
	ui.open_equipment_direct()
	check(ui._equipment_panel._selectable_entries.has("bait:minhoca"), "owned bait can be selected")
	ui._equipment_panel._on_entry_pressed("bait", "minhoca")
	check(GameState.current_bait == "minhoca", "equipment selection updates real state")
	ui._equipment_panel.close_requested.emit()
	scene.fishing._show_control_tip("instruction_wait", &"wait")
	check(scene.fishing.retrieval_tutorial_label.visible, "first command hint appears")
	await get_tree().create_timer(4.2).timeout
	check(not scene.fishing.retrieval_tutorial_label.visible, "hint expires")
	scene.fishing._show_control_tip("instruction_wait", &"wait")
	check(not scene.fishing.retrieval_tutorial_label.visible, "hint is not repeated each cycle")
	# Presentation capture: populated through the HUD API; fish mechanics are
	# exercised separately by Act3Integration, not changed for this screenshot.
	fight.configure_fight(100, 100, 64, 38)
	fight.show_fight()
	check(fight.get_node("Background").get_global_rect().end.y < 200, "fight meters remain in sky")
	check(fight.mouse_filter == Control.MOUSE_FILTER_IGNORE, "meters allow gameplay pointer input")
	await capture("08_fight_hud_presentation.png")
	fight.hide_and_reset()
	check(not fight.visible, "fight HUD reset hides meters")
	scene.queue_free()
	await settle()
	for stage: Dictionary in [
		{"path": "res://scenes/FishingSpot.tscn", "image": "09_act1_navigation.png"},
		{"path": "res://scenes/Itacimirim.tscn", "image": "10_act2_navigation.png"},
	]:
		GameState.reset_new_game()
		if "Itacimirim" in stage.path:
			GameState.complete_act("act_1")
			GameState.select_map_destination("itacimirim")
		var other: Node = load(stage.path).instantiate()
		get_tree().root.add_child(other)
		get_tree().current_scene = other
		await settle()
		check(not other.get_node("UI/FishingFightHUD").visible, "other act meters hidden outside fight")
		await capture(stage.image)
		other.queue_free()
		await settle()
	print("UI_IDENTITY_OK" if failures == 0 else "UI_IDENTITY_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
