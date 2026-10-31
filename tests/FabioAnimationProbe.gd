extends SceneTree

var failures := 0

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("FABIO_ANIMATION_FAILED: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: Node = load("res://scenes/Itacimirim.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	var fabio: Sprite2D = scene.get_node("Fabio")
	var visual: AnimatedSprite2D = fabio.get_node("Idle")
	var original_position := fabio.global_position
	var original_scale := fabio.scale
	check(fabio.texture == null, "parent does not duplicate the character")
	for animation: StringName in [&"idle", &"walk"]:
		check(visual.sprite_frames.get_frame_count(animation) == 25, "%s has 25 frames" % animation)
		check(visual.sprite_frames.get_animation_loop(animation), "%s loops" % animation)
		for i in range(25):
			var texture := visual.sprite_frames.get_frame_texture(animation, i) as AtlasTexture
			check(texture != null and texture.region == Rect2(i % 5 * 512, i / 5 * 512, 512, 512), "native frame region")
	check(visual.animation == &"idle" and visual.is_playing(), "stationary NPC idles")
	var advances := [0]
	visual.frame_changed.connect(func(): advances[0] += 1)
	await create_timer(2.1).timeout
	check(advances[0] >= 25, "idle plays a full loop")
	check(fabio.global_position == original_position, "no autonomous route or movement")
	var original_anchor := visual.global_position
	fabio.global_position.x += 2.0
	visual._process(0.02)
	check(visual.animation == &"walk" and not visual.flip_h, "horizontal displacement starts right-facing walk")
	check(is_equal_approx(visual.speed_scale, 1.0), "walk cadence follows world speed")
	check(is_equal_approx(visual.global_position.y, original_anchor.y), "walking keeps ground anchor")
	check(is_equal_approx((500.0 - 15.0) * 4.5188, 435.0 * visual.scale.y), "walk and idle normalize body height")
	fabio.global_position.x -= 4.0
	visual._process(0.02)
	check(visual.animation == &"walk" and visual.flip_h and fabio.scale == original_scale, "only visual mirrors on reversal")
	visual._process(0.02)
	check(visual.animation == &"idle" and is_equal_approx(visual.speed_scale, 1.0), "stopping returns to idle")
	check(visual.offset == Vector2(-256.0, -500.0), "idle ground restored")
	visual.follow_parent_movement = false
	visual._apply_animation(true, 1.0)
	advances[0] = 0
	await create_timer(1.7).timeout
	check(visual.animation == &"walk" and advances[0] >= 25, "walk plays a full loop")
	var paused_frame := visual.frame
	paused = true
	await create_timer(0.2, true).timeout
	check(visual.frame == paused_frame, "animations respect pause")
	paused = false
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for player: AudioStreamPlayer in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await create_timer(0.1).timeout
	scene.queue_free()
	await process_frame
	await process_frame
	print("FABIO_ANIMATION_OK" if failures == 0 else "FABIO_ANIMATION_FAILED: %d" % failures)
	quit(0 if failures == 0 else 1)
