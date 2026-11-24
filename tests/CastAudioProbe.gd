extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("CAST_AUDIO_FAILED: " + label)

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	for map_id: String in MapRegistry.MAP_DISPLAY_ORDER:
		GameState.reset_new_game()
		if map_id != "dique_do_tororo":
			GameState.complete_act("act_1")
			GameState.complete_act("act_2")
			GameState.select_map_destination(map_id)
			GameState.unlock_rod("rod_fabio")
			GameState.equip_rod("rod_fabio")
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		var is_boat := map_id == "dique_do_tororo"
		var fishing = scene if is_boat else scene.fishing
		fishing.set_physics_process(false)
		if map_id == "pituacu":
			# Exercise a shoreline deeper than the nominal cast contact plane.
			fishing.lure_water_domain.position.y += 65.0
		var audio: FishingCastAudio = fishing._cast_audio
		check(not audio._launch.playing and not audio._entry.playing, map_id + " initial silence")
		fishing._enter_phase(fishing.Phase.AIM)
		fishing.cast_power = GameState.get_rod_power() * 0.55
		for i in range(4):
			if is_boat:
				fishing._draw_aim_line()
			else:
				fishing._draw_aim_preview()
		check(not audio._launch.playing and not audio._entry.playing, map_id + " trajectory preview is silent")
		GameState.unlocked_baits.clear()
		if is_boat:
			fishing._do_cast()
		else:
			fishing._start_cast()
		check(not audio._launch.playing and not audio._entry.playing, map_id + " rejected cast is silent")
		GameState.unlocked_baits.append("minhoca")
		fishing.cast_power = GameState.get_rod_power() * 0.55
		if is_boat:
			fishing._do_cast()
		else:
			fishing._start_cast()
			if fishing._cast_pending:
				check(not audio._launch.playing, map_id + " windup is silent")
		var steps := 0
		while fishing.current_phase == fishing.Phase.CAST and steps < 600:
			check(not audio._entry.playing, map_id + " no splash before water contact")
			fishing._process_cast(1.0 / 60.0)
			steps += 1
		check(fishing.current_phase == fishing.Phase.WAIT, map_id + " shared cast reaches wait")
		check(audio._launch.stream == (FishingCastAudio.CAST_SWISH if is_boat else FishingCastAudio.CAST_REEL), map_id + " equipment uses correct launch sound")
		if not is_boat:
			if map_id == "pituacu":
				check(not fishing._water_entry_splash_played and not audio._entry.playing, "Pituaçu stays silent above the fishable boundary")
			for tick in range(240):
				check(audio._entry.playing == fishing._water_entry_splash_played, map_id + " water sound and visual start together")
				if fishing._water_entry_splash_played or fishing.current_phase != fishing.Phase.WAIT:
					break
				fishing._process_wait_with_reel(1.0 / 60.0, false)
			check(fishing._water_entry_splash_played, map_id + " lure crosses the fishable boundary")
		check(audio._entry.playing and audio._entry.stream == FishingCastAudio.WATER_ENTRY, map_id + " splash starts at actual contact")
		get_tree().paused = true
		check(not audio._entry.can_process(), map_id + " splash pauses with gameplay")
		get_tree().paused = false
		AudioManager.set_preferred_level("SFX", 0.0)
		check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Water")) and AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), map_id + " both sounds respect effects zero")
		AudioManager.set_preferred_level("SFX", 0.62)
		await get_tree().create_timer(0.95).timeout
		check(not audio._launch.playing and not audio._entry.playing, map_id + " effects end without replay")
		var ref: WeakRef = weakref(audio)
		scene.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		check(ref.get_ref() == null, map_id + " leaving map frees cast audio")
	print("CAST_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
