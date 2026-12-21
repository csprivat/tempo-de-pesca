extends Node

var failures := 0
var completed_count := 0

func _ready() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("CUTSCENE_CHECK_FAILED: " + message)

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		push_error("An isolated profile is required")
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	scene._apply_capture_progression("traira", FishAI.SizeClass.TROPHY, true)
	scene._resume_celebration()
	scene._start_ending_cutscene()
	var cutscene: PituacuCutscene = scene._ending_cutscene
	var music: AudioStreamPlayer = AudioManager.music_players.get("Music")
	check(is_instance_valid(music) and music.stream == PituacuCutscene.ENDING_MUSIC, "Childhood selected on Music bus")
	check(music.playing and music.can_process(), "ending music plays during narrative pause")
	var music_output := AudioEffectCapture.new()
	music_output.buffer_length = 5.0
	var music_bus := AudioServer.get_bus_index("Music")
	AudioServer.add_bus_effect(music_bus, music_output)
	var previous_music_position := 0.0
	cutscene.completed.connect(func() -> void: completed_count += 1)
	check(get_tree().paused, "gameplay paused")
	check(scene.player.movement_locked, "movement locked")
	check(GameState.pending_pituacu_celebration, "ending remains pending until completion")
	await get_tree().create_timer(0.9).timeout
	check(cutscene.video.get_video_texture().get_width() == 1280, "native video resolution retained")
	check(cutscene.video.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "smooth video scaling")
	await capture("video_inicio")
	var held_position := -1.0
	for expected in [1, 2, 3]:
		var deadline := Time.get_ticks_msec() + 7000
		while (cutscene.shot_index != expected or cutscene._transitioning) and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
		check(cutscene.shot_index == expected, "walking reaches portrait %d" % expected)
		await get_tree().create_timer(0.7).timeout
		check(music.playing and music.get_playback_position() > previous_music_position, "music continues without restart at portrait %d" % expected)
		previous_music_position = music.get_playback_position()
		if expected == 1:
			var samples := music_output.get_buffer(music_output.get_frames_available())
			var peak := 0.0
			for sample: Vector2 in samples:
				peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
			check(peak > db_to_linear(-55.0), "Childhood produces actual mixed audio")
			print("CUTSCENE_MUSIC_OUTPUT frames=%d peak_db=%.1f" % [samples.size(), linear_to_db(peak)])
			AudioServer.remove_bus_effect(music_bus, AudioServer.get_bus_effect_count(music_bus) - 1)
			check(is_equal_approx(music.volume_db, PituacuCutscene.MUSIC_VOLUME_DB), "soft music level after fade-in")
			AudioManager.set_preferred_level("Music", 0.0)
			check(AudioServer.is_bus_mute(music_bus), "music preference zero mutes ending")
			AudioManager.set_preferred_level("Music", 1.0)
			check(not AudioServer.is_bus_mute(music_bus), "music preference restores ending")
		check(cutscene.video.paused or not cutscene.video.is_playing(), "video pauses during dialogue")
		var position_before := cutscene.video.stream_position
		if held_position < 0.0:
			held_position = position_before
		check(is_equal_approx(held_position, position_before), "no video between dialogue panels")
		check(cutscene.dialogue.self_modulate.a == 1.0, "line finishes revealing on its own")
		await get_tree().create_timer(0.3).timeout
		check(is_equal_approx(position_before, cutscene.video.stream_position), "walking position held")
		check(cutscene.portrait.scale.x > 1.0, "native portrait tween advances")
		check(cutscene.dialogue.get_line_count() * cutscene.dialogue.get_line_height() <= cutscene.dialogue.size.y, "dialogue fits speech balloon")
		var silhouette: PackedVector2Array = cutscene.dialogue_panel.call("_silhouette")
		check(not Geometry2D.triangulate_polygon(silhouette).is_empty(), "speech balloon is a single fillable silhouette")
		var points_left: bool = expected == 2
		var balloon_width: float = cutscene.dialogue_panel.size.x
		check(Array(silhouette).any(func(point: Vector2) -> bool:
			return point.x < 0.0 if points_left else point.x > balloon_width
		), "speech tail extends toward the speaker")
		await capture("quadro%d" % expected)
		cutscene.request_advance()
		await get_tree().process_frame
	await get_tree().create_timer(0.9).timeout
	check(is_instance_valid(cutscene) and cutscene.shot_index == 4, "final walking follows all dialogues")
	check(cutscene.video.stream_position > held_position, "final walking resumes")
	await capture("video_final")
	check(cutscene._envelope.visible, "envelope appears during final walking")
	var walk_position := cutscene.video.stream_position
	cutscene._envelope.pressed.emit()
	check(cutscene._message_overlay.visible and cutscene.video.paused, "opening envelope pauses the final walk")
	check(cutscene._close_message.has_focus() and music.stream_paused, "message takes focus and pauses the score")
	await get_tree().create_timer(0.5).timeout
	check(cutscene._message_video.is_playing() and cutscene._message_video.stream_position > 0.0, "personal message plays automatically")
	check(cutscene._message_video.get_video_texture().get_size() == Vector2(432, 768), "personal video keeps portrait orientation")
	check(is_equal_approx(cutscene.video.stream_position, walk_position), "walking frame is held during the message")
	cutscene._close_message.pressed.emit()
	check(not cutscene._message_overlay.visible and not cutscene.video.paused, "closing message resumes the same walk")
	check(not cutscene._message_video.is_playing() and not music.stream_paused, "message stops and score resumes")
	cutscene._envelope.pressed.emit()
	check(is_zero_approx(cutscene._message_video.stream_position), "reopening starts the message from the beginning")
	cutscene._message_video.finished.emit()
	check(not cutscene._message_overlay.visible and not cutscene.video.paused, "message completion also resumes the walk")
	var finish_deadline := Time.get_ticks_msec() + 5000
	while completed_count == 0 and Time.get_ticks_msec() < finish_deadline:
		await get_tree().process_frame
	await get_tree().process_frame
	check(completed_count == 1, "completion emitted once")
	await get_tree().process_frame
	var credits: CanvasLayer = null
	for child: Node in scene.get_children():
		if child.get_script() == load("res://scripts/FinalCredits.gd"):
			credits = child as CanvasLayer
	check(is_instance_valid(credits), "ending opens final credits")
	check(GameState.pending_pituacu_celebration, "completion remains pending during credits")
	check(get_tree().paused and scene.celebration_active, "credits keep gameplay locked")
	check(music.playing and music.stream.resource_path.ends_with("growing_up_scott_buckley.mp3"), "credits switch to Growing Up")
	if not is_instance_valid(credits):
		get_tree().quit(1)
		return
	credits.finish()
	check(not GameState.pending_pituacu_celebration, "credits completion persisted")
	var menu_deadline := Time.get_ticks_msec() + 10000
	while SceneTransition.busy and Time.get_ticks_msec() < menu_deadline:
		await get_tree().process_frame
	check(not SceneTransition.busy and not get_tree().paused, "credits restore unpaused menu")
	check(get_tree().current_scene != null and get_tree().current_scene.scene_file_path == "res://scenes/Main.tscn", "credits return to main menu")
	check(SaveManager.load_game() and not GameState.pending_pituacu_celebration, "finished credits stay completed after loading save")
	# Skipping and teardown must also restore the previous pause state.
	var skipped: PituacuCutscene = load("res://scenes/PituacuCutscene.tscn").instantiate()
	add_child(skipped)
	skipped.finish()
	await get_tree().process_frame
	check(not get_tree().paused, "skip restores gameplay")
	await get_tree().create_timer(0.7).timeout
	check(not music.playing, "skip completes music fade after cutscene exits")
	get_tree().paused = true
	var nested: PituacuCutscene = load("res://scenes/PituacuCutscene.tscn").instantiate()
	add_child(nested)
	nested.finish()
	await get_tree().process_frame
	check(get_tree().paused, "existing pause preserved")
	get_tree().paused = false
	await get_tree().create_timer(0.7).timeout
	check(not music.playing, "music fades even if prior gameplay state was paused")
	var removed: PituacuCutscene = load("res://scenes/PituacuCutscene.tscn").instantiate()
	add_child(removed)
	removed.queue_free()
	await get_tree().process_frame
	check(not music.playing, "unexpected teardown stops ending music")
	get_tree().current_scene.queue_free()
	await get_tree().process_frame
	# Allow the video/audio servers to release queued presentation resources
	# before shutting down the isolated process.
	await get_tree().create_timer(0.3).timeout
	print("PITUACU_CUTSCENE_OK" if failures == 0 else "PITUACU_CUTSCENE_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var folder := ProjectSettings.globalize_path("res://.validation/act3/cutscene")
	DirAccess.make_dir_recursive_absolute(folder)
	get_viewport().get_texture().get_image().save_png(folder.path_join(label + ".png"))
