extends Node

func _ready() -> void:
	call_deferred("_run")

func _capture(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://.validation/world_map/" + name + ".png")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/world_map"))
	GameState.reset_new_game()
	var panel: MapSelectionPanel = load("res://scenes/MapSelectionPanel.tscn").instantiate()
	get_tree().root.add_child(panel)
	panel.populate()
	await get_tree().process_frame
	assert(panel._entry_buttons.size() == 3)
	assert(not panel._map_markers["dique_do_tororo"].disabled)
	assert(panel._map_markers["itacimirim"].disabled and panel._map_markers["pituacu"].disabled)
	await _capture("locked")
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	panel.populate()
	await get_tree().process_frame
	assert(not panel._map_markers["dique_do_tororo"].disabled)
	assert(not panel._map_markers["itacimirim"].disabled)
	assert(not panel._map_markers["pituacu"].disabled)
	assert(panel._map_markers["dique_do_tororo"].has_focus())
	await _capture("available")
	panel.configure_for_pause_menu(true)
	panel.populate()
	await get_tree().process_frame
	assert(panel._map_markers[GameState.current_map_id].disabled)
	assert(panel._selectable_map_ids.size() == 2)
	var selected := []
	panel.selection_requested.connect(func(id: String): selected.append(id))
	panel._on_map_pressed("pituacu")
	assert(selected == ["pituacu"] or GameState.current_map_id == "pituacu")
	panel.set_interaction_enabled(false)
	assert(panel.btn_back.disabled)
	panel.set_interaction_enabled(true)
	assert(not panel.btn_back.disabled)
	panel.queue_free()
	await get_tree().process_frame
	assert(SaveManager.save_game())
	var main = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	main._on_maps()
	assert(main._map_selection_panel != null and main._map_selection_panel.visible)
	main._on_map_selection_closed()
	assert(main._map_selection_panel == null and main.get_node("VBox").visible)
	main.queue_free()
	await get_tree().process_frame
	var scene = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	await get_tree().process_frame
	var ui = scene.get_node("SharedRuntimeUI")
	ui._open_pause()
	ui.open_map_selection()
	assert(ui._map_selection_panel != null and get_tree().paused)
	ui._close_map_selection()
	assert(ui.pause_menu.visible and get_tree().paused)
	ui.resume_gameplay()
	assert(not get_tree().paused)
	print("WORLD_MAP_OK")
	get_tree().quit()
