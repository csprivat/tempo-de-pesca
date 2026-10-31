extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("BITE_AUDIO_FAILED: " + label)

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
		var scene = load(MapRegistry.get_scene_path(map_id)).instantiate()
		get_tree().root.add_child(scene)
		await get_tree().process_frame
		var boat := map_id == "dique_do_tororo"
		var fishing = scene if boat else scene.fishing
		fishing.set_physics_process(false)
		var audio: FishingBiteAudio = fishing._bite_audio
		check(not audio._player.playing, map_id + " navigation is silent")
		var fish: FishAI = fishing.fish_in_scene[0] if boat else fishing.encounter_controller.get_active_fish()[0]
		fish.set_physics_process(false)
		for size_class: int in [FishAI.SizeClass.LARGE, FishAI.SizeClass.TROPHY]:
			fishing._enter_phase(fishing.Phase.WAIT)
			check(not audio._active, map_id + " wait ends prior notice")
			# Exercise both classes on the same species without changing production spawning.
			fish.size_class = FishAI.SizeClass.LARGE if size_class == FishAI.SizeClass.LARGE else FishAI.SizeClass.TROPHY
			if boat:
				fishing._hooked_fish = fish
			else:
				fishing.encounter_controller.selected_fish = fish
			fishing._enter_phase(fishing.Phase.HOOK)
			var prompt: Label = fishing.hook_prompt if boat else fishing.encounter_controller.hook_prompt
			check(prompt.visible and audio._player.playing, map_id + " notice starts with visual hook prompt")
			var expected: AudioStream = FishingBiteAudio.TROPHY_BITE if size_class == FishAI.SizeClass.TROPHY else FishingBiteAudio.NORMAL_BITE
			check(audio._player.stream == expected, map_id + " trophy sound only for trophy class")
			get_tree().paused = true
			check(not audio._player.can_process(), map_id + " notice pauses with gameplay")
			get_tree().paused = false
			AudioManager.set_preferred_level("SFX", 0.0)
			check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Fish")), map_id + " effects zero mutes bite")
			AudioManager.set_preferred_level("SFX", 0.62)
			await get_tree().create_timer(0.85).timeout
			check(not audio._player.playing, map_id + " notice is a one-shot")
			audio.begin_bite(fish)
			check(not audio._player.playing, map_id + " same bite does not replay")
			# Use the real timeout path to finish the opportunity without changing its duration.
			fishing._process_hook(10.0)
			check(fishing.current_phase == fishing.Phase.NAVIGATE and not audio._active, map_id + " missed hook clears notice")
		# Rapidly ending one opportunity and beginning another must cancel the old stop callback.
		fishing._enter_phase(fishing.Phase.WAIT)
		if boat:
			fishing._hooked_fish = fish
		else:
			fishing.encounter_controller.selected_fish = fish
		fishing._enter_phase(fishing.Phase.HOOK)
		fishing._enter_phase(fishing.Phase.FIGHT)
		check(not audio._active, map_id + " confirmed hook ends notice")
		fishing._enter_phase(fishing.Phase.HOOK)
		await get_tree().create_timer(0.1).timeout
		check(audio._player.playing, map_id + " rapid new notice cancels stale fade")
		var ref: WeakRef = weakref(audio)
		scene.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		check(ref.get_ref() == null, map_id + " map exit frees notice")
	await get_tree().create_timer(0.3).timeout
	print("BITE_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
