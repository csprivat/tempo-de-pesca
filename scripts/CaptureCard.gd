class_name CaptureCard
extends PanelContainer

const Motion = preload("res://scripts/UIMotion.gd")

const CAPTURE_WIN: AudioStream = preload("res://assets/audio/sfx/fish_capture_win.wav")
const CAPTURE_VOLUME_DB := -6.0

var _heading: Label
var _collection_button: Button
var _species_id := ""
var _runtime_ui: SharedRuntimeUI
var _species: Label
var _details: Label
var effect: AnimatedSprite2D
var _remaining := 0.0
var _capture_audio: AudioStreamPlayer

func _ready() -> void:
	name = "CaptureCard"
	theme = UISkin.THEME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UISkin.box(0.48))
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	offset_left = -340
	offset_right = 340
	offset_top = 28
	offset_bottom = 182
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 140)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 2)
	margin.add_child(body)
	_heading = Label.new()
	_heading.text = tr("ui_capture_result")
	_heading.add_theme_color_override("font_color", UISkin.GOLD)
	_heading.add_theme_font_size_override("font_size", 18)
	_species = Label.new()
	UISkin.title(_species, 32)
	_species.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details = Label.new()
	_details.add_theme_font_size_override("font_size", 22)
	for label: Label in [_heading, _species, _details]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(label)
	_collection_button = Button.new()
	_collection_button.focus_mode = Control.FOCUS_NONE
	_collection_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	UISkin.menu_command(_collection_button)
	_collection_button.pressed.connect(_open_species)
	body.add_child(_collection_button)
	effect = AnimatedSprite2D.new()
	effect.sprite_frames = preload("res://assets/shared/ui/animations/ui_capture_highlight_v1.tres")
	effect.position = Vector2(70, 77)
	effect.scale = Vector2.ONE * 0.45
	add_child(effect)
	_capture_audio = AudioStreamPlayer.new()
	_capture_audio.name = "CaptureWin"
	_capture_audio.stream = CAPTURE_WIN
	_capture_audio.bus = "SFX"
	_capture_audio.volume_db = CAPTURE_VOLUME_DB
	add_child(_capture_audio)
	hide()

func present(species_id: String, weight: float, length_cm: float = -1.0, first_species: bool = false) -> void:
	_species_id = species_id
	_runtime_ui = get_tree().get_first_node_in_group(&"runtime_ui") as SharedRuntimeUI
	_heading.text = tr("ui_capture_new_species" if first_species else "ui_capture_result")
	_collection_button.hide()
	var record: Dictionary = FishData.get_species(species_id)
	var key := "name_en" if TranslationServer.get_locale().begins_with("en") else "name_pt"
	_species.text = String(record.get(key, species_id))
	_details.text = "%.2f kg" % weight
	if length_cm > 0:
		_details.text += " · %.1f cm" % length_cm
	_remaining = 5.0
	show()
	Motion.reveal(self, Motion.REWARD_SECONDS)
	effect.stop()
	if Motion.reduced:
		effect.animation = &"capture"
		effect.frame = 0
	else:
		effect.play(&"capture")
	# The fishing controllers present the card only after inventory accepts
	# the catch. Share that confirmed event across all three maps.
	_capture_audio.play()

func dismiss() -> void:
	Motion.reset(self)
	_remaining = 0.0
	if effect != null:
		effect.stop()
	hide()

func _process(delta: float) -> void:
	if _remaining > 0.0:
		var available := is_instance_valid(_runtime_ui) and _runtime_ui.can_open_capture_species()
		_collection_button.visible = available
		var shortcut := "View" if SharedRuntimeUI.joypad_prompts else "I"
		_collection_button.text = "%s · %s" % [shortcut, tr("ui_capture_open_species")]
		_remaining -= delta
		if _remaining <= 0.0:
			_remaining = 0.0
			_collection_button.hide()
			effect.stop()
			Motion.fade_out(self)

func _unhandled_input(event: InputEvent) -> void:
	if _remaining > 0.0 and event.is_action_pressed(&"inventario", false) and _open_species():
		get_viewport().set_input_as_handled()

func _open_species() -> bool:
	if is_instance_valid(_runtime_ui) and _runtime_ui.open_capture_species(_species_id):
		dismiss()
		return true
	return false

func _exit_tree() -> void:
	if is_instance_valid(_capture_audio):
		_capture_audio.stop()
		_capture_audio.stream = null
