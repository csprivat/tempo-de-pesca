extends Node

var failures := 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("BIRD_PASS_CHECK_FAILED: " + message)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	var birds := scene.get_node("SurfaceLife/Birds")
	birds.set_process(false)
	for zoom_value in [0.60, 1.0, 1.5]:
		for player_x in [1050.0, 2800.0]:
			scene.player.position.x = player_x
			scene.camera.zoom = Vector2.ONE * zoom_value
			await get_tree().process_frame
			scene.camera.force_update_scroll()
			for direction in [1, -1]:
				birds.flock.clear()
				birds.pass_count = 0 if direction == 1 else 1
				birds.start_pass()
				birds.next_pass = 10000.0
				var view: Vector2 = birds._view_horizontal_bounds()
				for bird: Dictionary in birds.flock:
					check(float(bird.x) + 20.0 < minf(40.0, view.x) if direction == 1 else float(bird.x) - 20.0 > maxf(3800.0, view.y), "birth beyond map and viewport")
				var entered := false
				var crossed := false
				for step in range(1200):
					if birds.flock.is_empty():
						break
					var tracked: Dictionary = birds.flock[0]
					var before: float = tracked.x
					var speed: float = tracked.speed
					birds._process(0.1)
					check(is_equal_approx(float(tracked.x), before + speed * 0.1), "continuous world-space flight")
					if not birds.flock.is_empty():
						var after: float = birds.flock[0].x
						entered = entered or (after >= view.x and after <= view.y)
						crossed = crossed or (after > view.y + 20.0 if direction == 1 else after < view.x - 20.0)
				check(entered and crossed and birds.flock.is_empty(), "complete crossing before retirement")
	# A camera change must never reposition or remove a bird mid-map.
	birds.start_pass()
	birds.next_pass = 10000.0
	birds.flock[0].x = 1900.0
	var old_x: float = birds.flock[0].x
	scene.player.position.x = 2040.0
	scene.camera.zoom = Vector2.ONE * 0.65
	await get_tree().process_frame
	birds._process(0.0)
	check(not birds.flock.is_empty() and birds.flock[0].x == old_x, "camera and zoom do not teleport birds")
	if DisplayServer.get_name() != "headless":
		# Observe an actual entry at the viewport edge without waiting for the
		# off-map portion of the full crossing. Only elapsed flight is advanced.
		scene.camera.zoom = Vector2.ONE
		scene.player.position.x = 1084.0
		await get_tree().create_timer(0.8).timeout
		birds.flock.clear()
		birds.pass_count = 0
		birds.start_pass()
		birds.next_pass = 10000.0
		var bounds: Vector2 = birds._view_horizontal_bounds()
		var approach: float = (bounds.x - 50.0 - float(birds.flock[0].x)) / float(birds.flock[0].speed)
		birds._process(maxf(0.0, approach))
		await capture("before_entry")
		birds.set_process(true)
		await get_tree().create_timer(2.0).timeout
		await capture("entering_from_left")
		await get_tree().create_timer(8.0).timeout
		await capture("crossing_map")
	scene.queue_free()
	await get_tree().process_frame
	print("PITUACU_BIRD_PASS_OK" if failures == 0 else "PITUACU_BIRD_PASS_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://.validation/act3/landscape")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir.path_join("birds_" + label + ".png"))
