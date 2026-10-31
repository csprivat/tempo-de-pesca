extends Control
class_name EquipmentPanel

signal rod_selection_requested(rod_id: String)
signal bait_selection_requested(bait_id: String)
signal close_requested

@onready var title_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBox/Title
@onready var rods_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBox/RodsLabel
@onready var baits_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBox/BaitsLabel
@onready var rods_container: Container = $CenterContainer/PanelContainer/MarginContainer/VBox/Rods
@onready var baits_container: Container = $CenterContainer/PanelContainer/MarginContainer/VBox/Baits
@onready var back_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBox/BackButton

var _entry_buttons: Array[Button] = []
var _selectable_entries: Dictionary = {}
var _summary_rod: Label
var _summary_bait: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	title_label.text = tr("equipment")
	rods_label.text = tr("equipment_rods")
	baits_label.text = tr("equipment_baits")
	back_button.text = tr("back")
	back_button.pressed.connect(_on_back_pressed)
	_build_visual_identity()

func populate() -> void:
	_clear_entries(rods_container)
	_clear_entries(baits_container)
	_entry_buttons.clear()
	_selectable_entries.clear()
	for entry: Dictionary in EquipmentRegistry.get_all_rods():
		_add_rod_entry(entry)
	for entry: Dictionary in EquipmentRegistry.get_all_baits():
		_add_bait_entry(entry)
	_refresh_summary()
	_grab_initial_focus()

func _grab_initial_focus() -> void:
	for button: Button in _entry_buttons:
		if not button.disabled:
			button.grab_focus()
			return
	back_button.grab_focus()

func set_interaction_enabled(enabled: bool) -> void:
	back_button.disabled = not enabled
	for button: Button in _entry_buttons:
		button.disabled = not enabled or not bool(button.get_meta("selectable", false))

func _clear_entries(container: Container) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _add_rod_entry(entry: Dictionary) -> void:
	var rod_id: String = entry.get("id", "")
	var display_name: String = entry.get("display_name", "")
	var owned: bool = GameState.has_rod(rod_id)
	var equipped: bool = owned and GameState.equipped_rod_id == rod_id
	var selectable: bool = owned and not equipped
	var state_key: String = "equipped" if equipped else "equipment_available" if owned else "equipment_unavailable"
	_add_entry(rods_container, "rod", rod_id, display_name, state_key, selectable)

func _add_bait_entry(entry: Dictionary) -> void:
	var bait_id: String = entry.get("id", "")
	var display_name: String = entry.get("display_name", "")
	var owned: bool = GameState.has_bait(bait_id)
	var equipped: bool = owned and GameState.current_bait == bait_id
	var selectable: bool = owned and not equipped
	var state_key: String = "equipped" if equipped else "equipment_available" if owned else "equipment_unavailable"
	_add_entry(baits_container, "bait", bait_id, display_name, state_key, selectable)

func _add_entry(container: Container, entry_type: String, entry_id: String, display_name: String, state_key: String, selectable: bool) -> void:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UISkin.secondary(button)
	button.custom_minimum_size = Vector2(260 if entry_type == "rod" else 160, 240)
	var display := display_name
	if entry_type == "bait":
		display = tr("bait_" + entry_id)
	button.text = tr(state_key) if display.is_empty() else "%s\n%s" % [display, tr(state_key)]
	button.tooltip_text = button.text
	if entry_type == "rod":
		button.tooltip_text += "\n" + tr("ui_rod_level_%d" % int(EquipmentRegistry.get_rod_entry(entry_id).get("level", 1)))
	button.clip_text = true
	# Keep the button's semantic text while drawing a card with a separate image.
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(key, Color.TRANSPARENT)
	var content := VBoxContainer.new()
	button.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 16
	content.offset_right = -16
	content.offset_top = 16
	content.offset_bottom = -16
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_path: String = UISkin.BAIT_ART.get(entry_id, "") if entry_type == "bait" else String(EquipmentRegistry.get_rod_entry(entry_id).get("visual_path", ""))
	var texture := UISkin.item_texture(art_path)
	if texture == null:
		texture = preload("res://assets/shared/ui/icons/lock_v1.svg")
	var picture := UISkin.image(texture, Vector2(0, 80 if entry_type == "rod" else 100))
	if art_path.is_empty():
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	content.add_child(picture)
	var name_label := Label.new()
	name_label.text = display if not display.is_empty() else tr("ui_undiscovered_rod")
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UISkin.title(name_label, 24)
	content.add_child(name_label)
	var state := Label.new()
	state.text = tr(state_key)
	state.add_theme_font_size_override("font_size", 18)
	state.add_theme_color_override("font_color", UISkin.MINT if state_key == "equipped" else UISkin.MUTED)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(state)
	if entry_type == "rod":
		var stats := Label.new()
		stats.text = tr("ui_rod_strength") % [40, 65, 100][int(EquipmentRegistry.get_rod_entry(entry_id).get("level", 1)) - 1]
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.add_theme_font_size_override("font_size", 18)
		stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(stats)
	button.disabled = not selectable
	button.set_meta("selectable", selectable)
	button.pressed.connect(_on_entry_pressed.bind(entry_type, entry_id))
	container.add_child(button)
	_entry_buttons.append(button)
	if selectable:
		_selectable_entries[_entry_key(entry_type, entry_id)] = true

func _build_visual_identity() -> void:
	theme = UISkin.THEME
	UISkin.scrim(self)
	var panel := $CenterContainer/PanelContainer as PanelContainer
	panel.custom_minimum_size = Vector2(1696, 880)
	var body := $CenterContainer/PanelContainer/MarginContainer/VBox as VBoxContainer
	var header := HBoxContainer.new()
	body.add_child(header)
	body.move_child(header, 0)
	title_label.reparent(header)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UISkin.title(title_label, 48)
	back_button.reparent(header)
	UISkin.secondary(back_button)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 40)
	body.add_child(columns)
	var catalog := VBoxContainer.new()
	catalog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(catalog)
	for item: Control in [rods_label, rods_container, baits_label, baits_container]:
		item.reparent(catalog)
	rods_label.add_theme_color_override("font_color", UISkin.GOLD)
	baits_label.add_theme_color_override("font_color", UISkin.GOLD)
	var summary := PanelContainer.new()
	summary.custom_minimum_size.x = 500
	columns.add_child(summary)
	var details := VBoxContainer.new()
	summary.add_child(details)
	var heading := Label.new()
	heading.text = tr("ui_your_setup")
	UISkin.title(heading, 36)
	details.add_child(heading)
	_summary_rod = Label.new()
	_summary_bait = Label.new()
	details.add_child(_summary_rod)
	details.add_child(_summary_bait)
	var filler := Control.new()
	filler.size_flags_vertical = Control.SIZE_EXPAND_FILL
	filler.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(filler)
	var done := Button.new()
	done.text = tr("ui_keep_setup")
	done.pressed.connect(_on_back_pressed)
	done.custom_minimum_size.y = 64
	details.add_child(done)

func _refresh_summary() -> void:
	var rod: Dictionary = EquipmentRegistry.get_rod_entry(GameState.equipped_rod_id)
	_summary_rod.text = String(rod.get("display_name", ""))
	if _summary_rod.text.is_empty():
		_summary_rod.text = tr("equipment_rods")
	_summary_bait.text = tr("bait_" + GameState.current_bait)

func _on_entry_pressed(entry_type: String, entry_id: String) -> void:
	if not _selectable_entries.has(_entry_key(entry_type, entry_id)):
		return
	if entry_type == "rod":
		rod_selection_requested.emit(entry_id)
	elif entry_type == "bait":
		bait_selection_requested.emit(entry_id)

func _on_back_pressed() -> void:
	close_requested.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_requested.emit()
		get_viewport().set_input_as_handled()

func _entry_key(entry_type: String, entry_id: String) -> String:
	return "%s:%s" % [entry_type, entry_id]
