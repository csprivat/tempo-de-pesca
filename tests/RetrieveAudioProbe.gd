extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("RETRIEVE_AUDIO_FAILED: " + label)

func wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	for map_id: String in ["itacimirim", "pituacu"]:
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		GameState.select_map_destination(map_id)
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		var fishing: ArthurFishingFoundation = scene.fishing
		var encounter: ShoreFishingEncounter = fishing.encounter_controller
		var audio: FishingRetrieveAudio = fishing._retrieve_audio
		check(GameState.equipped_rod_id.is_empty(), map_id + " starts with default rod before gift")
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 2.0
		var bus := AudioServer.get_bus_index("SFX")
		AudioServer.add_bus_effect(bus, capture)
		for fish: FishAI in encounter.get_active_fish():
			fish.set_physics_process(false)
		Input.action_press("recolher")
		await wait_seconds(0.15)
		check(not audio._player.playing, map_id + " held command in navigation is silent")
		Input.action_release("recolher")
		fishing.set_physics_process(false)
		fishing.request_aim()
		fishing.cast_power = GameState.get_rod_power() * 0.55
		fishing._start_cast()
		for i in range(600):
			if fishing.current_phase != fishing.Phase.CAST:
				break
			fishing._physics_process(1.0 / 60.0)
		check(fishing.current_phase == fishing.Phase.WAIT and not audio._player.playing, map_id + " cast and passive wait are silent")
		# Let the lure sink before reeling so it stays in the water during the checks.
		for tick in range(120):
			fishing._physics_process(1.0 / 60.0)
		fishing.set_physics_process(true)
		Input.action_press("recolher")
		await wait_seconds(0.15)
		check(fishing.retrieval_moving and audio._player.playing, map_id + " reel follows real WAIT retrieval")
		check(audio._player.stream.loop and audio._player.volume_linear > 0.0, map_id + " smooth looping playback")
		# Exercise every actual default rod presentation, including no equipped ID.
		for level: int in [1, 2, 3]:
			fishing.equipment_rig.configure_rod_level(level)
			await wait_seconds(0.12)
			check(audio._player.playing, map_id + " default reel level %d plays before gift" % level)
		var samples := capture.get_buffer(capture.get_frames_available())
		var peak := 0.0
		for sample: Vector2 in samples:
			peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
		print("RETRIEVE_OUTPUT map=%s frames=%d peak_db=%.1f" % [map_id, samples.size(), linear_to_db(peak)])
		check(peak > db_to_linear(-45.0), map_id + " default rod produces nonzero mixed audio")
		AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
		GameState.unlock_rod("rod_fabio")
		GameState.equip_rod("rod_fabio")
		await wait_seconds(0.12)
		check(audio._player.playing, map_id + " gifted reel also plays")
		Input.action_press("afundar_isca")
		await wait_seconds(0.2)
		check(not fishing.retrieval_moving and not audio._player.playing, map_id + " sink override silences reel despite held retrieval")
		Input.action_release("afundar_isca")
		Input.action_release("recolher")
		await wait_seconds(0.2)
		check(not audio._player.playing, map_id + " releasing command fades to silence")
		Input.action_press("recolher")
		await wait_seconds(0.12)
		get_tree().paused = true
		check(not audio._player.playing and audio._gain == 0.0, map_id + " pause stops reel immediately")
		Input.action_release("recolher")
		await wait_seconds(0.1)
		get_tree().paused = false
		await wait_seconds(0.15)
		check(not audio._player.playing, map_id + " resume with released command remains silent")
		# Drive the existing HOOK/FIGHT presentation with a valid local fish.
		encounter.selected_fish = encounter.get_active_fish()[0]
		fishing._enter_phase(fishing.Phase.HOOK)
		await wait_seconds(0.15)
		check(fishing.current_phase == fishing.Phase.HOOK and not audio._player.playing, map_id + " hook opportunity remains clear of reel")
		Input.action_press("recolher")
		await wait_seconds(0.12)
		check(fishing.current_phase == fishing.Phase.FIGHT and audio._player.playing, map_id + " FIGHT retrieval plays reel")
		# Hold the last real request while checking the audio seam independently of fish RNG.
		fishing.set_physics_process(false)
		audio._player.seek(8.65)
		await wait_seconds(0.5)
		check(audio._player.playing and audio._player.get_playback_position() < 2.0, map_id + " reel crosses its loop seam")
		AudioManager.set_preferred_level("SFX", 0.0)
		check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), map_id + " effects zero mutes reel")
		AudioManager.set_preferred_level("SFX", 0.62)
		Input.action_release("recolher")
		fishing._update_retrieve_audio()
		await wait_seconds(0.2)
		check(not audio._player.playing, map_id + " FIGHT release stops reel")
		Input.action_press("recolher")
		fishing._update_retrieve_audio()
		await wait_seconds(0.12)
		fishing.cancel_fishing()
		await wait_seconds(0.2)
		check(not audio._player.playing, map_id + " cancelled fishing ends loop")
		Input.action_release("recolher")
		var ref: WeakRef = weakref(audio)
		scene.queue_free()
		await wait_seconds(0.2)
		check(ref.get_ref() == null, map_id + " map exit releases reel player")
	GameState.reset_new_game()
	var dique = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(dique)
	check(dique.get_node_or_null("FishingRetrieveAudio") == null, "boat rod has no invented reel")
	dique.queue_free()
	await wait_seconds(0.3)
	print("RETRIEVE_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
