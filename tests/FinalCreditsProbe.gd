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
	print("FINAL_CREDITS_PROBE_OK")
	quit()
