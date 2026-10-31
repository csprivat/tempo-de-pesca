extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("LOSS_AUDIO_FAILED: " + label)

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	AudioManager.set_preferred_level("SFX", 1.0)
	for map_id: String in MapRegistry.MAP_DISPLAY_ORDER:
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		GameState.select_map_destination(map_id)
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		await get_tree().process_frame
		var boat := map_id == "dique_do_tororo"
		var fishing = scene if boat else scene.fishing
		fishing.set_physics_process(false)
		var audio: FishingLossAudio = fishing._loss_audio
		# Isolate the event output from the continuous background during this probe.
		for ambience_name: String in ["DiqueSoundscape", "OceanAmbience", "LagoonAmbience"]:
			var ambience = scene.get_node_or_null(ambience_name)
			if ambience != null:
				ambience.queue_free()
		await get_tree().process_frame
		var fishes = fishing.fish_in_scene if boat else fishing.encounter_controller.get_active_fish()
		for fish: FishAI in fishes:
			fish.set_physics_process(false)
		var fish: FishAI = fishes[0]
		check(not audio._player.playing, map_id + " navigation silent")
		fishing._enter_phase(fishing.Phase.WAIT)
		fishing._enter_phase(fishing.Phase.NAVIGATE)
		check(not audio._player.playing, map_id + " voluntary return silent")
		for reason: String in ["miss", "escape", "break"]:
			if boat:
				fishing._hooked_fish = fish
			else:
				fishing.encounter_controller.selected_fish = fish
			fishing._enter_phase(fishing.Phase.HOOK)
			check(not audio._player.playing, map_id + " bite does not trigger loss")
			if reason != "miss":
				fishing._enter_phase(fishing.Phase.FIGHT)
				check(not audio._player.playing, map_id + " successful hook is silent")
				if reason == "break":
					Input.action_press("recolher")
					if boat:
						fishing.line_tension = GameState.get_line_strength()
					else:
						fishing.encounter_controller.line_tension = GameState.get_line_strength()
			var capture := AudioEffectCapture.new()
			var bus := AudioServer.get_bus_index("SFX")
			AudioServer.add_bus_effect(bus, capture)
			# Let the mixer install the new capture effect before a very short sound.
			await get_tree().create_timer(0.08).timeout
			if reason == "miss":
				fishing._process_hook(10.0)
			else:
				fishing._process_fight(4.1 if reason == "escape" else 0.02)
			Input.action_release("recolher")
			check(fishing.current_phase == fishing.Phase.NAVIGATE and audio._player.playing, map_id + " " + reason + " triggers confirmed loss")
			await get_tree().create_timer(0.3).timeout
			var samples := capture.get_buffer(capture.get_frames_available())
			var peak := 0.0
			for sample: Vector2 in samples:
				peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
			check(peak > db_to_linear(-45.0), map_id + " " + reason + " produces mixed audio")
			print("LOSS_OUTPUT map=%s reason=%s frames=%d peak_db=%.1f" % [map_id, reason, samples.size(), linear_to_db(peak)])
			AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
			get_tree().paused = true
			check(not audio._player.can_process(), map_id + " loss pauses with gameplay")
			get_tree().paused = false
			AudioManager.set_preferred_level("SFX", 0.0)
			check(AudioServer.is_bus_mute(bus), map_id + " effects zero mutes loss")
			AudioManager.set_preferred_level("SFX", 1.0)
			await get_tree().create_timer(0.4).timeout
			check(not audio._player.playing, map_id + " " + reason + " ends without repeat")
		var ref: WeakRef = weakref(audio._player)
		scene.queue_free()
		await get_tree().create_timer(0.25).timeout
		check(ref.get_ref() == null, map_id + " exit frees loss audio")
	await get_tree().create_timer(0.25).timeout
	print("LOSS_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
