extends SceneTree

var failures := 0

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("BOAT_IDLE_FAILED: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: Node = load("res://scenes/FishingSpot.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	var sprite: AnimatedSprite2D = scene.boat_visual
	var frames := sprite.sprite_frames
	check(frames.get_frame_count(&"idle") == 25 and frames.get_animation_loop(&"idle"), "25-frame idle loops")
	check(sprite.is_playing() and sprite.animation == &"idle", "idle starts automatically")
	check(sprite.scale.is_equal_approx(Vector2(0.54, 0.54)), "native idle scale applied")
	check(is_equal_approx((370.0 - 256.0 + sprite.offset.y) * sprite.scale.y, (805.0 - 512.0) * 0.18), "hull matches legacy baseline")
	check(not scene.get_node("Boat/Hull").visible, "no duplicate hull")
	check(scene.get_node("StableBackground/ShoreLeft") is Sprite2D, "shore uses full-resolution sparse vegetation")
	for i in range(25):
		sprite.frame = i
		check(scene.rod_tip.position.is_equal_approx(scene.boat_idle_rod_tips[i]), "rod follows idle frame")
	var advances := [0]
	sprite.frame_changed.connect(func(): advances[0] += 1)
	await create_timer(2.1).timeout
	check(advances[0] >= 25, "idle completes a loop")
	sprite.flip_h = true
	scene._update_rod_tip()
	var tip: Vector2 = scene.boat_idle_rod_tips[sprite.frame]
	check(scene.rod_tip.position.is_equal_approx(Vector2(-tip.x, tip.y)), "rod mirrors with boat")
	for animation: StringName in [&"aim", &"wait", &"hook"]:
		scene._set_boat_animation(animation)
		check(sprite.animation == animation and sprite.scale.is_equal_approx(Vector2(0.18, 0.18)) and sprite.offset == Vector2.ZERO, "legacy action transform restores")
	scene._set_boat_animation(&"cast")
	await create_timer(0.45).timeout
	check(sprite.animation == &"idle" and sprite.is_playing() and sprite.scale.is_equal_approx(Vector2(0.54, 0.54)), "cast returns to animated idle at correct scale")
	var paused_frame := sprite.frame
	paused = true
	await create_timer(0.2, true).timeout
	check(sprite.frame == paused_frame, "idle respects pause")
	paused = false
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for player: AudioStreamPlayer in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await create_timer(0.1).timeout
	scene.queue_free()
	await process_frame
	await process_frame
	print("BOAT_IDLE_OK" if failures == 0 else "BOAT_IDLE_FAILED: %d" % failures)
	quit(0 if failures == 0 else 1)
