extends Control
class_name MapSelectionPanel

signal selection_requested(map_id: String)
signal close_requested

@onready var entries_container: VBoxContainer = $CenterContainer/PanelContainer/MarginContainer/VBox/Entries
@onready var btn_back: Button = $CenterContainer/PanelContainer/MarginContainer/VBox/BtnBack

var _entry_buttons: Array[Button] = []
var _selectable_map_ids: Dictionary = {}
var _pause_menu_context: bool = false

const PRESENTATION_LOCKED: String = "locked"
const PRESENTATION_UNLOCKED_NOT_IMPLEMENTED: String = "unlocked_not_implemented"
const PRESENTATION_AVAILABLE: String = "available"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UISkin.THEME
	UISkin.scrim(self)
	var title := $CenterContainer/PanelContainer/MarginContainer/VBox/Title as Label
	title.text = tr("ui_select_map")
	UISkin.title(title, 40)
	btn_back.text = tr("back")
	UISkin.secondary(btn_back)
	btn_back.pressed.connect(_on_back_pressed)

func configure_for_pause_menu(enabled: bool) -> void:
	_pause_menu_context = enabled

func populate() -> void:
	for child: Node in entries_container.get_children():
		entries_container.remove_child(child)
		child.queue_free()
	_entry_buttons.clear()
	_selectable_map_ids.clear()
	for entry: Dictionary in MapRegistry.get_all_map_entries():
		_add_map_entry(entry)
	_grab_initial_focus()

func _grab_initial_focus() -> void:
	for button: Button in _entry_buttons:
		if not button.disabled:
			button.grab_focus()
			return
	btn_back.grab_focus()

func set_interaction_enabled(enabled: bool) -> void:
	btn_back.disabled = not enabled
	for button: Button in _entry_buttons:
		button.disabled = not enabled or button.get_meta("selectable", false) == false

func _add_map_entry(entry: Dictionary) -> void:
	var map_id: String = entry.get("map_id", "")
	var display_name: String = entry.get("display_name", map_id)
	var act_label: String = entry.get("act_label", "")
	if TranslationServer.get_locale().begins_with("en"):
		act_label = act_label.replace("ATO", "ACT")
	var act_id: String = entry.get("act_id", "")
	var is_current_map: bool = _pause_menu_context and map_id == GameState.current_map_id
	var presentation: String = _get_presentation_state(map_id, act_id)
	var state: String = tr("ui_current_map") if is_current_map else _get_presentation_text(presentation)
	var selectable: bool = not is_current_map and presentation == PRESENTATION_AVAILABLE
	var button := Button.new()
	UISkin.secondary(button)
	button.custom_minimum_size = Vector2(360, 58)
	button.text = "%s\n%s — %s" % [display_name, act_label, state]
	button.tooltip_text = state
	button.disabled = not selectable
	button.set_meta("selectable", selectable)
	button.pressed.connect(_on_map_pressed.bind(map_id))
	entries_container.add_child(button)
	_entry_buttons.append(button)
	if selectable:
		_selectable_map_ids[map_id] = true

func _get_presentation_state(map_id: String, act_id: String) -> String:
	# Progression remains authoritative in GameState; scene routing only determines
	# whether an already-unlocked map can be entered.
	if not GameState.is_map_available(map_id):
		return PRESENTATION_LOCKED
	if not MapRegistry.has_routable_scene(map_id):
		return PRESENTATION_UNLOCKED_NOT_IMPLEMENTED
	if act_id in GameState.completed_act_ids:
		return "completed"
	return PRESENTATION_AVAILABLE

func _get_presentation_text(presentation: String) -> String:
	match presentation:
		PRESENTATION_LOCKED:
			return tr("map_locked")
		PRESENTATION_UNLOCKED_NOT_IMPLEMENTED:
			return tr("map_in_development")
		"completed":
			return tr("map_completed")
		_:
			return tr("map_available")

func _on_map_pressed(map_id: String) -> void:
	if not _selectable_map_ids.has(map_id):
		return
	AudioManager.play_ui_click()
	selection_requested.emit(map_id)

func _on_back_pressed() -> void:
	AudioManager.play_ui_click()
	close_requested.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()
