class_name GersonShopView
extends Control

const Motion = preload("res://scripts/UIMotion.gd")

const ART_ROOT := "res://assets/shared/ui/shop_gerson/"
const BACKGROUND := ART_ROOT + "gerson_shop_background_v1.png"
const GERSON := ART_ROOT + "gerson_shop_idle_v1.png"
const DESIGN_SIZE := Vector2(1920, 1080)
const ART_GRADE := preload("res://shaders/gerson_shop_art.gdshader")
const ITEMS_PER_PAGE := 3
const SELL_TAB := 2
const GERSON_IDLE_SECONDS := 8.0
const GREETING_COUNT := 8
const GREETING_SECONDS := 7.0

var canvas: Control
var pages: Array[Control] = []
var tabs: Array[Button] = []
var active_tab := 0
var scroll: ScrollContainer
var pager: HBoxContainer
var previous_page: Button
var next_page: Button
var page_number: Label
var active_page := 0
var _gerson_material: ShaderMaterial
var _gerson_idle_time := 0.0
var _greeting_caption: PanelContainer
var _greeting: Label
var _greeting_reply: Label
var _greeting_lifetime: Tween
var _greeting_rng := RandomNumberGenerator.new()
var _last_greeting := -1

static func art_available() -> bool:
	return ResourceLoader.exists(BACKGROUND) and ResourceLoader.exists(GERSON)

func build(ui: SharedRuntimeUI) -> void:
	set_process(false)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas = Control.new()
	add_child(canvas)
	canvas.size = DESIGN_SIZE
	var has_art := art_available()
	if has_art:
		_add_shop_art()
	_add_greeting_caption(has_art)
	var panel := PanelContainer.new()
	panel.theme = _shop_theme()
	canvas.add_child(panel)
	var panel_x := 865.0 if has_art else (DESIGN_SIZE.x - 1023.0) * 0.5
	UISkin.place(panel, Rect2(panel_x, 32, 1023, 1016))
	var paper := UISkin.paper_menu_panel()
	paper.content_margin_top = 44
	paper.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", paper)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 9)
	panel.add_child(body)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	body.add_child(header)
	ui.shop_title_label.reparent(header)
	ui.shop_title_label.text = tr("ui_gerson_shop")
	UISkin.menu_title(ui.shop_title_label, 42)
	ui.shop_title_label.add_theme_color_override("font_color", UISkin.PAPER_INK)
	ui.shop_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ui.shop_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.shop_balance_label.reparent(header)
	ui.shop_balance_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ui.close_shop_button.reparent(header)
	UISkin.paper_menu_command(ui.close_shop_button)
	UISkin.menu_icon(ui.close_shop_button, UISkin.MENU_BACK_ICON, 22)
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 12)
	body.add_child(tab_row)
	var tab_icons: Array[Texture2D] = [
		preload("res://assets/shared/ui/icons/hook_v1.svg"),
		preload("res://assets/shared/ui/icons/rod_v1.svg"),
		UISkin.MENU_COINS_ICON,
	]
	for key: String in ["equipment_baits", "equipment_rods", "ui_shop_sell_tab"]:
		var button := Button.new()
		button.text = tr(key)
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UISkin.paper_menu_command(button)
		UISkin.menu_icon(button, tab_icons[tabs.size()], 22)
		button.custom_minimum_size.y = 56
		var selected := button.get_theme_stylebox("pressed").duplicate() as StyleBoxFlat
		selected.bg_color = Color("ded0af")
		selected.border_color = UISkin.PAPER_EDGE
		selected.border_width_bottom = 4
		button.add_theme_stylebox_override("pressed", selected)
		button.add_theme_stylebox_override("hover_pressed", selected)
		button.pressed.connect(select_tab.bind(tabs.size()))
		tab_row.add_child(button)
		tabs.append(button)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var page_root := VBoxContainer.new()
	page_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page_root)
	for index in range(3):
		var page := VBoxContainer.new()
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override("separation", 12)
		page_root.add_child(page)
		pages.append(page)
	for bait: Dictionary in EquipmentRegistry.get_all_baits():
		var bait_id := String(bait.id)
		var content := _card(pages[0], 166)
		var image_slot := CenterContainer.new()
		image_slot.custom_minimum_size.x = 180
		image_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(image_slot)
		var art_path: String = UISkin.BAIT_ART.get(bait_id, "")
		var art_size := Vector2(160, 108) if art_path != UISkin.HOOK_ART else Vector2(80, 72)
		var image := UISkin.image(UISkin.item_texture(art_path), art_size)
		image.material = _art_grade(0.90, 0.96, 0.93, 0.018)
		image.self_modulate = EquipmentRegistry.get_bait_tint(bait_id)
		image_slot.add_child(image)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		content.add_child(details)
		_item_title(details, tr("bait_" + bait_id))
		var description_key := "ui_shop_bait_" + bait_id
		var description := tr(description_key)
		if description != description_key:
			_add_label(details, description, 22)
		var button := ui.create_bait_button(bait_id)
		button.custom_minimum_size.y = 50
		button.size_flags_horizontal = Control.SIZE_SHRINK_END
		_add_equipment_action(button, details)
	var rod_grade := _art_grade(0.99, 0.96, 0.94, 0.04)
	for rod: Dictionary in EquipmentRegistry.get_all_rods():
		var row := _card(pages[1], 166)
		var rod_image := UISkin.image(UISkin.item_texture(rod.visual_path), Vector2(330, 76))
		rod_image.material = rod_grade
		row.add_child(rod_image)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(details)
		_item_title(details, String(rod.display_name))
		_add_label(details, tr("ui_rod_level_%d" % int(rod.level)), 22)
		var button := Button.new()
		button.name = String(rod.id)
		button.custom_minimum_size.y = 50
		button.size_flags_horizontal = Control.SIZE_SHRINK_END
		button.pressed.connect(ui._on_rod_button_pressed.bind(String(rod.id)))
		_add_equipment_action(button, details)
		ui._rod_buttons[String(rod.id)] = button
	for item: Control in [ui.inventory_header_label, ui.inventory_list, ui.inventory_value_label, ui.sell_all_button]:
		item.reparent(pages[2])
	ui.inventory_list.custom_minimum_size.y = 400
	ui.inventory_list.scroll_active = true
	ui.inventory_value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.sell_all_button.custom_minimum_size.y = 60
	UISkin.paper_menu_command(ui.sell_all_button)
	UISkin.menu_icon(ui.sell_all_button, tab_icons[2], 22)
	ui.sell_all_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	pager = HBoxContainer.new()
	pager.alignment = BoxContainer.ALIGNMENT_CENTER
	pager.add_theme_constant_override("separation", 20)
	body.add_child(pager)
	previous_page = Button.new()
	previous_page.text = tr("ui_shop_page_previous")
	previous_page.custom_minimum_size.y = 48
	UISkin.paper_menu_command(previous_page)
	UISkin.menu_icon(previous_page, UISkin.MENU_BACK_ICON, 20)
	previous_page.pressed.connect(_turn_page.bind(-1))
	pager.add_child(previous_page)
	page_number = _add_label(pager, "", 22)
	page_number.autowrap_mode = TextServer.AUTOWRAP_OFF
	page_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	next_page = Button.new()
	next_page.text = tr("ui_shop_page_next")
	next_page.custom_minimum_size.y = 48
	UISkin.paper_menu_command(next_page)
	UISkin.menu_icon(next_page, UISkin.MENU_NEXT_ICON, 20)
	next_page.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	next_page.pressed.connect(_turn_page.bind(1))
	pager.add_child(next_page)
	ui.shop_feedback_label.reparent(body)
	ui.shop_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.shop_feedback_label.custom_minimum_size.y = 52
	# Reserve message space so feedback cannot shift the catalog or footer.
	ui.shop_feedback_label.show()
	ui.shop_feedback_label.modulate.a = 0.0
	body.add_child(HSeparator.new())
	_add_label(body, tr("ui_shop_keyboard_hints"), 21)
	_add_label(body, tr("ui_shop_xbox_hints"), 21)
	resized.connect(_fit)
	_fit()
	select_tab(0)

func _add_greeting_caption(has_art: bool) -> void:
	var caption := PanelContainer.new()
	_greeting_caption = caption
	caption.hide()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(caption)
	UISkin.place(caption, Rect2(97, 902, 674, 122) if has_art else Rect2(36, 902, 380, 122))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#25221bea")
	style.set_corner_radius_all(UISkin.CORNER_RADIUS)
	style.border_color = Color("#b68f58b8")
	style.border_width_top = 1
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	caption.add_theme_stylebox_override("panel", style)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_child(lines)
	var font_size := 31 if has_art else 26
	_greeting = _add_label(lines, "", font_size)
	_greeting_reply = _add_label(lines, "", font_size)
	for line: Label in [_greeting, _greeting_reply]:
		UISkin.title(line, font_size)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_greeting() -> void:
	hide_greeting()
	var available := GREETING_COUNT if _last_greeting == -1 else GREETING_COUNT - 1
	var index := _greeting_rng.randi_range(0, available - 1)
	if _last_greeting != -1 and index >= _last_greeting:
		index += 1
	_last_greeting = index
	var lines := tr("ui_gerson_greeting_%d" % (index + 1)).split("|", true, 1)
	_greeting.text = lines[0]
	_greeting_reply.text = lines[1]
	_greeting_caption.modulate.a = 1.0
	_greeting_caption.show()
	Motion.reveal_text(_greeting)
	Motion.reveal_text(_greeting_reply, Motion.TEXT_STAGGER_SECONDS)
	_greeting_lifetime = _greeting_caption.create_tween()
	_greeting_lifetime.tween_interval(GREETING_SECONDS)
	if not Motion.reduced:
		_greeting_lifetime.tween_property(_greeting_caption, "modulate:a", 0.0, Motion.TEXT_EXIT_SECONDS)
	_greeting_lifetime.tween_callback(_greeting_caption.hide)

func hide_greeting() -> void:
	if _greeting_lifetime != null:
		_greeting_lifetime.kill()
		_greeting_lifetime = null
	Motion.finish_text(_greeting)
	Motion.finish_text(_greeting_reply)
	_greeting_caption.hide()

func _add_shop_art() -> void:
	var background := TextureRect.new()
	background.texture = load(BACKGROUND)
	background.material = _art_grade(0.96, 0.96, 0.91)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(background)
	UISkin.place(background, Rect2(Vector2.ZERO, DESIGN_SIZE))
	# The approved background includes the counter. Crop the shirt below the
	# resting hands rather than painting a replacement over the approved art.
	var character_clip := Control.new()
	character_clip.clip_contents = true
	character_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(character_clip)
	UISkin.place(character_clip, Rect2(80, 135, 710, 735))
	var character := TextureRect.new()
	character.texture = load(GERSON)
	_gerson_material = _art_grade(0.95, 0.94, 0.92)
	character.material = _gerson_material
	character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	character.mouse_filter = Control.MOUSE_FILTER_IGNORE
	character_clip.add_child(character)
	UISkin.place(character, Rect2(0, 0, 710, 777))
	visibility_changed.connect(_sync_gerson_idle)
	_sync_gerson_idle()

func _sync_gerson_idle() -> void:
	_gerson_idle_time = 0.0
	_gerson_material.set_shader_parameter(&"idle_seconds", 0.0)
	set_process(is_visible_in_tree())

func _process(delta: float) -> void:
	if Motion.reduced and _gerson_idle_time == 0.0:
		return
	_gerson_idle_time = 0.0 if Motion.reduced else fposmod(_gerson_idle_time + delta, GERSON_IDLE_SECONDS)
	_gerson_material.set_shader_parameter(&"idle_seconds", _gerson_idle_time)

func _art_grade(gain: float, contrast: float, saturation: float, shadow_lift: float = 0.0) -> ShaderMaterial:
	# Apply to the image itself so labels, focus rings and buttons keep their theme.
	var grade := ShaderMaterial.new()
	grade.shader = ART_GRADE
	grade.set_shader_parameter("gain", gain)
	grade.set_shader_parameter("contrast", contrast)
	grade.set_shader_parameter("saturation", saturation)
	grade.set_shader_parameter("shadow_lift", shadow_lift)
	return grade

func _shop_theme() -> Theme:
	var local_theme := UISkin.menu_theme().duplicate() as Theme
	local_theme.set_type_variation(&"ShopTab", &"SecondaryButton")
	local_theme.set_color("font_color", "Label", UISkin.PAPER_INK)
	local_theme.set_color("default_color", "RichTextLabel", UISkin.PAPER_INK)
	var rule := StyleBoxLine.new()
	rule.color = Color("c7b997")
	local_theme.set_stylebox(&"separator", &"HSeparator", rule)
	return local_theme

func _card(parent: Control, height: float) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = height
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff4de")
	style.set_corner_radius_all(UISkin.CORNER_RADIUS)
	style.border_color = Color("d1bfa1")
	style.set_border_width_all(1)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	panel.add_child(row)
	return row

func _item_title(parent: Node, text: String) -> void:
	var label := _add_label(parent, text, 30)
	UISkin.menu_title(label, 30)
	label.add_theme_color_override("font_color", UISkin.PAPER_INK)

func _add_label(parent: Node, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func select_tab(index: int) -> void:
	if index < 0 or index >= pages.size():
		return
	var changed := active_tab != index
	active_tab = index
	if changed:
		active_page = 0
	for i in range(pages.size()):
		Motion.reset(pages[i])
		pages[i].visible = i == index
		tabs[i].set_pressed_no_signal(i == index)
	_show_catalog_page()
	if changed and is_visible_in_tree():
		Motion.reveal(pages[index], Motion.PANEL_SECONDS, 0.35)
	# Keep focus on the selected tab for predictable left/right navigation.
	if is_visible_in_tree():
		tabs[index].grab_focus()

func _catalog_page_count() -> int:
	if active_tab == SELL_TAB:
		return 1
	return maxi(1, ceili(float(pages[active_tab].get_child_count()) / ITEMS_PER_PAGE))

func _show_catalog_page() -> void:
	var count := _catalog_page_count()
	pager.visible = count > 1
	previous_page.disabled = active_page == 0
	next_page.disabled = active_page >= count - 1
	page_number.text = tr("ui_shop_page_number") % [active_page + 1, count]
	if active_tab != SELL_TAB:
		var first := active_page * ITEMS_PER_PAGE
		for card: Control in pages[active_tab].get_children():
			var index := card.get_index()
			card.visible = index >= first and index < first + ITEMS_PER_PAGE
	scroll.scroll_vertical = 0

func _turn_page(direction: int) -> void:
	var target := clampi(active_page + direction, 0, _catalog_page_count() - 1)
	if target == active_page:
		return
	var focused := get_viewport().gui_get_focus_owner()
	active_page = target
	_show_catalog_page()
	if focused == previous_page and previous_page.disabled:
		next_page.grab_focus()
	elif focused == next_page and next_page.disabled:
		previous_page.grab_focus()

func _add_equipment_action(button: Button, details: VBoxContainer) -> void:
	UISkin.paper_menu_command(button)
	button.add_theme_font_size_override("font_size", 22)
	var action_row := HBoxContainer.new()
	details.add_child(action_row)
	var indicator := Label.new()
	indicator.name = "EquippedIndicator"
	indicator.text = tr("equipped")
	indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UISkin.menu_command_text(indicator, 22, Color("425d53"))
	indicator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_row.add_child(indicator)
	button.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	action_row.add_child(button)

func refresh_equipped(button: Button, equipped: bool) -> void:
	var indicator := button.get_parent().get_node("EquippedIndicator") as Label
	indicator.text = tr("equipped")
	indicator.visible = equipped
	button.visible = not equipped

func focus_current_tab() -> void:
	tabs[active_tab].grab_focus()

func _fit() -> void:
	if canvas == null:
		return
	var factor := minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	canvas.scale = Vector2.ONE * factor
	canvas.position = (size - DESIGN_SIZE * factor) * 0.5
