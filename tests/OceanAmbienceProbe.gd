extends Node

var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("OCEAN_AMBIENCE_FAILED: " + label)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	var lagoon := "--lagoon" in OS.get_cmdline_user_args()
	var map_id := "pituacu" if lagoon else "itacimirim"
	var node_name := "LagoonAmbience" if lagoon else "OceanAmbience"
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	GameState.select_map_destination(map_id)
	AudioManager.set_preferred_level("SFX", 1.0)
	var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
	get_tree().root.add_child(scene)
	var ocean: IntermittentAmbience = scene.get_node(node_name)
	check(ocean._player.playing and ocean._cursor == 0.0, "starts ocean from long recording")
	check(ocean.source.get_length() > 179.0, "uses full recording, not short preview")
	if lagoon:
		check(ocean.source.resource_path == "res://assets/audio/ambience/pituacu_water_wind.ogg", "lagoon uses combined water and wind")
		check(is_equal_approx(ocean.volume_db, -6.0), "lagoon mix uses balanced runtime level")
	check(ocean._duration >= 30.0 and ocean._duration <= 60.0, "segment lasts 30–60 seconds")
	ocean.set_process(false)
	var capture := AudioEffectCapture.new()
	var bus := AudioServer.get_bus_index("SFX")
	AudioServer.add_bus_effect(bus, capture)
	ocean._process(3.0)
	await get_tree().create_timer(0.5).timeout
	var samples := capture.get_buffer(capture.get_frames_available())
	var peak := 0.0
	for sample: Vector2 in samples:
		peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
	check(peak > db_to_linear(-50.0), "actual ocean output is nonzero")
	print("AMBIENCE_OUTPUT map=%s frames=%d peak_db=%.1f" % [map_id, samples.size(), linear_to_db(peak)])
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	var first_duration := ocean._duration
	ocean._process(ocean._duration)
	check(ocean._waiting and not ocean._player.playing and ocean._player.volume_linear == 0.0, "segment fades out and stops")
	check(ocean._silence_remaining >= 45.0 and ocean._silence_remaining <= 75.0, "silence lasts 45–75 seconds")
	ocean.set_process(true)
	get_tree().paused = true
	var silence := ocean._silence_remaining
	await get_tree().create_timer(0.2).timeout
	check(ocean._silence_remaining == silence and not ocean._player.can_process(), "pause freezes audio and silence timer")
	get_tree().paused = false
	ocean.set_process(false)
	ocean._process(silence + 0.1)
	check(ocean._player.playing and ocean._cursor == first_duration, "next segment continues from later position")
	AudioManager.set_preferred_level("SFX", 0.0)
	check(AudioServer.is_bus_mute(bus), "effects zero mutes ambience")
	AudioManager.set_preferred_level("SFX", 1.0)
	check(not AudioServer.is_bus_mute(bus), "effects level restores ambience")
	ocean._cursor = ocean.source.get_length() - 10.0
	ocean._begin_segment()
	check(ocean._cursor == 0.0, "end of recording wraps to a valid long segment")
	var ref: WeakRef = weakref(ocean._player)
	scene.queue_free()
	await get_tree().create_timer(0.3).timeout
	check(ref.get_ref() == null, "leaving map frees ocean playback")
	var other_map := "itacimirim" if lagoon else "pituacu"
	for path: String in [MapRegistry.get_scene_path(other_map), "res://scenes/FishingSpot.tscn"]:
		var other = load(path).instantiate()
		get_tree().root.add_child(other)
		check(other.get_node_or_null(node_name) == null, "local ambience absent from " + path)
		other.queue_free()
		await get_tree().create_timer(0.2).timeout
	print("OCEAN_AMBIENCE_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
