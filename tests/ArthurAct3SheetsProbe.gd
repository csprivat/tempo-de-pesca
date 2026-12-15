extends SceneTree

var failures := 0

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("ARTHUR_ACT3_SHEETS_FAILED: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var visual: ArthurAct2Visual = load("res://scenes/ArthurAct3Visual.tscn").instantiate()
	root.add_child(visual)
	await process_frame
	var frames := visual.sprite.sprite_frames
	var source_names := {&"cast": "casting", &"fight": "fishing"}
	var grounds := {&"idle": 436.0, &"walk": 430.0, &"aim": 436.0, &"cast": 437.0,
		&"wait": 434.0, &"hook": 433.0, &"fight": 434.0, &"catch": 436.0}
	for state: int in range(8):
		var animation: StringName = ArthurAct2Visual.STATE_NAMES[state]
		visual.play_state(state)
		check(is_equal_approx(visual.sprite.scale.x, 0.7875), "consistent world scale")
		check(is_equal_approx((grounds[animation] - 256.0 + visual.sprite.offset.y) * visual.sprite.scale.y, 122.4), "%s ground anchor" % animation)
		var expected := 25
		check(frames.get_frame_count(animation) == expected, "%s frame count" % animation)
		for i in range(expected):
			var texture := frames.get_frame_texture(animation, i) as AtlasTexture
			check(texture != null, "atlas texture loads")
			if texture == null:
				continue
			check(texture.region == Rect2(i % 5 * 512, i / 5 * 512, 512, 512), "row-major native region")
			check(texture.atlas.resource_path.ends_with("arthur_ato3_%s_sheet.png" % source_names.get(animation, str(animation))), "state uses its ACT III source")
	check(frames.get_frame_count(&"victory") == 24, "clipped victory frame omitted")
	for i in range(24):
		var texture := frames.get_frame_texture(&"victory", i) as AtlasTexture
		check(texture.region != Rect2(512, 512, 512, 512), "source victory frame 7 never plays")
	check(frames.get_animation_loop(&"aim") and frames.get_animation_loop(&"fight"), "continuous states loop")
	check(not frames.get_animation_loop(&"cast") and not frames.get_animation_loop(&"hook") and not frames.get_animation_loop(&"catch"), "actions play once")
	visual.play_state(ArthurAct2Visual.State.WAIT)
	await create_timer(0.25).timeout
	check(visual.sprite.frame > 0 and frames.get_animation_loop(&"wait"), "waiting animation advances and loops")
	var events: Array[StringName] = []
	visual.presentation_event.connect(func(event: StringName, _state: int, _frame: int): events.append(event))
	visual.play_state(ArthurAct2Visual.State.HOOK)
	await create_timer(0.6).timeout
	check(visual.sprite.frame == 24 and not visual.sprite.is_playing(), "hook completes")
	check(events.count(&"hook_pull") == 1, "single hook landmark")
	visual.play_state(ArthurAct2Visual.State.CAST)
	await create_timer(2.1).timeout
	check(visual.sprite.frame == 24 and not visual.sprite.is_playing(), "cast completes")
	check(events.count(&"cast_release") == 1, "single cast release")
	visual.set_facing_left(true)
	check(visual.sprite.flip_h and visual.scale == Vector2.ONE, "only renderer mirrors")
	visual.play_state(ArthurAct2Visual.State.CATCH)
	await create_timer(1.1).timeout
	check(visual.sprite.frame == 24 and not visual.sprite.is_playing(), "catch fits capture window")
	visual.sprite.play(&"victory")
	await create_timer(2.1).timeout
	check(visual.sprite.frame == 23 and not visual.sprite.is_playing(), "safe victory sequence completes")
	visual.queue_free()
	print("ARTHUR_ACT3_SHEETS_OK" if failures == 0 else "ARTHUR_ACT3_SHEETS_FAILED: %d" % failures)
	quit(0 if failures == 0 else 1)
