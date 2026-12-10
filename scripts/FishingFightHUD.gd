class_name FishingFightHUD
extends Control

const Motion = preload("res://scripts/UIMotion.gd")
const WARNING_THRESHOLD := 0.77
const WARNING_CLEAR_THRESHOLD := 0.72

var line_tension_label: Label
var line_tension_bar: ProgressBar
var fish_stamina_label: Label
var fish_stamina_bar: ProgressBar
var _fish_label_key := "fish_stamina"
var _high_tension := false
var _show_intro := false

@onready var _fish_icon: TextureRect = $FishIcon
@onready var _line_warning: Label = $LineWarning
@onready var _status: Label = $Status
@onready var _intro_timer: Timer = $IntroTimer
@onready var _threshold_marker: ColorRect = $LineTensionBar/Threshold

func update_resistance(line_tension: float, resistance_remaining: float, tired: bool) -> void:
	var key := "fish_exhausted" if tired else "fish_stamina"
	if key != _fish_label_key:
		_fish_label_key = key
		_refresh_translated_labels()
		if tired:
			Motion.reveal(_fish_icon, Motion.PANEL_SECONDS, 0.45)
	update_meters(line_tension, resistance_remaining)

func _ready() -> void:
	_ensure_nodes()
	UISkin.menu_command_text(line_tension_label, 26)
	UISkin.menu_command_text(fish_stamina_label, 26)
	UISkin.menu_command_text(_status, 22)
	UISkin.menu_command_text(_line_warning, 20)
	_threshold_marker.anchor_left = WARNING_THRESHOLD
	_threshold_marker.anchor_right = WARNING_THRESHOLD
	_refresh_translated_labels()
	hide_and_reset()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_translated_labels()

func configure_fight(
	line_tension_maximum: float,
	fish_stamina_maximum: float,
	initial_line_tension: float = 0.0,
	initial_fish_stamina: float = -1.0
) -> void:
	_ensure_nodes()
	assert(line_tension_maximum > 0.0)
	assert(fish_stamina_maximum > 0.0)
	line_tension_bar.min_value = 0.0
	line_tension_bar.max_value = line_tension_maximum
	fish_stamina_bar.min_value = 0.0
	fish_stamina_bar.max_value = fish_stamina_maximum
	fish_stamina_bar.step = 0.0
	var configured_stamina := (
		fish_stamina_maximum
		if initial_fish_stamina < 0.0
		else initial_fish_stamina
	)
	update_meters(initial_line_tension, configured_stamina)

func update_meters(line_tension: float, fish_stamina: float) -> void:
	_ensure_nodes()
	line_tension_bar.value = clampf(
		line_tension,
		line_tension_bar.min_value,
		line_tension_bar.max_value
	)
	fish_stamina_bar.value = clampf(
		fish_stamina,
		fish_stamina_bar.min_value,
		fish_stamina_bar.max_value
	)
	var threshold := WARNING_CLEAR_THRESHOLD if _high_tension else WARNING_THRESHOLD
	_high_tension = line_tension_bar.ratio >= threshold
	_refresh_status()

func show_fight() -> void:
	visible = true

func show_intro(duration: float) -> void:
	_show_intro = true
	_intro_timer.start(duration)
	_refresh_status()

func cancel_intro() -> void:
	_show_intro = false
	if _intro_timer == null:
		return
	_intro_timer.stop()
	_refresh_status()

func hide_and_reset() -> void:
	_ensure_nodes()
	visible = false
	# The encounter can reset the HUD before its @onready references are assigned.
	if _fish_icon != null:
		Motion.reset(_fish_icon)
	line_tension_bar.min_value = 0.0
	line_tension_bar.max_value = 1.0
	line_tension_bar.value = 0.0
	fish_stamina_bar.min_value = 0.0
	fish_stamina_bar.max_value = 1.0
	fish_stamina_bar.value = 0.0
	_high_tension = false
	_fish_label_key = "fish_stamina"
	cancel_intro()

func _refresh_translated_labels() -> void:
	_ensure_nodes()
	line_tension_label.text = tr("fight_hud_line")
	fish_stamina_label.text = tr("fight_hud_fish")
	_refresh_status()

func _refresh_status() -> void:
	if _status == null:
		return
	_line_warning.visible = _high_tension
	_line_warning.text = tr("fight_hud_release")
	_threshold_marker.color = Color("#ffb86b") if _high_tension else Color("#f1eee8")
	_threshold_marker.offset_left = -3.0 if _high_tension else -1.0
	_threshold_marker.offset_right = 3.0 if _high_tension else 1.0
	_fish_icon.self_modulate = UISkin.GOLD if _fish_label_key == "fish_exhausted" else Color.WHITE
	var key := ""
	if _fish_label_key == "fish_exhausted":
		key = _fish_label_key
	elif _show_intro and not _high_tension:
		key = "fight_hud_intro"
	_status.text = SharedRuntimeUI.control_tip(key) if not key.is_empty() else ""
	_status.offset_left = 244.0 if _fish_label_key == "fish_exhausted" else 19.0

func _ensure_nodes() -> void:
	if line_tension_label == null:
		line_tension_label = get_node("LineTensionLabel") as Label
	if line_tension_bar == null:
		line_tension_bar = get_node("LineTensionBar") as ProgressBar
	if fish_stamina_label == null:
		fish_stamina_label = get_node("FishStaminaLabel") as Label
	if fish_stamina_bar == null:
		fish_stamina_bar = get_node("FishStaminaBar") as ProgressBar
