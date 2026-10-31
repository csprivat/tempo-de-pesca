extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("FOOTSTEP_AUDIO_FAILED: " + label)

func wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	AudioManager.set_preferred_level("SFX", 1.0)
	for map_id: String in ["itacimirim", "pituacu"]:
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		GameState.select_map_destination(map_id)
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		var controller: ArthurGroundController = scene.player
		var steps: GroundFootstepAudio = controller.get_node("FootstepAudio")
		for name: String in ["OceanAmbience", "LagoonAmbience"]:
			var ambience = scene.get_node_or_null(name)
			if ambience != null:
				ambience.queue_free()
		await wait_seconds(0.15)
		check(not steps._player.playing, map_id + " idle is silent")
		check(steps.surface == ("sand" if map_id == "itacimirim" else "grass"), map_id + " correct surface")
		check(steps._player.volume_db <= -10.0, map_id + " extra gentle playback gain")
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 3.0
		var bus := AudioServer.get_bus_index("SFX")
		AudioServer.add_bus_effect(bus, capture)
		await wait_seconds(0.1)
		var contact_frames: Array[int] = []
		var last_variant := [steps._last_variant]
		controller.arthur_visual.presentation_frame_changed.connect(func(state: int, frame: int):
			if state == ArthurAct2Visual.State.WALK and steps._last_variant != last_variant[0]:
				contact_frames.append(frame)
				last_variant[0] = steps._last_variant
		)
		var start_x := controller.global_position.x
		Input.action_press("mover_direita")
		await wait_seconds(1.5)
		check(controller.global_position.x > start_x and steps._last_variant >= 0, map_id + " actual walk animation triggers steps")
		if map_id == "pituacu":
			check(contact_frames.size() >= 3, "Pituaçu follows multiple authored supports, not two arbitrary beats per sheet")
			for frame: int in contact_frames:
				check(frame in [0, 5, 10, 15, 20], "Pituaçu impact aligns to an authored contact pose")
		else:
			check(controller.footstep_contact_frames.is_empty(), "Itacimirim keeps approved timing")
		print("FOOTSTEP_CONTACTS map=%s frames=%s" % [map_id, contact_frames])
		var samples := capture.get_buffer(capture.get_frames_available())
		var peak := 0.0
		for sample: Vector2 in samples:
			peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
		print("FOOTSTEP_OUTPUT map=%s frames=%d peak_db=%.1f" % [map_id, samples.size(), linear_to_db(peak)])
		check(peak > db_to_linear(-55.0) and peak <= db_to_linear(-23.5), map_id + " quiet nonzero output below fishing cues")
		AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
		Input.action_release("mover_direita")
		await wait_seconds(0.3)
		check(not steps._moving and not steps._player.playing, map_id + " stopping clears steps")
		controller.global_position.x = controller.right_limit
		Input.action_press("mover_direita")
		await wait_seconds(0.6)
		check(not steps._moving and not steps._player.playing, map_id + " pushing map edge stays silent")
		Input.action_release("mover_direita")
		controller.global_position.x = (controller.left_limit + controller.right_limit) / 2.0
		await wait_seconds(0.15)
		controller.fishing.request_aim()
		Input.action_press("mover_direita")
		await wait_seconds(0.25)
		check(not steps._player.playing, map_id + " fishing locks steps")
		Input.action_release("mover_direita")
		controller.fishing.cancel_fishing()
		Input.action_press("mover_esquerda")
		await wait_seconds(0.8)
		check(steps._moving, map_id + " walking resumes after fishing")
		get_tree().paused = true
		check(not steps._player.playing and not steps._moving, map_id + " pause stops steps immediately")
		Input.action_release("mover_esquerda")
		await wait_seconds(0.1)
		get_tree().paused = false
		await wait_seconds(0.3)
		check(not steps._player.playing, map_id + " released command after pause silent")
		AudioManager.set_preferred_level("SFX", 0.0)
		check(AudioServer.is_bus_mute(bus), map_id + " effects zero mutes steps")
		AudioManager.set_preferred_level("SFX", 1.0)
		check(not AudioServer.is_bus_mute(bus), map_id + " effects volume restores")
		var ref: WeakRef = weakref(steps._player)
		scene.queue_free()
		await wait_seconds(0.3)
		check(ref.get_ref() == null, map_id + " exit frees footstep audio")
	var boat = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(boat)
	check(boat.find_child("FootstepAudio", true, false) == null, "no footsteps on ACT I boat")
	boat.queue_free()
	await wait_seconds(0.3)
	print("FOOTSTEP_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
