extends Node

var failures := 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error("LANDSCAPE_CHECK_FAILED: " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	GameState.select_map_destination("pituacu")
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	add_child(scene)
	await get_tree().create_timer(5.0).timeout
	var life := scene.get_node("SurfaceLife")
	var birds := life.get_node("Birds")
	check(life.tufts.size() >= 16, "irregular grass clusters loaded")
	check(life.clouds.size() == 9 and life.cloud_layers.size() == 3, "nine formations across three cloud layers")
	check(is_equal_approx(life.cloud_coverage_ratio, 1.20), "cloud coverage increased twenty percent")
	check(birds.flock.size() == 3, "first distant flock approaches from outside map")
	for bird: Dictionary in birds.flock:
		check(float(bird.x) < 40.0, "first flock does not spawn inside sky")
	check(not scene.get_node("BankSample").visible, "temporary soil overlay replaced")
	check(scene.playable_bank_tree.texture.get_width() == 2172, "bank geometry retained")
	var positions: Array[Vector2] = []
	for tuft: Sprite2D in life.tufts:
		positions.append(tuft.global_position)
	var cloud_before: Vector2 = life.clouds[0].node.position
	var layer_before: Array[float] = []
	for layer: Node2D in life.cloud_layers:
		layer_before.append(layer.position.x)
	var bird_before := float(birds.flock[0].x)
	await capture("navigation")
	scene.player.position.x = 2850.0
	await get_tree().create_timer(1.2).timeout
	for i in range(life.tufts.size()):
		check(life.tufts[i].global_position == positions[i], "grass stays anchored when camera moves")
	check(life.clouds[0].node.position.x > cloud_before.x, "cloud drifts independently")
	check(float(birds.flock[0].x) > bird_before, "birds cross world space")
	var displacement: Array[float] = []
	for i in range(3):
		displacement.append(absf(life.cloud_layers[i].position.x - layer_before[i]))
	check(displacement[0] > displacement[1] and displacement[1] > displacement[2], "three distinct cloud parallax depths")
	await capture("east")
	scene.camera.zoom *= 1.25
	await get_tree().create_timer(0.4).timeout
	await capture("zoom")
	scene.player.position.x = 2040.0
	scene.fishing.request_aim()
	scene.fishing.cast_power = GameState.get_rod_power() * 0.55
	scene.fishing._start_cast()
	for frame in range(240):
		if scene.fishing.current_phase == ArthurFishingFoundation.Phase.WAIT:
			break
		await get_tree().physics_frame
	check(scene.fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "real cast reaches water")
	await get_tree().create_timer(1.2).timeout
	await capture("fishing")
	check(scene.player.global_position.y == 1015.0, "walking height preserved")
	await capture_bird_profiles()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout
	print("PITUACU_LANDSCAPE_OK" if failures == 0 else "PITUACU_LANDSCAPE_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func capture_bird_profiles() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var overlay := CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	var background := ColorRect.new()
	background.color = Color("a3ccdf")
	background.size = Vector2(1920, 1080)
	overlay.add_child(background)
	var profiles := Node2D.new()
	profiles.set_script(load("res://scripts/PituacuBirds.gd"))
	overlay.add_child(profiles)
	profiles.set_process(false)
	profiles.position = Vector2(200, 200)
	profiles.scale = Vector2.ONE * 5.0
	profiles.set("elapsed", 0.5)
	var samples: Array[Dictionary] = [
		{"x": 30.0, "y": 10.0, "speed": 58.0, "size": 12.0, "phase": 1.5},
		{"x": 90.0, "y": 10.0, "speed": 58.0, "size": 12.0, "phase": 3.0},
		{"x": 150.0, "y": 10.0, "speed": 58.0, "size": 12.0, "phase": 4.5},
		{"x": 30.0, "y": 65.0, "speed": -58.0, "size": 12.0, "phase": 1.5},
		{"x": 90.0, "y": 65.0, "speed": -58.0, "size": 12.0, "phase": 3.0},
		{"x": 150.0, "y": 65.0, "speed": -58.0, "size": 12.0, "phase": 4.5},
	]
	profiles.set("flock", samples)
	profiles.queue_redraw()
	await get_tree().process_frame
	await capture("birds_profile")
	overlay.queue_free()

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://.validation/act3/landscape")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir.path_join(label + ".png"))
