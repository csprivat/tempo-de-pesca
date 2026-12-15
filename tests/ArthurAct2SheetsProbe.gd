extends SceneTree

const CAST_CELLS := [0, 0, 7, 7, 8, 9, 10, 11, 11, 10, 9, 8, 0, 7, 7, 0, 1, 2, 3, 4, 5, 6, 7, 8, 0]
var failures := 0

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error("ARTHUR_ACT2_SHEETS_FAILED: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var visual: ArthurAct2Visual = load("res://scenes/ArthurAct2Visual.tscn").instantiate()
	root.add_child(visual)
	await process_frame
	var frames := visual.sprite.sprite_frames
	for animation: StringName in [&"idle", &"walk", &"catch", &"victory", &"cast", &"casting", &"wait", &"fight", &"fishing", &"aim", &"hook"]:
		var expected_count := 1 if animation == &"wait" else 25
		check(frames.get_frame_count(animation) == expected_count, "%s has expected playback frames" % animation)
		for index in range(expected_count):
			var texture := frames.get_frame_texture(animation, index) as AtlasTexture
			check(texture != null, "atlas frame loads")
			if texture == null:
				continue
			var cell: int = CAST_CELLS[index] if animation in [&"cast", &"casting"] else index
			check(texture.region == Rect2(cell % 5 * 512, cell / 5 * 512, 512, 512), "authored 512px cell: %s %d" % [animation, index])
			check(texture.atlas.get_image().get_pixel(0, 0).a == 0.0, "source transparency preserved")
	check(frames.get_animation_loop(&"idle") and frames.get_animation_loop(&"walk"), "locomotion loops")
	check(not frames.get_animation_loop(&"catch"), "victory holds final pose")
	var encounter_script: Script = load("res://scripts/ShoreFishingEncounter.gd")
	var capture_duration: float = encounter_script.get_script_constant_map()["CATCH_DISPLAY_DURATION"]
	check(25.0 / frames.get_animation_speed(&"catch") <= capture_duration, "victory fits capture window")
	for state: ArthurAct2Visual.State in [ArthurAct2Visual.State.IDLE, ArthurAct2Visual.State.WALK, ArthurAct2Visual.State.CATCH]:
		visual.play_state(state)
		check(is_equal_approx(visual.sprite.scale.x, 0.7875), "consistent character scale")
		var ground := (416.0 - 256.0 + visual.sprite.offset.y) * visual.sprite.scale.y
		check(is_equal_approx(ground, 122.4), "authored ground anchor matches legacy poses")
	for state: ArthurAct2Visual.State in [ArthurAct2Visual.State.AIM, ArthurAct2Visual.State.CAST, ArthurAct2Visual.State.WAIT, ArthurAct2Visual.State.HOOK, ArthurAct2Visual.State.FIGHT]:
		visual.play_state(state)
		check(is_equal_approx(visual.sprite.scale.x, 0.7875), "imported fishing scale")
		var ground_y := 208.0
		if state in [ArthurAct2Visual.State.CAST, ArthurAct2Visual.State.HOOK]:
			ground_y = 207.0
		elif state == ArthurAct2Visual.State.WAIT:
			ground_y = 206.0
		check(is_equal_approx((ground_y * 2.0 - 256.0 + visual.sprite.offset.y) * visual.sprite.scale.y, 122.4), "fishing ground anchor")
	check(frames.get_animation_loop(&"wait") and frames.get_animation_loop(&"fight"), "fishing loops")
	check(not frames.get_animation_loop(&"cast"), "cast does not loop")
	visual.play_state(ArthurAct2Visual.State.HOOK)
	check(frames.get_animation_loop(&"aim"), "aim loops during charging")
	check(not frames.get_animation_loop(&"hook"), "hook runs once")
	check(frames.get_frame_texture(&"wait", 0) != frames.get_frame_texture(&"fight", 0), "wait and fight have distinct art")
	await create_timer(0.6).timeout
	check(visual.sprite.frame == 24 and not visual.sprite.is_playing(), "hook completes in half a second")
	visual.play_state(ArthurAct2Visual.State.WALK)
	visual.set_walk_speed_ratio(0.5)
	check(is_equal_approx(visual.sprite.speed_scale, 0.5), "walking follows movement speed")
	visual.set_facing_left(true)
	check(visual.sprite.flip_h, "left-facing mirrors renderer")
	visual.play_state(ArthurAct2Visual.State.CATCH)
	var completed := [false]
	visual.sprite.animation_finished.connect(func(): completed[0] = true, CONNECT_ONE_SHOT)
	await create_timer(1.15).timeout
	check(completed[0] and visual.sprite.frame == 24, "victory plays to completion")
	var cast_events: Array[StringName] = []
	visual.presentation_event.connect(func(event: StringName, _state: int, _frame: int): cast_events.append(event))
	visual.play_state(ArthurAct2Visual.State.CAST)
	await create_timer(2.1).timeout
	check(visual.sprite.frame == 24 and not visual.sprite.is_playing(), "casting plays once and holds final frame")
	check(cast_events.count(&"cast_release") == 1, "casting emits one release event")
	var act3: ArthurAct2Visual = load("res://scenes/ArthurAct3Visual.tscn").instantiate()
	root.add_child(act3)
	await process_frame
	check(act3.sprite.sprite_frames != visual.sprite.sprite_frames, "acts keep independent resources")
	check(act3.catch_hides_rod, "ACT III catch keeps hands free")
	act3.play_state(ArthurAct2Visual.State.WALK)
	check(act3.sprite.scale.is_equal_approx(Vector2(0.7875, 0.7875)), "ACT III uses its native 512px cells")
	visual.queue_free()
	act3.queue_free()
	print("ARTHUR_ACT2_SHEETS_OK" if failures == 0 else "ARTHUR_ACT2_SHEETS_FAILED: %d" % failures)
	quit(0 if failures == 0 else 1)
