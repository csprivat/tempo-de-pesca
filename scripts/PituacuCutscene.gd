class_name PituacuCutscene
extends CanvasLayer

signal completed

const Motion = preload("res://scripts/UIMotion.gd")
const MEDIA := "res://assets/acts/act_3/cutscenes/encerramento_pituacu/media/"
const MESSAGE_VIDEO: VideoStream = preload(MEDIA + "tdp_video_final.ogv")
const ENDING_MUSIC: AudioStream = preload("res://assets/audio/music/childhood_scott_buckley.mp3")
const MUSIC_VOLUME_DB := -16.0
const LINES := [
	"Lembra das primeiras pescarias no Dique? De lá pra cá, você cresceu muito.",
	"Do Dique a Itacimirim, cada pescaria me ensinou uma coisa. E essa traíra de hoje eu não vou esquecer!",
	"E aí, qual será a próxima pescaria?",
]
const SIZE := Vector2(1920, 1080)

var shot_index := -1
var dialogue_index := -1
var canvas: Control
var video: VideoStreamPlayer
var portrait: TextureRect
var portrait_clip: Control
var dialogue_panel: Panel
var speaker_label: Label
var dialogue: Label
var advance: Button
var shade: ColorRect
var _envelope: Button
var _message_overlay: ColorRect
var _message_video: VideoStreamPlayer
var _close_message: Button
var _skip: Button
var _ambience: IntermittentAmbience
var motion: Tween
var transition: Tween
var _was_paused := false
var _done := false
var _transitioning := false
var _shot_elapsed := 0.0
var _music_started := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	_was_paused = get_tree().paused
	get_tree().paused = true
	_build_presentation()
	AudioManager.play_music(ENDING_MUSIC, "Music", MUSIC_VOLUME_DB, 2.5)
	_music_started = true
	_ambience = IntermittentAmbience.new()
	_ambience.source = preload("res://assets/audio/ambience/pituacu_water_wind.ogg")
	_ambience.volume_db = -20.0
	add_child(_ambience)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_show_video(0)

func _exit_tree() -> void:
	# Unexpected teardown stops our music; normal completion keeps the fade
	# running on AudioManager, which survives this cutscene and its pause.
	_stop_ending_music(0.0)
	for tween: Tween in [motion, transition]:
		if tween != null:
			tween.kill()
	if is_instance_valid(video):
		video.stop()
		video.stream = null
	if is_instance_valid(_message_video):
		_message_video.stop()
		_message_video.stream = null
	if get_tree() != null:
		get_tree().paused = _was_paused

func _build_presentation() -> void:
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	canvas = Control.new()
	canvas.size = SIZE
	canvas.theme = UISkin.THEME
	add_child(canvas)
	video = VideoStreamPlayer.new()
	video.expand = true
	video.stream = load(MEDIA + "caminhada_hq.ogv")
	video.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	canvas.add_child(video)
	UISkin.place(video, Rect2(0, 0, 1920, 1080))
	video.finished.connect(_on_video_finished)
	# An unmoving cream/ink frame surrounds the gently moving cropped artwork.
	var frame := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f5ead2")
	style.border_color = Color("241c15")
	style.set_border_width_all(5)
	frame.add_theme_stylebox_override("panel", style)
	canvas.add_child(frame)
	UISkin.place(frame, Rect2(208, 24, 1504, 838))
	portrait_clip = Control.new()
	portrait_clip.clip_contents = true
	frame.add_child(portrait_clip)
	UISkin.place(portrait_clip, Rect2(14, 14, 1476, 810))
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait_clip.add_child(portrait)
	UISkin.place(portrait, Rect2(0, 0, 1476, 810))
	portrait.pivot_offset = portrait.size * 0.5
	dialogue_panel = Panel.new()
	dialogue_panel.set_script(preload("res://scripts/ComicSpeechBubble.gd"))
	canvas.add_child(dialogue_panel)
	dialogue = Label.new()
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size", 32)
	dialogue.add_theme_color_override("font_color", Color("241c15"))
	var dialogue_font := FontVariation.new()
	dialogue_font.base_font = preload("res://assets/shared/ui/fonts/nunito_sans_variable.ttf")
	dialogue_font.variation_opentype = {"wght": 700.0}
	dialogue.add_theme_font_override("font", dialogue_font)
	dialogue_panel.add_child(dialogue)
	speaker_label = Label.new()
	speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UISkin.menu_command_text(speaker_label, 27, Color("fff6df"))
	var badge := StyleBoxFlat.new()
	badge.bg_color = Color("356461")
	badge.set_corner_radius_all(24)
	speaker_label.add_theme_stylebox_override("normal", badge)
	dialogue_panel.add_child(speaker_label)
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UISkin.place(dialogue, Rect2(64, 140, 372, 220))
	advance = Button.new()
	advance.theme = UISkin.menu_theme()
	UISkin.menu_icon(advance, UISkin.MENU_NEXT_ICON)
	advance.text = tr("continue")
	canvas.add_child(advance)
	UISkin.place(advance, Rect2(1394, 950, 318, 60))
	advance.pressed.connect(request_advance)
	_skip = Button.new()
	_skip.theme = UISkin.menu_theme()
	UISkin.menu_icon(_skip, UISkin.MENU_NEXT_ICON, 20)
	_skip.text = tr("skip")
	canvas.add_child(_skip)
	UISkin.place(_skip, Rect2(1640, 42, 205, 48))
	_skip.pressed.connect(finish)
	_build_envelope()
	shade = ColorRect.new()
	shade.color = Color.BLACK
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(shade)
	UISkin.place(shade, Rect2(Vector2.ZERO, SIZE))

func _build_envelope() -> void:
	_envelope = preload("res://scripts/PituacuEnvelope.gd").new()
	canvas.add_child(_envelope)
	UISkin.place(_envelope, Rect2(1390, 917, 156, 64))
	_envelope.hide()
	_envelope.pressed.connect(_open_envelope)

	_message_overlay = ColorRect.new()
	_message_overlay.color = Color(0, 0, 0, 0.75)
	canvas.add_child(_message_overlay)
	UISkin.place(_message_overlay, Rect2(Vector2.ZERO, SIZE))
	_message_overlay.hide()

	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	_message_overlay.add_child(panel)
	UISkin.place(panel, Rect2(712, 42, 496, 996))

	var title := Label.new()
	title.text = "Para você, meu filho"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UISkin.menu_command_text(title, 28, Color("241c15"))
	panel.add_child(title)
	UISkin.place(title, Rect2(16, 12, 464, 40))

	_message_video = VideoStreamPlayer.new()
	_message_video.expand = true
	_message_video.stream = MESSAGE_VIDEO
	_message_video.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_message_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_message_video)
	UISkin.place(_message_video, Rect2(14, 58, 468, 832))
	_message_video.finished.connect(_close_envelope)

	_close_message = Button.new()
	_close_message.text = "Voltar à caminhada"
	UISkin.paper_menu_command(_close_message)
	_close_message.alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_close_message)
	UISkin.place(_close_message, Rect2(48, 916, 400, 56))
	_close_message.pressed.connect(_close_envelope)

func _open_envelope() -> void:
	if _done or _transitioning or shot_index != 4 or _message_overlay.visible:
		return
	video.paused = true
	_set_cutscene_audio_paused(true)
	_envelope.hide()
	_skip.hide()
	_message_overlay.show()
	_close_message.grab_focus()
	_message_video.play()

func _close_envelope() -> void:
	_message_video.stop()
	_message_overlay.hide()
	_skip.show()
	_envelope.show()
	_envelope.grab_focus()
	_set_cutscene_audio_paused(false)
	video.paused = false

func _set_cutscene_audio_paused(paused: bool) -> void:
	_ambience.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	var music: AudioStreamPlayer = AudioManager.music_players.get("Music")
	if is_instance_valid(music) and music.stream == ENDING_MUSIC:
		music.stream_paused = paused

func _fit() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var factor := minf(viewport_size.x / SIZE.x, viewport_size.y / SIZE.y)
	canvas.scale = Vector2.ONE * factor
	canvas.position = (viewport_size - SIZE * factor) * 0.5

func _process(delta: float) -> void:
	_shot_elapsed += delta
	if _done or _transitioning:
		return
	# Pause/resume the SAME stream. The walking sequence never restarts or seeks.
	if shot_index == 0 and video.stream_position >= 2.0:
		_change_shot(1)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if _message_overlay.visible:
		if event.is_action_pressed(&"ui_cancel"):
			get_viewport().set_input_as_handled()
			_close_envelope()
		return
	if shot_index == 4 and _envelope.has_focus() and event.is_action_pressed(&"ui_accept"):
		return
	if event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		request_advance()
	elif event.is_action_pressed(&"ui_cancel"):
		# Consume Escape so the underlying pause menu cannot open during the scene.
		get_viewport().set_input_as_handled()

func request_advance() -> void:
	if _done or _transitioning or shot_index not in [1, 2, 3] or _shot_elapsed < 0.4:
		return
	if Motion.finish_text(dialogue):
		return
	_change_shot(shot_index + 1)

func _change_shot(next_shot: int) -> void:
	if _transitioning or _done:
		return
	_transitioning = true
	video.paused = true
	transition = create_tween()
	transition.tween_property(shade, "color:a", 1.0, 0.22)
	transition.tween_callback(func() -> void:
		if next_shot == 4:
			_show_video(next_shot)
		else:
			_show_dialogue(next_shot)
	)
	transition.tween_property(shade, "color:a", 0.0, 0.32)
	transition.tween_callback(func() -> void: _transitioning = false)

func _show_video(index: int) -> void:
	shot_index = index
	_shot_elapsed = 0.0
	portrait_clip.get_parent().hide()
	dialogue_panel.hide()
	advance.hide()
	video.show()
	if index == 0:
		video.play()
		create_tween().tween_property(shade, "color:a", 0.0, 0.6)
	video.paused = false
	_envelope.visible = index == 4

func _show_dialogue(index: int) -> void:
	shot_index = index
	_shot_elapsed = 0.0
	dialogue_index = index - 1
	video.hide()
	portrait_clip.get_parent().show()
	dialogue_panel.show()
	advance.show()
	if dialogue_index == 1:
		UISkin.place(dialogue_panel, Rect2(1160, 80, 520, 520))
		dialogue_panel.set("points_left", true)
		UISkin.place(dialogue, Rect2(62, 130, 396, 260))
	else:
		UISkin.place(dialogue_panel, Rect2(230, 100, 500, 500))
		dialogue_panel.set("points_left", false)
		UISkin.place(dialogue, Rect2(64, 140, 372, 220))
	speaker_label.text = "Arthur" if dialogue_index == 1 else "Cristian"
	UISkin.place(speaker_label, Rect2((dialogue_panel.size.x - 180.0) * 0.5, 63, 180, 48))
	var source: Texture2D = load(MEDIA + "quadro%d.png" % (dialogue_index + 1))
	var cropped := AtlasTexture.new()
	cropped.atlas = source
	cropped.region = Rect2(Vector2(25, 25), source.get_size() - Vector2(50, 50))
	portrait.texture = cropped
	portrait.scale = Vector2.ONE
	if motion != null:
		motion.kill()
	motion = create_tween()
	motion.tween_property(portrait, "scale", Vector2.ONE * 1.018, 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	dialogue.text = LINES[dialogue_index]
	Motion.reveal_text(dialogue, 0.3)
	advance.text = tr("continue")
	advance.grab_focus()

func _on_video_finished() -> void:
	if shot_index == 4:
		_envelope.hide()
		_stop_ending_music(0.6)
		_transitioning = true
		transition = create_tween()
		transition.tween_property(shade, "color:a", 1.0, 0.6)
		transition.tween_callback(finish)

func finish() -> void:
	if _done:
		return
	_done = true
	if _message_overlay.visible:
		_close_envelope()
	_stop_ending_music(0.6)
	video.stop()
	get_tree().paused = _was_paused
	completed.emit()
	queue_free()

func _stop_ending_music(fade_seconds: float) -> void:
	if not _music_started:
		return
	_music_started = false
	var player: AudioStreamPlayer = AudioManager.music_players.get("Music")
	if is_instance_valid(player) and player.stream == ENDING_MUSIC:
		AudioManager.stop_music("Music", fade_seconds)
