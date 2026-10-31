extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("CAPTURE_AUDIO_FAILED: " + label)

func wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	AudioManager.set_preferred_level("SFX", 1.0)
	for map_id: String in MapRegistry.MAP_DISPLAY_ORDER:
		GameState.reset_new_game()
		if map_id != "dique_do_tororo":
			GameState.complete_act("act_1")
			GameState.complete_act("act_2")
			GameState.select_map_destination(map_id)
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		await get_tree().process_frame
		var boat := map_id == "dique_do_tororo"
		var fishing = scene if boat else scene.fishing
		fishing.set_physics_process(false)
		var owner_node = fishing if boat else fishing.encounter_controller
		var card: CaptureCard = owner_node.capture_card
		check(not card._capture_audio.playing, map_id + " no win sound before catch")
		var fishes = fishing.fish_in_scene if boat else owner_node.get_active_fish()
		for candidate: FishAI in fishes:
			candidate.set_physics_process(false)
		var fish: FishAI = fishes[0]
		fish.size_class = FishAI.SizeClass.SMALL
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 1.0
		var bus := AudioServer.get_bus_index("SFX")
		AudioServer.add_bus_effect(bus, capture)
		var before := GameState.fish_inventory.size()
		if boat:
			fishing._hooked_fish = fish
			fishing._enter_phase(fishing.Phase.CATCH)
		else:
			owner_node.selected_fish = fish
			owner_node._catch_transition_claimed = true
			fishing._enter_phase(fishing.Phase.CATCH)
		check(GameState.fish_inventory.size() == before + 1, map_id + " catch committed to inventory")
		check(card.visible and card._capture_audio.playing, map_id + " confirmed catch starts audio with card")
		check(card._capture_audio.stream == CaptureCard.CAPTURE_WIN, map_id + " selected Win effect used")
		await wait_seconds(0.4)
		var samples := capture.get_buffer(capture.get_frames_available())
		var peak := 0.0
		for sample: Vector2 in samples:
			peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
		print("CAPTURE_OUTPUT map=%s frames=%d peak_db=%.1f" % [map_id, samples.size(), linear_to_db(peak)])
		check(peak > db_to_linear(-45.0), map_id + " actual mixed capture audio is nonzero")
		AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
		get_tree().paused = true
		check(not card._capture_audio.can_process(), map_id + " capture sound pauses with gameplay")
		await wait_seconds(0.1)
		get_tree().paused = false
		AudioManager.set_preferred_level("SFX", 0.0)
		check(AudioServer.is_bus_mute(bus), map_id + " effects zero mutes capture")
		AudioManager.set_preferred_level("SFX", 1.0)
		check(not AudioServer.is_bus_mute(bus), map_id + " effects volume restores capture")
		if boat:
			await wait_seconds(4.7)
			check(not card._capture_audio.playing, map_id + " sound finishes without repeating")
		var ref: WeakRef = weakref(card._capture_audio)
		scene.queue_free()
		await wait_seconds(0.25)
		check(ref.get_ref() == null, map_id + " map exit frees audio")
	await wait_seconds(0.25)
	print("CAPTURE_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
