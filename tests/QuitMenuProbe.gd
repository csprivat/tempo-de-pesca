extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var main := load("res://scenes/Main.tscn").instantiate() as Control
	get_tree().root.add_child(main)
	main._on_quit()
	assert(main._quit_confirmation.visible and not main._transition_in_progress)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://.validation/quit_menu")
		main._quit_confirmation.get_texture().get_image().save_png("res://.validation/quit_menu/confirmation.png")
	main._quit_confirmation.hide()
	main._quit_confirmation.canceled.emit()
	assert(not main._transition_in_progress)
	main.queue_free()
	await get_tree().process_frame
	var scene := load("res://scenes/FishingSpot.tscn").instantiate() as Node
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	var ui: SharedRuntimeUI = scene.get_node("SharedRuntimeUI")
	ui.toggle_pause()
	assert(get_tree().paused and ui.pause_menu.visible)
	var button := ui.pause_menu.get_node("Panel/Margin/VBox/QuitGameButton") as Button
	assert(button.text == "Sair do Jogo" and button.can_process())
	button.pressed.emit()
	assert(ui._quit_confirmation.visible and not ui._quit_in_progress)
	ui._quit_confirmation.hide()
	ui._quit_confirmation.canceled.emit()
	assert(get_tree().paused and not ui._quit_in_progress)
	button.pressed.emit()
	assert(ui._quit_confirmation.visible)
	ui._quit_confirmation.hide()
	ui._quit_confirmation.confirmed.emit()
	assert(ui._quit_in_progress and SaveManager.has_save())
	print("QUIT_MENU_OK: saved progress and requested exit while paused")
