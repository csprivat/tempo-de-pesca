extends Control

const PASSAGES: Array = [["intro_1", "intro_2"], ["intro_3", "intro_4"]]
const TEXT_CHARACTERS_PER_SECOND := 21.0
const INTRO_MUSIC: AudioStream = preload("res://assets/audio/music/growing_up_scott_buckley.mp3")
const INTRO_MUSIC_VOLUME_DB := -16.0
var current_scene := 0
var typewriter_pos := 0.0
var is_transitioning := false
var _retry := false
var _continue: Button
var _progress: Label
var _error: Label

@onready var text_label: RichTextLabel = $TextLabel
@onready var skip_button: Button = $SkipButton

func _ready() -> void:
	theme = UISkin.menu_theme()
	AudioManager.play_music(INTRO_MUSIC, "Music", INTRO_MUSIC_VOLUME_DB, 1.2)
	var backdrop := Control.new()
	backdrop.set_script(preload("res://scripts/IntroAnimatedBackground.gd"))
	add_child(backdrop)
	move_child(backdrop, 0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$BG.color = Color(UISkin.INK, 0.22)
	$BG.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	text_label.offset_left = -640
	text_label.offset_right = 640
	text_label.offset_top = 120
	text_label.offset_bottom = 200
	text_label.add_theme_font_size_override("normal_font_size", 56)
	var caption_background := StyleBoxFlat.new()
	caption_background.bg_color = Color(UISkin.INK, 0.3)
	caption_background.set_corner_radius_all(UISkin.CORNER_RADIUS)
	caption_background.content_margin_left = 16
	caption_background.content_margin_right = 16
	caption_background.content_margin_top = 10
	caption_background.content_margin_bottom = 10
	text_label.add_theme_stylebox_override("normal", caption_background)
	text_label.add_theme_color_override("default_color", UISkin.SAND)
	text_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	text_label.add_theme_constant_override("shadow_offset_y", 2)
	text_label.bbcode_enabled = false
	text_label.scroll_active = false
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_fit_caption)
	UISkin.secondary(skip_button, 20)
	UISkin.menu_icon(skip_button, UISkin.MENU_NEXT_ICON, 20)
	skip_button.text = tr("skip")
	skip_button.offset_left = -190
	skip_button.offset_right = -48
	skip_button.offset_top = 40
	skip_button.offset_bottom = 96
	skip_button.pressed.connect(_skip)
	_continue = Button.new()
	UISkin.menu_icon(_continue, UISkin.MENU_PLAY_ICON)
	_continue.text = tr("continue")
	_continue.custom_minimum_size = Vector2(260, 64)
	add_child(_continue)
	_continue.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_continue.offset_left = -130
	_continue.offset_right = 130
	_continue.offset_top = -160
	_continue.offset_bottom = -96
	_continue.pressed.connect(_advance)
	_progress = Label.new()
	_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress.add_theme_font_size_override("font_size", 20)
	_progress.add_theme_color_override("font_color", UISkin.MUTED)
	add_child(_progress)
	_progress.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_progress.offset_left = -200
	_progress.offset_right = 200
	_progress.offset_top = -72
	_progress.offset_bottom = -32
	_error = Label.new()
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_error)
	_error.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_error.offset_left = -500
	_error.offset_right = 500
	_error.offset_top = 180
	_error.offset_bottom = 260
	_show_scene(0)
	_continue.grab_focus()

func _exit_tree() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.stop_music("Music", 1.5)

func _process(delta: float) -> void:
	if is_transitioning or _retry:
		return
	typewriter_pos = minf(typewriter_pos + TEXT_CHARACTERS_PER_SECOND * delta, text_label.get_total_character_count())
	text_label.visible_characters = int(typewriter_pos)

func _show_scene(index: int) -> void:
	current_scene = index
	typewriter_pos = 0.0
	get_node("IntroAnimatedBackground").show_passage(index)
	var paragraphs := PackedStringArray()
	for key: String in PASSAGES[index]:
		paragraphs.append(tr(key))
	text_label.text = "\n\n".join(paragraphs)
	_fit_caption()
	text_label.visible_characters = 0
	_progress.text = "%d / %d" % [index + 1, PASSAGES.size()]
	_continue.text = tr("ui_begin_fishing" if index == PASSAGES.size() - 1 else "continue")
	_error.hide()

func _fit_caption() -> void:
	if not is_instance_valid(text_label):
		return
	var font := text_label.get_theme_font("normal_font")
	var width := minf(1280.0, minf(size.x - 96.0, font.get_string_size(text_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 56).x + 32.0))
	var measured := font.get_multiline_string_size(text_label.text, HORIZONTAL_ALIGNMENT_CENTER, width - 32.0, 56)
	text_label.offset_left = -width * 0.5
	text_label.offset_right = width * 0.5
	text_label.offset_bottom = text_label.offset_top + ceilf(measured.y) + 20.0

func _advance() -> void:
	if is_transitioning:
		return
	if _retry:
		_go_to_fishing()
	elif text_label.visible_characters < text_label.get_total_character_count():
		typewriter_pos = text_label.get_total_character_count()
		text_label.visible_characters = text_label.get_total_character_count()
	else:
		_next_scene()

func _next_scene() -> void:
	if current_scene + 1 < PASSAGES.size():
		_show_scene(current_scene + 1)
	else:
		_go_to_fishing()

func _skip() -> void:
	_go_to_fishing()

func _go_to_fishing() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	_continue.disabled = true
	skip_button.disabled = true
	if not SaveManager.save_game():
		_restore_after_failure()
		return
	if MapRegistry.route_to_map(get_tree(), GameState.current_map_id, _restore_after_failure) != OK:
		_restore_after_failure()

func _restore_after_failure() -> void:
	is_transitioning = false
	_retry = true
	_continue.disabled = false
	skip_button.disabled = false
	_continue.text = tr("ui_retry")
	_error.text = tr("ui_intro_failed")
	_error.show()
	_continue.grab_focus()
