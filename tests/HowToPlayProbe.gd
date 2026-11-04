extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	assert(SaveManager.save_game())
	var main = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	for button in [main.btn_new_game, main.btn_continue, main.btn_maps, main.btn_options, main._how_to_button, main.btn_quit]:
		assert(button.icon != null)
	await _capture("menu_icons")
	SaveManager.delete_save()
	main._refresh_save_actions()
	assert(main.btn_new_game.icon != null and not main.btn_continue.visible)
	main._open_how_to_play()
	await get_tree().process_frame
	assert(main._how_to_guide.visible and main._how_to_guide._back.has_focus())
	await _capture("main")
	main._how_to_guide._close()
	assert(main._how_to_button.has_focus())
	main.queue_free()
	await get_tree().process_frame
	var scene = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	var ui = scene.get_node("SharedRuntimeUI")
	ui._open_pause()
	ui._open_how_to_play()
	await get_tree().process_frame
	assert(get_tree().paused and ui._how_to_guide.visible and not ui.pause_menu.visible)
	await _capture("pause")
	ui._how_to_guide._close()
	assert(get_tree().paused and ui.pause_menu.visible and ui._how_to_button.has_focus())
	ui.resume_gameplay()
	assert(not get_tree().paused)
	print("HOW_TO_PLAY_OK")
	get_tree().quit()

func _capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/how_to_play"))
	get_viewport().get_texture().get_image().save_png("res://.validation/how_to_play/" + label + ".png")
