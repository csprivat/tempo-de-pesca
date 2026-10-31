extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene: ItacimirimEnvironment = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	var previous: Array[Vector2] = []
	for x: float in [1000.0, 1920.0, 2840.0]:
		scene.player.position.x = x
		scene.camera.force_update_scroll()
		scene.camera.reset_smoothing()
		await get_tree().create_timer(0.2).timeout
		var current: Array[Vector2] = []
		for layer: Sprite2D in [scene.far_sky, scene.far_ocean, scene.mid_coast, scene.static_foam]:
			current.append(layer.get_global_transform_with_canvas().origin)
			var half_width := get_viewport().get_visible_rect().size.x / scene.camera.zoom.x * 0.5
			var camera_x := scene.camera.get_screen_center_position().x
			assert(layer.position.x - 1920.0 <= camera_x - half_width and layer.position.x + 1920.0 >= camera_x + half_width, "surface layers cover viewport")
		if not previous.is_empty():
			for i in range(2):
				assert(absf(current[i].x - previous[i].x) < absf(current[i + 1].x - previous[i + 1].x), "sky/ocean/coast/foam have increasing apparent motion")
		previous = current
		assert(not scene.static_foam.visible, "floating panoramic foam is disabled")
		assert(scene.foam_left.z_index == 0 and scene.foam_right.z_index == 0, "foam stays in surface plane behind solid playable ground")
		assert(is_equal_approx(scene.foam_left.position.x - scene.mid_coast.position.x, -920.0), "left foam stays attached to coastal rock")
		assert(is_equal_approx(scene.foam_right.position.x - scene.mid_coast.position.x, 920.0), "right foam stays attached to coastal rock")
		assert(not scene.underwater.visible, "parallax does not reveal underwater before interaction")
		assert(scene.get_node("PlayableGround").position == Vector2(1920, 540), "ground contact remains anchored")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/act2_parallax"))
			get_viewport().get_texture().get_image().save_png("res://.validation/act2_parallax/%d.png" % int(x))
	# Exercise the surface fade without starting a synthetic gameplay cast.
	scene._on_fishing_phase_changed(ArthurFishingFoundation.Phase.CAST)
	await get_tree().create_timer(0.8).timeout
	assert(is_equal_approx(scene.mid_coast.modulate.a, 1.0), "solid coast remains opaque during fishing")
	scene._on_fishing_phase_changed(ArthurFishingFoundation.Phase.NAVIGATE)
	await get_tree().create_timer(0.8).timeout
	assert(is_equal_approx(scene.mid_coast.modulate.a, 1.0), "solid coast remains opaque after fishing")
	print("ACT2_PARALLAX_OK")
	scene.queue_free()
	await get_tree().process_frame
	get_tree().quit()
