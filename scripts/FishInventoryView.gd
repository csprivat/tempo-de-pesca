extends Control

signal closed

const FISH_ICON = preload("res://assets/shared/ui/icons/fish_v1.svg")

var _english := TranslationServer.get_locale().begins_with("en")
var _list: VBoxContainer
var _details: VBoxContainer
var _portrait: TextureRect
var _species_name: Label
var _summary: Label
var _locations: Label
var _weights: Label
var _back: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UISkin.menu_theme()
	UISkin.scrim(self, Color(0.07, 0.13, 0.12, 0.48))

	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1120, 740)
	panel.add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)
	var title := Label.new()
	title.text = "Fish Collection" if _english else "Inventário de Peixes"
	UISkin.menu_title(title, 42)
	title.add_theme_color_override("font_color", UISkin.PAPER_INK)
	layout.add_child(title)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 30)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(columns)
	var details_panel := PanelContainer.new()
	details_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_panel.add_theme_stylebox_override("panel", _photo_mount())
	columns.add_child(details_panel)
	var details_margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		details_margin.add_theme_constant_override("margin_" + side, 24)
	details_panel.add_child(details_margin)
	_details = VBoxContainer.new()
	_details.add_theme_constant_override("separation", 12)
	details_margin.add_child(_details)
	_portrait = UISkin.image(null, Vector2(0, 220))
	var photo := PanelContainer.new()
	var photo_style := _photo_mount()
	photo_style.bg_color = Color("ece4cd")
	photo.add_theme_stylebox_override("panel", photo_style)
	_details.add_child(photo)
	photo.add_child(_portrait)
	_species_name = Label.new()
	UISkin.menu_title(_species_name, 36)
	_species_name.add_theme_color_override("font_color", UISkin.PAPER_INK)
	_details.add_child(_species_name)
	_summary = _add_detail_label(26, UISkin.PAPER_INK)
	_locations = _add_detail_label(24, Color("425d53"))
	_weights = _add_detail_label(24, UISkin.PAPER_INK)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 530)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	columns.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_list)

	_back = Button.new()
	_refresh_back_prompt()
	_back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_back.custom_minimum_size = Vector2(230, 52)
	UISkin.paper_menu_command(_back)
	UISkin.menu_icon(_back, UISkin.MENU_BACK_ICON)
	_back.pressed.connect(func() -> void: closed.emit())
	layout.add_child(_back)

func populate(catches: Dictionary, preferred_id: String = "") -> void:
	var ids := catches.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var first_a: int = catches[a].get("first_catch_id", 0)
		var first_b: int = catches[b].get("first_catch_id", 0)
		if first_a != first_b:
			return first_a < first_b
		return _name_for(FishData.get_species(a), a).nocasecmp_to(_name_for(FishData.get_species(b), b)) < 0
	)
	var group := ButtonGroup.new()
	var buttons: Array[Button] = []
	var preferred: Button
	for id: String in ids:
		var species := FishData.get_species(id)
		if species.is_empty():
			continue
		var button := Button.new()
		button.text = _name_for(species, id)
		button.custom_minimum_size.y = 156
		button.toggle_mode = true
		button.button_group = group
		UISkin.paper_menu_command(button)
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.icon = _species_photo(species)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 150)
		button.add_theme_font_size_override("font_size", 24)
		for state: String in ["icon_normal_color", "icon_hover_color", "icon_focus_color", "icon_pressed_color", "icon_hover_pressed_color"]:
			button.add_theme_color_override(state, Color.WHITE)
		var catch_data: Dictionary = catches[id]
		button.focus_entered.connect(_select.bind(button, species, catch_data))
		button.pressed.connect(_select.bind(button, species, catch_data))
		_list.add_child(button)
		buttons.append(button)
		if id == preferred_id:
			preferred = button

	if buttons.is_empty():
		_portrait.texture = FISH_ICON
		_portrait.custom_minimum_size.y = 64
		_portrait.custom_minimum_size.x = 64
		_portrait.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_summary.text = "Catch a fish to add it to your collection." if _english else "Capture um peixe para adicioná-lo ao inventário."
		_back.grab_focus()
		return

	for index in range(buttons.size()):
		var previous := _back if index == 0 else buttons[index - 1]
		var next := _back if index == buttons.size() - 1 else buttons[index + 1]
		buttons[index].focus_neighbor_top = buttons[index].get_path_to(previous)
		buttons[index].focus_neighbor_bottom = buttons[index].get_path_to(next)
	_back.focus_neighbor_top = _back.get_path_to(buttons.back())
	_back.focus_neighbor_bottom = _back.get_path_to(buttons.front())
	if preferred == null:
		preferred = buttons.front()
	preferred.grab_focus()

func _process(_delta: float) -> void:
	_refresh_back_prompt()

func _refresh_back_prompt() -> void:
	var text := SharedRuntimeUI.action_prompt(tr("close"), false)
	if _back.text != text:
		_back.text = text

func _select(button: Button, species: Dictionary, catch_data: Dictionary) -> void:
	button.set_pressed_no_signal(true)
	_species_name.text = button.text
	_summary.text = species.get("description_en" if _english else "description_pt", "")
	_portrait.texture = button.icon
	var locations: Array = catch_data.get("map_ids", [])
	var names: PackedStringArray = []
	for map_id: String in MapRegistry.MAP_DISPLAY_ORDER:
		if locations.has(map_id):
			names.append(MapRegistry.get_map_metadata(map_id)["display_name"])
	if names.is_empty():
		_locations.text = "Location not recorded" if _english else "Local não registrado"
	else:
		_locations.text = ("Caught at\n" if _english else "Locais de captura\n") + ", ".join(names)

	var smallest := _format_weight(catch_data.get("smallest_weight", 0.0))
	var biggest := _format_weight(catch_data.get("biggest_weight", 0.0))
	var labels := "Lightest recorded  %s\nHeaviest  %s" if _english else "Menor peso registrado  %s\nMaior peso  %s"
	_weights.text = labels % [smallest, biggest]

func _format_weight(weight: float) -> String:
	if weight <= 0.0:
		return "Not recorded" if _english else "Não registrado"
	var amount := "%.2f" % weight
	return (amount if _english else amount.replace(".", ",")) + " kg"

func _name_for(species: Dictionary, id: String) -> String:
	return species.get("name_en" if _english else "name_pt", id)

func _add_detail_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	UISkin.menu_command_text(label, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.add_child(label)
	return label


func _species_photo(species: Dictionary) -> Texture2D:
	var frames := load(String(species["sprite"])) as SpriteFrames
	if frames != null and frames.has_animation(&"swim") and frames.get_frame_count(&"swim") > 0:
		return frames.get_frame_texture(&"swim", 0)
	return FISH_ICON

func _photo_mount() -> StyleBoxFlat:
	var mount := StyleBoxFlat.new()
	mount.bg_color = Color("fff4de")
	mount.set_corner_radius_all(6)
	mount.set_border_width_all(1)
	mount.border_color = Color("d1bfa1")
	mount.shadow_color = Color(0.13, 0.19, 0.17, 0.18)
	mount.shadow_size = 4
	mount.shadow_offset = Vector2(0, 3)
	return mount
