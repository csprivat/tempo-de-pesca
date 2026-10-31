class_name UISkin
extends RefCounted

const THEME: Theme = preload("res://assets/shared/ui/themes/tempo_de_pesca_v2.tres")
const INK := Color("102d32")
const SAND := Color("f5ead2")
const GOLD := Color("d9b66f")
const MINT := Color("9fd8c1")
const MUTED := Color("c3d3cb")
const BAIT_ART := {
	"minhoca": "res://assets/acts/act_1/equipment/baits/worm_bait_v1.png",
	"massa": "res://assets/acts/act_1/equipment/baits/dough_bait_v1.png",
	"artificial": "res://assets/acts/act_2/equipment/fishing/midwater_plug_right_v1.png",
}
static var _item_textures: Dictionary = {}

static func box(alpha: float = 1.0, radius: int = 16) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(INK, alpha)
	style.border_color = Color("547277", alpha * 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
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

static func exit_confirmation(dialog: ConfirmationDialog) -> void:
	var dialog_theme := THEME.duplicate() as Theme
	var panel := box(0.98, 20)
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
	title(label, 32)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var confirm := dialog.get_ok_button()
	confirm.add_theme_font_size_override("font_size", 24)
	confirm.custom_minimum_size = Vector2(220, 52)
	secondary(dialog.get_cancel_button(), 24)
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

static func scrim(parent: Control) -> void:
	var shade := ColorRect.new()
	shade.name = "PresentationScrim"
	shade.color = Color(0.02, 0.07, 0.08, 0.70)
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
