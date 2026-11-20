class_name FishingFightHUD
extends Control

var line_tension_label: Label
var line_tension_bar: ProgressBar
var fish_stamina_label: Label
var fish_stamina_bar: ProgressBar
var _fish_label_key := "fish_stamina"

func update_resistance(line_tension: float, resistance_remaining: float, tired: bool) -> void:
	var key := "fish_exhausted" if tired else "fish_stamina"
	if key != _fish_label_key:
		_fish_label_key = key
		_refresh_translated_labels()
	update_meters(line_tension, resistance_remaining)

func _ready() -> void:
	_ensure_nodes()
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

func show_fight() -> void:
	visible = true

func hide_and_reset() -> void:
	_ensure_nodes()
	visible = false
	line_tension_bar.min_value = 0.0
	line_tension_bar.max_value = 1.0
	line_tension_bar.value = 0.0
	fish_stamina_bar.min_value = 0.0
	fish_stamina_bar.max_value = 1.0
	fish_stamina_bar.value = 0.0

func _refresh_translated_labels() -> void:
	_ensure_nodes()
	line_tension_label.text = tr("line_tension")
	fish_stamina_label.text = tr(_fish_label_key)

func _ensure_nodes() -> void:
	if line_tension_label == null:
		line_tension_label = get_node("LineTensionLabel") as Label
	if line_tension_bar == null:
		line_tension_bar = get_node("LineTensionBar") as ProgressBar
	if fish_stamina_label == null:
		fish_stamina_label = get_node("FishStaminaLabel") as Label
	if fish_stamina_bar == null:
		fish_stamina_bar = get_node("FishStaminaBar") as ProgressBar
