extends Control
class_name MapSelectionPanel

signal selection_requested(map_id: String)
signal close_requested

@onready var entries_container: VBoxContainer = $CenterContainer/PanelContainer/MarginContainer/VBox/Entries
@onready var btn_back: Button = $CenterContainer/PanelContainer/MarginContainer/VBox/BtnBack
const DestinationMarker = preload("res://scripts/MapDestinationMarker.gd")
const Motion = preload("res://scripts/UIMotion.gd")
const MAP_ART: Texture2D = preload("res://assets/shared/ui/maps/salvador_litoral_norte_v3.png")
const OCEAN_MASK: Texture2D = preload("res://assets/shared/ui/maps/salvador_litoral_norte_v3_ocean_mask.png")
const OCEAN_SHADER := preload("res://shaders/map_ocean_surface.gdshader")
const OCEAN_PERIOD_SECONDS := 60.0
const MAP_POINTS := {
	"dique_do_tororo": Vector2(0.440, 0.733),
	"itacimirim": Vector2(0.880, 0.145),
	"pituacu": Vector2(0.570, 0.590),
}
const LANDMARKS := [
	{"title": "Farol da Barra", "point": Vector2(0.425, 0.795)},
	{"title": "Elevador Lacerda", "point": Vector2(0.435, 0.500)},
	{"title": "Forte São Marcelo", "point": Vector2(0.375, 0.595)},
]
const COASTAL_LOCALITIES := [
	{"title": "Vilas do Atlântico", "point": Vector2(0.675, 0.455)},
	{"title": "Jauá", "point": Vector2(0.715, 0.390)},
	{"title": "Arembepe", "point": Vector2(0.755, 0.325)},
	{"title": "Barra do Jacuípe", "point": Vector2(0.805, 0.245)},
	{"title": "Guarajuba", "point": Vector2(0.845, 0.200)},
]
var _map_canvas: Control
var _map_image: TextureRect
var _ocean_material: ShaderMaterial
var _ocean_cycle := 0.0
var _map_markers: Dictionary = {}
var _map_title: Label
var _landmark_nodes: Array[Control] = []
var _locality_nodes: Array[Control] = []
var _compass: Control
var _ocean_label: Label

var _entry_buttons: Array[Button] = []
var _selectable_map_ids: Dictionary = {}
var _pause_menu_context: bool = false

const PRESENTATION_LOCKED: String = "locked"
const PRESENTATION_UNLOCKED_NOT_IMPLEMENTED: String = "unlocked_not_implemented"
const PRESENTATION_AVAILABLE: String = "available"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UISkin.menu_theme()
	# Fill the viewport consistently even where the map art leaves a margin.
	UISkin.scrim(self, Color(UISkin.MENU_COMMAND_INK, 1.0))
	var title := $CenterContainer/PanelContainer/MarginContainer/VBox/Title as Label
	title.text = tr("ui_select_map")
	UISkin.menu_title(title, 40)
	btn_back.text = tr("back")
	btn_back.pressed.connect(_on_back_pressed)
	_build_map_presentation()

func _build_map_presentation() -> void:
	$CenterContainer.hide()
	_map_canvas = Control.new()
	_map_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_map_canvas)
	_map_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_image = TextureRect.new()
	_map_image.texture = MAP_ART
	_map_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_image.stretch_mode = TextureRect.STRETCH_SCALE
	_map_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.add_child(_map_image)
	Motion.load_preferences()
	set_process(not Motion.reduced)
	if not Motion.reduced:
		_ocean_material = ShaderMaterial.new()
		_ocean_material.shader = OCEAN_SHADER
		_ocean_material.set_shader_parameter("ocean_mask", OCEAN_MASK)
		_map_image.material = _ocean_material
	_ocean_label = Label.new()
	_ocean_label.name = "AtlanticOceanLabel"
	_ocean_label.text = "Atlantic Ocean" if TranslationServer.get_locale().begins_with("en") else "Oceano Atlântico"
	UISkin.menu_command_text(_ocean_label, 34, UISkin.MENU_MUTED)
	_ocean_label.add_theme_color_override("font_outline_color", UISkin.MENU_COMMAND_INK)
	_ocean_label.add_theme_constant_override("outline_size", 2)
	_ocean_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ocean_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ocean_label.modulate.a = 0.6
	_ocean_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.add_child(_ocean_label)
	_compass = Control.new()
	_compass.name = "CompassRose"
	_compass.set_script(preload("res://scripts/MapCompass.gd"))
	_map_canvas.add_child(_compass)
	for locality: Dictionary in COASTAL_LOCALITIES:
		var marker := Control.new()
		marker.set_script(preload("res://scripts/MapCoastalLocality.gd"))
		marker.call("configure", locality.title)
		_map_canvas.add_child(marker)
		_locality_nodes.append(marker)
	for landmark: Dictionary in LANDMARKS:
		var decoration := Control.new()
		decoration.set_script(preload("res://scripts/MapCoastalLocality.gd"))
		decoration.call("configure", landmark.title, landmark.title != "Farol da Barra")
		_map_canvas.add_child(decoration)
		_landmark_nodes.append(decoration)
	_map_title = Label.new()
	_map_title.text = tr("ui_select_map")
	UISkin.menu_command_text(_map_title, 36)
	_map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_map_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var title_backdrop := UISkin.menu_command_backdrop()
	title_backdrop.bg_color.a = 0.70
	_map_title.add_theme_stylebox_override("normal", title_backdrop)
	_map_canvas.add_child(_map_title)
	btn_back.reparent(_map_canvas)
	UISkin.paper_menu_command(btn_back)
	UISkin.menu_icon(btn_back, UISkin.MENU_BACK_ICON)
	btn_back.add_theme_font_size_override("font_size", 28)
	btn_back.custom_minimum_size = Vector2(220, 56)
	resized.connect(_layout_map)
	_layout_map()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_ocean_cycle = fposmod(_ocean_cycle + delta / OCEAN_PERIOD_SECONDS, 1.0)
	_ocean_material.set_shader_parameter("ocean_cycle", _ocean_cycle)

func _layout_map() -> void:
	if _map_image == null:
		return
	var available := size
	var art_size := Vector2(MAP_ART.get_size())
	var scale_factor := minf(available.x / art_size.x, available.y / art_size.y)
	var display_size := art_size * scale_factor
	var origin := (available - display_size) * 0.5
	_map_image.position = origin
	_map_image.size = display_size
	_ocean_label.position = origin + display_size * Vector2(0.75, 0.69) - Vector2(220, 30) * scale_factor
	_ocean_label.size = Vector2(440, 60)
	_ocean_label.scale = Vector2.ONE * scale_factor
	_compass.position = origin + display_size - Vector2(215, 215) * scale_factor
	_compass.scale = Vector2.ONE * scale_factor
	for i in range(_locality_nodes.size()):
		var point: Vector2 = COASTAL_LOCALITIES[i].point
		_locality_nodes[i].position = origin + display_size * point
		_locality_nodes[i].scale = Vector2.ONE * scale_factor
	for i in range(_landmark_nodes.size()):
		var point: Vector2 = LANDMARKS[i].point
		_landmark_nodes[i].position = origin + display_size * point
		_landmark_nodes[i].scale = Vector2.ONE * scale_factor
	_map_title.position = origin + Vector2(32, 24) * scale_factor
	_map_title.size = Vector2(380, 58) * scale_factor
	btn_back.position = origin + Vector2(32, art_size.y - 90) * scale_factor
	btn_back.scale = Vector2.ONE * scale_factor
	btn_back.size = Vector2(220, 56)
	for map_id: String in _map_markers:
		var marker: Button = _map_markers[map_id]
		var point: Vector2 = MAP_POINTS[map_id]
		marker.position = origin + display_size * point - Vector2(38, 38) * scale_factor
		marker.scale = Vector2.ONE * scale_factor
		marker.size = Vector2(76, 76)

func configure_for_pause_menu(enabled: bool) -> void:
	_pause_menu_context = enabled

func populate() -> void:
	for button: Button in _entry_buttons:
		button.queue_free()
	_entry_buttons.clear()
	_selectable_map_ids.clear()
	_map_markers.clear()
	for entry: Dictionary in MapRegistry.get_all_map_entries():
		_add_map_entry(entry)
	_layout_map()
	_set_marker_focus_neighbors()
	_grab_initial_focus()

func _set_marker_focus_neighbors() -> void:
	var selectable: Array[Button] = []
	for button: Button in _entry_buttons:
		if not button.disabled:
			selectable.append(button)
	for index in range(selectable.size()):
		var button := selectable[index]
		var previous := selectable[posmod(index - 1, selectable.size())]
		var next := selectable[(index + 1) % selectable.size()]
		button.focus_neighbor_left = button.get_path_to(previous)
		button.focus_neighbor_top = button.get_path_to(previous)
		button.focus_neighbor_right = button.get_path_to(next)
		button.focus_neighbor_bottom = button.get_path_to(btn_back)
	btn_back.focus_neighbor_top = btn_back.get_path_to(selectable[-1]) if not selectable.is_empty() else NodePath()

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
		(button as DestinationMarker).refresh_highlight()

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
	var selectable: bool = not is_current_map and presentation in [PRESENTATION_AVAILABLE, "completed"]
	var button := DestinationMarker.new()
	button.custom_minimum_size = Vector2.ZERO
	# Keep the destination badge tied to progression in both entry points.
	# The pause context changes the label and routing, not the badge artwork.
	button.configure(display_name, "%s · %s" % [act_label, state], presentation)
	button.disabled = not selectable
	button.set_meta("selectable", selectable)
	button.pressed.connect(_on_map_pressed.bind(map_id))
	_map_canvas.add_child(button)
	_map_markers[map_id] = button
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
