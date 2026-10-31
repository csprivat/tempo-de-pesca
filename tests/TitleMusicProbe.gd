extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("TITLE_MUSIC_FAILED: " + label)

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	get_tree().current_scene = main
	var player: AudioStreamPlayer = AudioManager.music_players["Music"]
	check(player.playing, "approved theme starts on title screen")
	check(player.stream.resource_path.ends_with("growing_up_scott_buckley.mp3"), "official asset used")
	check(player.stream.get_length() > 60.0, "complete track decodes")
	check(not player.stream.loop, "original ending preserved without hard loop")
	check(player.volume_db < -50.0, "quiet start for fade in")
	await get_tree().create_timer(2.7).timeout
	check(is_equal_approx(player.volume_db, -12.0), "fade reaches title mix level")
	var position := player.get_playback_position()
	main._on_options()
	await get_tree().create_timer(0.15).timeout
	check(player.get_playback_position() >= position, "options do not restart theme")
	var slider: HSlider = main._options_panel.find_child("MusicVolume", true, false)
	slider.value = 0.0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "options mute theme")
	slider.value = 0.37
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "options restore theme")
	check(is_equal_approx(db_to_linear(AudioManager.get_bus_volume("Music")), 0.37), "saved preference controls bus independently of fade")
	main._close_options()
	var credit: Label = main.find_child("TitleMusicCredit", true, false)
	check(credit != null and credit.is_visible_in_tree(), "attribution visible on title screen")
	check("Scott Buckley" in credit.text and "creativecommons.org/licenses/by/4.0/" in credit.text, "author and license credited")
	await get_tree().process_frame
	check(credit.get_minimum_size().y <= credit.size.y, "credit fits reserved height")
	print("TITLE_CREDIT_LAYOUT rect=%s minimum=%s lines=%d" % [credit.get_rect(), credit.get_minimum_size(), credit.get_line_count()])
	check(credit.position.y + credit.size.y <= 1018.0, "credit stays inside sidebar")
	check(SceneTransition.change_to("res://scenes/Intro.tscn") == OK, "title can transition to intro")
	while SceneTransition.busy:
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	check(not player.playing, "theme fades out after leaving title")
	check(get_tree().current_scene.scene_file_path == "res://scenes/Intro.tscn", "intro remains destination")
	check(SceneTransition.change_to("res://scenes/Main.tscn") == OK, "return to title accepted")
	while SceneTransition.busy:
		await get_tree().process_frame
	check(player.playing and AudioManager.music_players.size() == 1, "return reuses one music player")
	# A rapid return must cancel the prior fade-out callback, even while paused.
	AudioManager.stop_music("Music", 0.3)
	AudioManager.play_music(player.stream, "Music", -12.0, 0.1)
	get_tree().paused = true
	await get_tree().create_timer(0.5).timeout
	check(player.playing and is_equal_approx(player.volume_db, -12.0), "replay cancels stale stop and fades while paused")
	AudioManager.stop_music("Music", 0.1)
	await get_tree().create_timer(0.25).timeout
	check(not player.playing, "fade out completes while paused")
	get_tree().paused = false
	AudioManager.play_music(player.stream)
	check(player.playing and is_zero_approx(player.volume_db), "legacy immediate playback remains supported")
	AudioManager.stop_music()
	check(not player.playing, "legacy immediate stop remains supported")
	# Let the audio server retire the playback created by the immediate restart.
	await get_tree().create_timer(0.2).timeout
	print("TITLE_MUSIC_RESULT failures=%d duration=%.2f" % [failures, player.stream.get_length()])
	get_tree().quit(1 if failures else 0)
