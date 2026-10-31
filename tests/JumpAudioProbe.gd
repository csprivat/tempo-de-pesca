extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("JUMP_AUDIO_FAILED: " + label)

func _start_jump(fish: FishAI, surface: float, behavior: Dictionary) -> bool:
	for attempt in range(30):
		fish.advance_fight_jump(4.0, surface, false, behavior)
		fish.advance_fight_jump(1.0 / 60.0, surface, true, behavior)
		if fish.jump_elapsed >= 0.0:
			return true
	return false

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	GameState.reset_new_game()
	var scene = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(scene)
	scene.set_physics_process(false)
	scene.get_node("DiqueSoundscape").queue_free()
	# Population is streamed by camera relevance. Use the production spawner
	# for a deterministic local fixture instead of relying on startup timing.
	var visible: Vector2 = scene._get_visible_horizontal_bounds()
	var local: Vector2 = scene._get_local_population_bounds(visible)
	for species_id: String in ["tucunare", "tilapia"]:
		for encounter: Dictionary in scene.fish_encounters:
			if encounter.get("species_id", "") == species_id:
				check(scene._spawn_fish(local, visible, encounter["encounter_id"], species_id), "native spawner accepts " + species_id)
				break
	var fish: FishAI
	var other: FishAI
	for candidate: FishAI in scene.fish_in_scene:
		candidate.set_physics_process(false)
		if candidate.species_data.get("id", "") == "tucunare":
			fish = candidate
		else:
			other = candidate
	check(fish != null, "real encounter spawns tucunaré")
	if fish == null:
		scene.queue_free()
		get_tree().quit(1)
		return
	var audio: FishingJumpAudio = scene._jump_audio
	check(not audio._player.playing, "navigation has no jump sound")
	check(fish.fight_jump_water_exit.is_connected(scene._on_fish_jump_water_exit.bind(fish)), "spawn wires actual jump event")
	fish.global_position = Vector2(scene.rod_tip.global_position.x + 400.0, scene.WATER_SURFACE_Y + 20.0)
	fish.get_hooked()
	scene._hooked_fish = fish
	scene._enter_phase(scene.Phase.FIGHT)
	var notices := [0]
	fish.fight_jump_water_exit.connect(func():
		notices[0] += 1
		check(fish.sprite.global_position.y < scene.WATER_SURFACE_Y, "sound event coincides with visible exit")
		check(audio._player.playing, "real jump event starts local audio")
	)
	AudioManager.set_preferred_level("SFX", 1.0)
	var capture := AudioEffectCapture.new()
	var bus := AudioServer.get_bus_index("Water")
	AudioServer.add_bus_effect(bus, capture)
	await get_tree().create_timer(0.1).timeout
	var behavior := FishingFightRules.new_behavior(12)
	check(_start_jump(fish, scene.WATER_SURFACE_Y, behavior), "existing seeded jump starts")
	check(not audio._player.playing, "takeoff below surface is silent")
	for frame in range(60):
		fish.advance_fight_jump(1.0 / 60.0, scene.WATER_SURFACE_Y, true, behavior)
		if notices[0] > 0:
			break
	check(notices[0] == 1, "one splash at first surface exit")
	await get_tree().create_timer(0.35).timeout
	var samples := capture.get_buffer(capture.get_frames_available())
	var peak := 0.0
	for sample: Vector2 in samples:
		peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
	check(peak > db_to_linear(-50.0) and peak < db_to_linear(-15.0), "quiet actual splash output")
	print("JUMP_OUTPUT frames=%d peak_db=%.1f" % [samples.size(), linear_to_db(peak)])
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	get_tree().paused = true
	check(not audio._player.can_process(), "jump audio pauses with gameplay")
	get_tree().paused = false
	AudioManager.set_preferred_level("SFX", 0.0)
	check(AudioServer.is_bus_mute(bus), "effects zero mutes splash")
	AudioManager.set_preferred_level("SFX", 1.0)
	check(not AudioServer.is_bus_mute(bus), "effects level restores splash")
	for frame in range(60):
		fish.advance_fight_jump(1.0 / 60.0, scene.WATER_SURFACE_Y, false, behavior)
	check(notices[0] == 1 and fish.jump_elapsed < 0.0, "airtime and landing do not repeat splash")
	await get_tree().create_timer(0.8).timeout
	check(not audio._player.playing, "one-shot ends naturally")
	check(_start_jump(fish, scene.WATER_SURFACE_Y, behavior), "later jump can start")
	for frame in range(60):
		fish.advance_fight_jump(1.0 / 60.0, scene.WATER_SURFACE_Y, true, behavior)
	check(notices[0] == 2, "later jump produces exactly one new splash")
	scene._enter_phase(scene.Phase.NAVIGATE)
	check(not audio._player.playing, "leaving fight stops splash")
	for attempt in range(30):
		other.advance_fight_jump(0.016, scene.WATER_SURFACE_Y, false, behavior)
		other.advance_fight_jump(0.24, scene.WATER_SURFACE_Y, true, behavior)
	check(not audio._player.playing and other.jump_elapsed < 0.0, "other species stay silent")
	fish.global_position.y = scene.WATER_SURFACE_Y + 200.0
	fish.reset_fight_jump()
	for attempt in range(30):
		fish.advance_fight_jump(4.0, scene.WATER_SURFACE_Y, false, behavior)
		fish.advance_fight_jump(0.016, scene.WATER_SURFACE_Y, true, behavior)
	check(notices[0] == 2 and fish.jump_elapsed < 0.0, "deep fish cannot trigger splash")
	var ref: WeakRef = weakref(audio._player)
	scene.queue_free()
	await get_tree().create_timer(0.3).timeout
	check(ref.get_ref() == null, "map exit frees jump audio")
	print("JUMP_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
