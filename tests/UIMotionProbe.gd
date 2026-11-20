extends Node

const Motion = preload("res://scripts/UIMotion.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("UI_MOTION_FAILED: " + message)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func settle() -> void:
	for i in range(5):
		await get_tree().process_frame

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	SaveManager.delete_save()
	check(Motion.set_reduced(false) == OK, "motion preference saves")
	var main = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await settle()
	for i in range(30):
		main.btn_options.grab_focus()
		main._how_to_button.grab_focus()
		main.btn_new_game.grab_focus()
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	check(main._focus_target == main.btn_new_game, "latest focus wins")
	check(main._focus_marker.visible, "focus indicator visible")
	for viewport_size in [Vector2i(1920,1080), Vector2i(1280,720)]:
		get_tree().root.size = viewport_size
		main.size = Vector2(viewport_size)
		main._layout_presentation()
		await settle()
		var expected: Vector2 = main._presentation.get_global_transform().affine_inverse() * main.btn_new_game.global_position + Vector2(-12,8)
		check(main._focus_marker.position.distance_to(expected) < 0.1, "indicator follows resize")
	main._on_options()
	check(main._options_panel.visible, "options immediate")
	main._close_options()
	main._on_options()
	await get_tree().create_timer(0.3).timeout
	check(is_equal_approx(main._options_panel.modulate.a,1.0), "rapid reopen completes")
	main._set_reduced_motion(true)
	var preferences := ConfigFile.new()
	check(preferences.load("user://preferences.cfg") == OK, "preferences load")
	check(preferences.get_value("interface", "reduced_motion", false), "reduced motion persisted")
	main._close_options()
	main._open_how_to_play()
	check(main._how_to_guide.modulate.a == 1.0, "reduced guide immediate")
	main._how_to_guide._close()
	check(main._how_to_button.has_focus(), "guide restores focus immediately")
	check(Motion.set_reduced(false) == OK, "restore motion")
	main._on_quit()
	await settle()
	main._quit_confirmation.hide()
	main.queue_free()
	await settle()
	get_tree().root.size = Vector2i(1920,1080)
	var scene = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	await settle()
	var ui = scene.get_node("SharedRuntimeUI")
	ui._open_pause()
	ui._open_how_to_play()
	await get_tree().create_timer(0.3).timeout
	check(ui._how_to_guide.modulate.a == 1.0 and get_tree().paused, "guide animates while gameplay paused")
	ui._how_to_guide._close()
	ui.resume_gameplay()
	ui.toggle_shop()
	var shop = ui._gerson_shop
	await settle()
	check(shop._gerson_idle_time > 0.0, "Gerson animates while the shop is visible")
	for i in range(30):
		shop.select_tab(i % 3)
	await get_tree().create_timer(0.3).timeout
	for i in range(3):
		check(shop.pages[i].visible == (i == 2), "only latest tab visible")
		check(shop.pages[i].modulate.a == 1.0, "no stale opacity")
	var money_before: int = GameState.money
	ui._refresh_shop()
	ui.close_shop()
	ui.toggle_shop()
	await get_tree().create_timer(0.3).timeout
	check(ui.shop_panel.modulate.a == 1.0, "shop reopening completes")
	check(GameState.money == money_before, "presentation does not change money")
	ui.close_shop()
	check(shop._gerson_idle_time == 0.0 and not shop.is_processing(), "closing the shop resets Gerson's pose")
	check(Motion.set_reduced(true) == OK, "reduce shop motion")
	ui.toggle_shop()
	await settle()
	check(shop._gerson_idle_time == 0.0, "Gerson stays still with reduced motion")
	check(shop._greeting.self_modulate.a == 1.0 and shop._greeting_reply.self_modulate.a == 1.0, "reduced motion shows the whole greeting immediately")
	ui.close_shop()
	check(Motion.set_reduced(false) == OK, "restore shop motion")
	var card := CaptureCard.new()
	scene.add_child(card)
	card.present("tilapia",1.0)
	await get_tree().create_timer(0.1).timeout
	Motion.fade_out(card)
	card.present("carpa",2.0)
	await get_tree().create_timer(0.5).timeout
	check(card.visible and card.modulate.a == 1.0, "old close cannot hide new capture")
	check(card._details.text.begins_with("2.00"), "latest capture data retained")
	card.dismiss()
	check(not card.visible and card.modulate.a == 1.0, "dismiss is immediate and resets opacity")
	scene.queue_free()
	await settle()
	print("UI_MOTION_OK" if failures == 0 else "UI_MOTION_FAILED_COUNT=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
