class_name UISkin
extends RefCounted

const THEME: Theme = preload("res://assets/shared/ui/themes/tempo_de_pesca_v2.tres")
const CORNER_RADIUS := 6
const INK := Color("102d32")
const SAND := Color("f5ead2")
const GOLD := Color("d9b66f")
const MINT := Color("9fd8c1")
const MUTED := Color("c3d3cb")
const MENU_COMMAND_ACCENT := Color("d27955")
const MENU_COMMAND_INK := Color(0.07, 0.08, 0.09, 0.93)
const MENU_CONTROL := Color("30383c")
const MENU_MUTED := Color("c5c4bd")
const MENU_TEXT := Color("f1eee8")
const MENU_ACCENT := Color("e98a64")
const MENU_SCRIM := Color(0.07, 0.08, 0.09, 0.74)
static var _menu_theme: Theme
const MENU_PLAY_ICON := preload("res://assets/shared/ui/icons/play_v1.svg")
const MENU_BACK_ICON := preload("res://assets/shared/ui/icons/back_v1.svg")
const MENU_NEXT_ICON := preload("res://assets/shared/ui/icons/next_v1.svg")
const MENU_EXIT_ICON := preload("res://assets/shared/ui/icons/exit_v1.svg")
const MENU_COINS_ICON := preload("res://assets/shared/ui/icons/coins_v1.svg")
const MENU_LOCK_ICON := preload("res://assets/shared/ui/icons/lock_v1.svg")
const PLUG_ART := "res://assets/acts/act_2/equipment/fishing/midwater_plug_right_v1.png"
const HOOK_ART := "res://assets/acts/act_2/equipment/fishing/universal_hook_v1.png"
const BAIT_ART := {
	"minhoca": "res://assets/acts/act_1/equipment/baits/worm_bait_v1.png",
	"massa": "res://assets/acts/act_1/equipment/baits/dough_bait_v1.png",
	"camarao": "res://assets/acts/act_2/equipment/fishing/shrimp_bait_v1.svg",
	"sardinha": "res://assets/acts/act_2/equipment/fishing/sardine_bait_v1.svg",
	EquipmentRegistry.BAIT_ARTIFICIAL_ID: PLUG_ART,
	EquipmentRegistry.BAIT_COASTAL_PLUG_ID: PLUG_ART,
	EquipmentRegistry.BAIT_BOTTOM_LURE_ID: EquipmentRegistry.BOTTOM_LURE_ART,
}
static var _item_textures: Dictionary = {}

static func box(alpha: float = 1.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(INK, alpha)
	style.border_color = Color("547277", alpha * 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(CORNER_RADIUS)
	return style

static func place(control: Control, bounds: Rect2) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	control.position = bounds.position
	control.size = bounds.size

static func title(label: Label, font_size: int = 40) -> void:
	label.theme_type_variation = &"Title"
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", SAND)

static func secondary(button: Button, font_size: int = 24) -> void:
	button.theme_type_variation = &"SecondaryButton"
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size.y = 56

static func exit_confirmation(dialog: ConfirmationDialog, menu_style: bool = false) -> void:
	var base_theme := menu_theme() if menu_style else THEME
	var dialog_theme := base_theme.duplicate() as Theme
	if menu_style:
		dialog_theme.set_stylebox("panel", "AcceptDialog", paper_menu_panel())
	else:
		var panel := box(0.98)
		panel.border_color = Color(GOLD, 0.45)
		panel.content_margin_left = 24
		panel.content_margin_right = 24
		panel.content_margin_top = 18
		panel.content_margin_bottom = 18
		dialog_theme.set_stylebox("panel", "AcceptDialog", panel)
	dialog.theme = dialog_theme
	dialog.borderless = true
	dialog.transparent = true
	dialog.transparent_bg = true
	var label := dialog.get_label()
	if menu_style:
		menu_title(label, 30)
		label.add_theme_color_override("font_color", PAPER_INK)
	else:
		title(label, 32)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var confirm := dialog.get_ok_button()
	menu_icon(confirm, MENU_EXIT_ICON, 22)
	confirm.add_theme_font_size_override("font_size", 24)
	confirm.custom_minimum_size = Vector2(220, 52)
	secondary(dialog.get_cancel_button(), 24)
	if menu_style:
		for button: Button in [confirm, dialog.get_cancel_button()]:
			paper_menu_command(button)
			button.alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.add_theme_font_size_override("font_size", 24)
	menu_icon(dialog.get_cancel_button(), MENU_BACK_ICON, 22)
	dialog.get_cancel_button().custom_minimum_size = Vector2(180, 52)

static func item_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	if _item_textures.has(path):
		return _item_textures[path]
	var source: Texture2D = load(path)
	var bounds := source.get_image().get_used_rect()
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	atlas.region = bounds
	atlas.filter_clip = true
	_item_textures[path] = atlas
	return atlas

static func image(texture: Texture2D, minimum: Vector2) -> TextureRect:
	var view := TextureRect.new()
	view.texture = texture
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.custom_minimum_size = minimum
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view

static func scrim(parent: Control, color: Color = Color(0.02, 0.07, 0.08, 0.70)) -> void:
	var shade := ColorRect.new()
	shade.name = "PresentationScrim"
	shade.color = color
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shade)
	parent.move_child(shade, 0)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

static func instruction(label: Label) -> void:
	label.theme = THEME
	label.add_theme_stylebox_override("normal", box(0.48))
	label.add_theme_font_size_override("font_size", 24)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label.offset_left = -380
	label.offset_right = 380
	label.offset_top = 28
	label.offset_bottom = 112
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

static func reward_effect(parent: Node, center: Vector2, factor: float = 0.45) -> AnimatedSprite2D:
	var effect := AnimatedSprite2D.new()
	effect.name = "RewardEffect"
	effect.sprite_frames = preload("res://assets/shared/ui/animations/ui_reward_reveal_v1.tres")
	effect.position = center
	effect.scale = Vector2.ONE * factor
	effect.hide()
	parent.add_child(effect)
	effect.animation_finished.connect(effect.hide)
	return effect

static func play_reward(effect: AnimatedSprite2D) -> void:
	effect.stop()
	effect.show()
	effect.play(&"reward")

static func menu_theme() -> Theme:
	if _menu_theme != null:
		return _menu_theme
	var local_theme := THEME.duplicate() as Theme
	var panel := local_theme.get_stylebox("panel", "PanelContainer").duplicate() as StyleBoxFlat
	panel.bg_color = Color("202528")
	panel.border_color = Color("555354")
	local_theme.set_stylebox("panel", "PanelContainer", panel)
	for type: String in ["Button", "SecondaryButton", "OptionButton", "CheckButton"]:
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var style := StyleBoxFlat.new()
			style.bg_color = MENU_CONTROL
			style.content_margin_left = 16.0
			style.content_margin_right = 16.0
			style.content_margin_top = 8.0
			style.content_margin_bottom = 8.0
			style.set_corner_radius_all(CORNER_RADIUS)
			if state == "focus":
				style.draw_center = false
				style.set_border_width_all(2)
				style.border_color = MENU_ACCENT
			elif state == "disabled":
				style.bg_color = Color("252a2c")
			elif state != "normal":
				style.bg_color = Color("465053")
			local_theme.set_stylebox(state, type, style)
		for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			local_theme.set_color(state, type, MENU_TEXT)
		local_theme.set_color("font_disabled_color", type, Color("aaa9a4"))
	local_theme.set_stylebox("panel", "PopupMenu", panel)
	local_theme.set_color("font_color", "Label", MENU_TEXT)
	local_theme.set_color("font_color", "Title", MENU_TEXT)
	local_theme.set_color("font_color", "PopupMenu", MENU_TEXT)
	_menu_theme = local_theme
	return _menu_theme

static func menu_panel() -> StyleBoxFlat:
	return menu_theme().get_stylebox("panel", "PanelContainer").duplicate() as StyleBoxFlat

static func menu_title(label: Label, font_size: int = 40) -> void:
	label.theme_type_variation = &"Title"
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", MENU_TEXT)

static func menu_command(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color.TRANSPARENT
	normal.set_corner_radius_all(CORNER_RADIUS)
	normal.content_margin_left = 20.0
	normal.content_margin_right = 20.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1.0, 1.0, 1.0, 0.10)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(1.0, 1.0, 1.0, 0.17)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("disabled", normal)
	for state: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, MENU_TEXT)
	button.add_theme_font_override("font", THEME.get_font("font", "Button"))
	button.add_theme_font_size_override("font_size", 28)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT

static func menu_icon(button: Button, icon: Texture2D, width: int = 26) -> void:
	button.icon = icon
	button.expand_icon = false
	button.add_theme_constant_override("icon_max_width", width)
	button.add_theme_constant_override("h_separation", 14)

static func menu_command_text(label: Label, font_size: int, color: Color = MENU_TEXT) -> void:
	label.add_theme_font_override("font", THEME.get_font("font", "Button"))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)

static func menu_command_backdrop() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(CORNER_RADIUS)
	style.bg_color = MENU_COMMAND_INK
	style.content_margin_left = 20.0
	style.content_margin_right = 20.0
	return style


# Paper stationery palette used by the title and pause menus.
const PAPER_INK := Color("193a3a")
const PAPER_EDGE := Color("b96a4b")

static func paper_menu_panel() -> StyleBoxTexture:
	var panel := StyleBoxTexture.new()
	panel.texture = preload("res://assets/shared/ui/backgrounds/menu_paper_sheet.svg")
	panel.set_texture_margin(SIDE_LEFT, 90.0)
	panel.set_texture_margin(SIDE_TOP, 48.0)
	panel.set_texture_margin(SIDE_RIGHT, 44.0)
	panel.set_texture_margin(SIDE_BOTTOM, 34.0)
	panel.set_content_margin(SIDE_LEFT, 44.0)
	panel.set_content_margin(SIDE_TOP, 52.0)
	panel.set_content_margin(SIDE_RIGHT, 36.0)
	panel.set_content_margin(SIDE_BOTTOM, 36.0)
	return panel

static func paper_menu_command(button: Button) -> void:
	menu_command(button)
	var card := button.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	card.bg_color = Color("fff4de")
	card.set_border_width_all(1)
	card.border_color = Color("d1bfa1")
	card.shadow_color = Color(0.13, 0.19, 0.17, 0.22)
	card.shadow_size = 3
	card.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("normal", card)
	var hover := card.duplicate() as StyleBoxFlat
	hover.bg_color = Color("f1e3c1")
	button.add_theme_stylebox_override("hover", hover)
	var pressed := card.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("dbcfac")
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	var focus := card.duplicate() as StyleBoxFlat
	focus.draw_center = false
	focus.shadow_size = 0
	focus.set_border_width_all(2)
	focus.border_width_left = 6
	focus.border_color = Color("356461")
	button.add_theme_stylebox_override("focus", focus)
	var disabled := card.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("e0d7c4")
	button.add_theme_stylebox_override("disabled", disabled)
	for state: String in ["color", "hover_color", "focus_color", "pressed_color", "hover_pressed_color", "disabled_color"]:
		var ink := Color("666158") if state == "disabled_color" else PAPER_INK
		button.add_theme_color_override("font_" + state, ink)
		button.add_theme_color_override("icon_" + state, ink)
