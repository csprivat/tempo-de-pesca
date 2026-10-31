extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("DIQUE_AUDIO_FAILED: " + label)

func wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	GameState.reset_new_game()
	var scene = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(scene)
	var sound: DiqueSoundscape = scene.get_node("DiqueSoundscape")
	await wait_seconds(0.2)
	check(sound._nature.playing and not sound._water.playing, "nature starts; stationary boat is silent")
	check(not sound._nature.stream.loop and sound._water.stream.loop, "nature has intervals; movement water still loops")
	check(sound._nature.bus == "SFX" and sound._water.bus == "Water", "both respect existing effects channels")
	var original_x: float = scene.boat.global_position.x
	Input.action_press("mover_direita")
	await wait_seconds(0.3)
	check(scene.boat.global_position.x > original_x + 30.0, "real controller moves the boat")
	check(sound._water.playing and sound._water.volume_linear > 0.1, "water follows actual movement")
	Input.action_release("mover_direita")
	await wait_seconds(0.55)
	check(not sound._water.playing and sound._movement_gain == 0.0, "stopping fades water to silence")
	# Holding a direction against the clamped boundary must not produce movement water.
	scene.boat.global_position.x = scene.WORLD_WIDTH - scene.BOAT_EDGE_MARGIN
	await wait_seconds(0.1)
	Input.action_press("mover_direita")
	await wait_seconds(0.55)
	check(not sound._water.playing, "blocked movement at world limit is silent")
	Input.action_release("mover_direita")
	Input.action_press("mover_esquerda")
	await wait_seconds(0.3)
	check(sound._water.playing, "reverse direction also triggers water")
	get_tree().paused = true
	await wait_seconds(0.2)
	check(not sound._water.playing and sound._movement_gain == 0.0, "pause clears movement sound immediately")
	check(not sound._nature.can_process(), "nature pauses with gameplay")
	Input.action_release("mover_esquerda")
	get_tree().paused = false
	await wait_seconds(0.4)
	check(not sound._water.playing and sound._nature.playing, "resume stationary does not retrigger water")
	Input.action_press("mover_esquerda")
	await wait_seconds(0.2)
	scene._enter_phase(scene.Phase.AIM)
	await wait_seconds(0.55)
	check(not sound._water.playing, "aiming stops boat water even with direction held")
	Input.action_release("mover_esquerda")
	AudioManager.set_preferred_level("SFX", 0.0)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Water")), "zero effects silences both layers")
	AudioManager.set_preferred_level("SFX", 0.62)
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Water")), "effects volume restored")
	sound._nature.seek(8.8)
	await wait_seconds(1.0)
	check(not sound._nature.playing and sound._nature_waiting, "nature ends into silence without immediate repetition")
	check(sound._nature_silence_remaining >= 29.0 and sound._nature_silence_remaining <= 50.0, "nature silence is between 30 and 50 seconds")
	var silence_left: float = sound._nature_silence_remaining
	get_tree().paused = true
	await wait_seconds(0.3)
	check(is_equal_approx(sound._nature_silence_remaining, silence_left), "pause freezes nature silence timer")
	get_tree().paused = false
	# Advance only the waiting interval to check replay without a real 50-second wait.
	sound._nature_silence_remaining = 0.1
	await wait_seconds(0.2)
	check(sound._nature.playing and not sound._nature_waiting, "nature resumes after silence")
	scene._enter_phase(scene.Phase.NAVIGATE)
	Input.action_press("mover_esquerda")
	await wait_seconds(0.2)
	scene.runtime_ui_modal_locked = true
	await wait_seconds(0.55)
	check(not sound._water.playing, "modal movement lock stops water")
	Input.action_release("mover_esquerda")
	var nature: WeakRef = weakref(sound._nature)
	var water: WeakRef = weakref(sound._water)
	scene.queue_free()
	await wait_seconds(0.2)
	check(nature.get_ref() == null and water.get_ref() == null, "leaving map frees both players")
	scene = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(scene)
	check(scene.get_node("DiqueSoundscape").get_child_count() == 2, "return creates exactly two local players")
	scene.queue_free()
	await wait_seconds(0.2)
	var other = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(other)
	check(other.get_node_or_null("DiqueSoundscape") == null, "Dique audio does not leak into Itacimirim")
	other.queue_free()
	await wait_seconds(0.3)
	print("DIQUE_AUDIO_RESULT failures=%d" % failures)
	get_tree().quit(1 if failures else 0)
