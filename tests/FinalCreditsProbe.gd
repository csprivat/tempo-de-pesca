extends SceneTree

func _initialize() -> void:
	call_deferred("run_probe")

func run_probe() -> void:
	var credits = load("res://scenes/FinalCredits.tscn").instantiate()
	root.add_child(credits)
	await process_frame
	await process_frame
	assert(credits.scroll_text.size.y > credits.clip.size.y)
	assert(credits.movie.stream != null)
	var initial_y: float = credits.scroll_text.position.y
	credits._process(1.0)
	assert(credits.scroll_text.position.y < initial_y)
	var completed := [false]
	credits.completed.connect(func() -> void: completed[0] = true)
	credits.finish()
	assert(completed[0])
	assert(not paused)
	await process_frame
	# F6 makes the credits themselves the current scene, without a parent listener.
	var standalone = load("res://scenes/FinalCredits.tscn").instantiate()
	root.add_child(standalone)
	current_scene = standalone
	await process_frame
	standalone.finish()
	var deadline := Time.get_ticks_msec() + 10000
	while (current_scene == standalone or current_scene == null) and Time.get_ticks_msec() < deadline:
		await process_frame
	assert(current_scene != null and current_scene.scene_file_path == "res://scenes/Main.tscn")
	print("FINAL_CREDITS_PROBE_OK")
	quit()
