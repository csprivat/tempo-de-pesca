class_name GersonShopView
extends Control

const ART_ROOT := "res://assets/shared/ui/shop_gerson/"
const BACKGROUND := ART_ROOT + "gerson_shop_background_v1.png"
const GERSON := ART_ROOT + "gerson_shop_idle_v1.png"
const DESIGN_SIZE := Vector2(1920, 1080)

var owner_ui: SharedRuntimeUI
var canvas: Control
var pages: Array[Control] = []
var tabs: Array[Button] = []
var active_tab := 0
var scroll: ScrollContainer

static func art_available() -> bool:
	return ResourceLoader.exists(BACKGROUND) and ResourceLoader.exists(GERSON)

func build(ui: SharedRuntimeUI) -> void:
	owner_ui = ui
	theme = UISkin.THEME
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas = Control.new()
	add_child(canvas)
	canvas.size = DESIGN_SIZE
	var background := TextureRect.new()
	background.texture = load(BACKGROUND)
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
	character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	character.mouse_filter = Control.MOUSE_FILTER_IGNORE
	character_clip.add_child(character)
	UISkin.place(character, Rect2(0, 0, 710, 777))
	var panel := PanelContainer.new()
	canvas.add_child(panel)
	UISkin.place(panel, Rect2(865, 32, 1023, 1016))
	var style := UISkin.box(0.98, 16)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	panel.add_child(body)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	body.add_child(header)
	ui.shop_title_label.reparent(header)
	ui.shop_title_label.text = tr("ui_gerson_shop")
	UISkin.title(ui.shop_title_label, 42)
	ui.shop_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ui.shop_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.shop_balance_label.reparent(header)
	ui.shop_balance_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ui.close_shop_button.reparent(header)
	UISkin.secondary(ui.close_shop_button)
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 12)
	body.add_child(tab_row)
	for key: String in ["equipment_baits", "equipment_rods", "ui_shop_sell_tab"]:
		var button := Button.new()
		button.text = tr(key)
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UISkin.secondary(button)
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
		page.add_theme_constant_override("separation", 16)
		page_root.add_child(page)
		pages.append(page)
	var labels := [ui.worm_label, ui.dough_label, ui.artificial_label]
	var buttons := [ui.worm_button, ui.dough_button, ui.artificial_button]
	var ids := ["minhoca", "massa", "artificial"]
	for index in range(3):
		var content := _card(pages[0], 200)
		var image := UISkin.image(UISkin.item_texture(UISkin.BAIT_ART[ids[index]]), Vector2(180, 150))
		content.add_child(image)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_child(details)
		labels[index].reparent(details)
		labels[index].custom_minimum_size.x = 0
		UISkin.title(labels[index], 30)
		_add_label(details, tr("ui_shop_permanent_bait"), 22)
		buttons[index].reparent(details)
		buttons[index].custom_minimum_size.y = 56
	for rod: Dictionary in EquipmentRegistry.get_all_rods():
		if int(rod.get("price", 0)) <= 0:
			continue
		var row := _card(pages[1], 260)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var heading := _add_label(details, String(rod.display_name), 34)
		UISkin.title(heading, 34)
		details.add_child(UISkin.image(UISkin.item_texture(rod.visual_path), Vector2(0, 110)))
		_add_label(details, tr("ui_rod_level_%d" % int(rod.level)), 22)
		var button := Button.new()
		button.name = String(rod.id)
		button.custom_minimum_size.y = 56
		button.pressed.connect(ui._on_rod_button_pressed.bind(String(rod.id)))
		details.add_child(button)
		ui._rod_buttons[String(rod.id)] = button
	for item: Control in [ui.inventory_header_label, ui.inventory_list, ui.inventory_value_label, ui.sell_all_button]:
		item.reparent(pages[2])
	ui.inventory_list.custom_minimum_size.y = 400
	ui.inventory_list.scroll_active = true
	ui.inventory_value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui.sell_all_button.custom_minimum_size.y = 60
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

func _card(parent: Control, height: float) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = height
	var style := UISkin.box()
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	panel.add_child(row)
	return row

func _add_label(parent: Node, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func select_tab(index: int) -> void:
	active_tab = index
	for i in range(pages.size()):
		pages[i].visible = i == index
		tabs[i].set_pressed_no_signal(i == index)
		tabs[i].theme_type_variation = &"Button" if i == index else &"SecondaryButton"
	scroll.scroll_vertical = 0
	# Keep focus on the selected tab for predictable left/right navigation.
	if is_visible_in_tree():
		tabs[index].grab_focus()

func focus_current_tab() -> void:
	tabs[active_tab].grab_focus()

func _fit() -> void:
	if canvas == null:
		return
	var factor := minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	canvas.scale = Vector2.ONE * factor
	canvas.position = (size - DESIGN_SIZE * factor) * 0.5
