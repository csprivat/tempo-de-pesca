extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	if "--seam" in OS.get_cmdline_user_args():
		scene.boat.position.x = 2048.0
		scene.camera.reset_smoothing()
	await get_tree().create_timer(1.0).timeout
	var sky_left: Sprite2D = scene.get_node("StableBackground/SkyLeft")
	var sky_right: Sprite2D = scene.get_node("StableBackground/SkyRight")
	assert(sky_left.texture == sky_right.texture and not sky_left.flip_h and sky_right.flip_h)
	assert(is_equal_approx(sky_left.position.x + sky_left.texture.get_width() * 0.5, sky_right.position.x - sky_right.texture.get_width() * 0.5))
	var left: Sprite2D = scene.get_node("StableBackground/ShoreLeft")
	var right: Sprite2D = scene.get_node("StableBackground/ShoreRight")
	assert(left.texture.get_size() == Vector2(1844, 853), "full-resolution shoreline restored")
	assert(left.texture == right.texture and right.flip_h)
	assert(left.scale.is_equal_approx(Vector2(1.05, 1.05)))
	var fountain: AnimatedSprite2D = scene.get_node("StatuesParallax/Fountain")
	assert(fountain.is_playing() and fountain.sprite_frames.get_frame_count(&"flow") == 25)
	var seen := {}
	for i in range(150):
		seen[fountain.frame] = true
		await get_tree().create_timer(1.0 / 60.0).timeout
	assert(seen.size() == 25, "fountain plays all supplied frames")
	var candidate := "--candidate" in OS.get_cmdline_user_args()
	if candidate:
		var frames := SpriteFrames.new()
		frames.add_animation(&"breeze")
		frames.set_animation_speed(&"breeze", 12.5)
		frames.set_animation_loop(&"breeze", true)
		for i in range(25):
			var image := Image.load_from_file("res://.validation/dique_animation_v4/frame_%02d.png" % i)
			frames.add_frame(&"breeze", ImageTexture.create_from_image(image))
		for old: Sprite2D in [left, right]:
			var animated := AnimatedSprite2D.new()
			old.get_parent().add_child(animated)
			animated.position = old.position
			animated.z_index = old.z_index
			animated.material = old.material
			animated.texture_filter = old.texture_filter
			animated.flip_h = old.flip_h
			animated.scale = Vector2.ONE * (1844.0 * 1.05 / 960.0)
			animated.offset.y = (720.0 - 853.0 / 2.0) * 1.05 / animated.scale.y - (365.0 - 416.0 / 2.0)
			animated.sprite_frames = frames
			animated.play(&"breeze")
			old.hide()
		await get_tree().create_timer(2.2).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/dique_vegetation"))
		get_viewport().get_texture().get_image().save_png("res://.validation/dique_vegetation/candidate_v4.png" if candidate else "res://.validation/dique_vegetation/navigation.png")
	print("DIQUE_VEGETATION_PROBE_OK")
	get_tree().quit()
