extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var theme_music: AudioStream = load("res://assets/audio/music/growing_up_scott_buckley.mp3")
	AudioManager.play_music(theme_music, "Music", -12.0)
	await get_tree().create_timer(0.6).timeout
	var music: AudioStreamPlayer = AudioManager.music_players["Music"]
	var position := music.get_playback_position()
	var preferred_level := AudioManager.get_preferred_level("Music")
	var intro := load("res://scenes/Intro.tscn").instantiate() as Control
	add_child(intro)
	await get_tree().process_frame
	assert(AudioManager.music_players["Music"] == music and music.playing)
	assert(music.get_playback_position() >= position)
	var background := intro.get_node("IntroAnimatedBackground")
	var player: AnimatedSprite2D = background.player
	assert(player.sprite_frames.get_frame_count(&"preparativos") == 49)
	assert(player.sprite_frames.get_animation_speed(&"preparativos") == 24.0)
	assert(player.sprite_frames.get_frame_texture(&"preparativos", 0).get_size() == Vector2(1728, 960))
	assert(intro.text_label.text.begins_with("Toda memória tem um começo.\n\nPara Arthur"))
	assert(intro.text_label.text.contains("primeiro puxão na linha."))
	assert(intro._progress.text == "1 / 2")
	var first := player.frame
	await get_tree().create_timer(0.6).timeout
	assert(player.frame != first)
	intro._advance()
	assert(intro.current_scene == 0)
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://art_review/ui/intro_preparativos_v1")
	get_viewport().get_texture().get_image().save_png("res://art_review/ui/intro_preparativos_v1/intro_1080.png")
	await get_tree().create_timer(2.1).timeout
	assert(player.is_playing())
	assert(is_equal_approx(player.scale.x, player.scale.y))
	intro._advance()
	assert(intro.current_scene == 1)
	assert(intro.text_label.text.begins_with("O que parecia apenas uma brincadeira"))
	assert(intro.text_label.text.contains("Tempo de Pesca é um convite"))
	assert(intro._progress.text == "2 / 2")
	assert(player.animation == &"arthur")
	assert(player.sprite_frames.get_frame_count(&"arthur") == 49)
	intro._advance()
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://art_review/ui/intro_preparativos_v1/intro_02_1080.png")
	var second_frame := player.frame
	await get_tree().create_timer(2.2).timeout
	assert(player.is_playing() and player.frame != second_frame)
	assert(music.playing and music.get_playback_position() > position)
	assert(is_equal_approx(music.volume_db, -16.0))
	assert(AudioManager.get_preferred_level("Music") == preferred_level)
	intro.queue_free()
	await get_tree().process_frame
	assert(music.playing)
	await get_tree().create_timer(1.7).timeout
	assert(not music.playing)
	print("INTRO_ANIMATION_OK")
	get_tree().quit()
