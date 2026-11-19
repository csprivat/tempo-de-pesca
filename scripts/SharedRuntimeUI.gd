class_name SharedRuntimeUI
extends Node

const Motion = preload("res://scripts/UIMotion.gd")

signal modal_changed(modal: int)
signal sale_committed(revenue: int)

enum Modal { NONE, SHOP, PAUSE, MAPS, EQUIPMENT }

const MAP_SELECTION_PANEL_PATH := "res://scenes/MapSelectionPanel.tscn"
const EQUIPMENT_PANEL_PATH := "res://scenes/EquipmentPanel.tscn"

@onready var action_ui: CanvasLayer = $ActionUI
@onready var pause_button: Button = $ActionUI/HUD/PauseButton
@onready var shop_button: Button = $ActionUI/HUD/ShopButton
@onready var shop_panel: Control = $ShopUI/ShopPanel
@onready var shop_title_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/TitleLabel
)
@onready var shop_feedback_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/ShopFeedbackLabel
)
@onready var shop_balance_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/BalanceLabel
)
@onready var inventory_header_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/InventoryLabel
)
@onready var inventory_list: RichTextLabel = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/InventoryList
)
@onready var inventory_value_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/InventoryValueLabel
)
@onready var sell_all_button: Button = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/SellAllButton
)
@onready var worm_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/WormRow/WormLabel
)
@onready var worm_button: Button = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/WormRow/WormButton
)
@onready var dough_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/DoughRow/DoughLabel
)
@onready var dough_button: Button = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/DoughRow/DoughButton
)
@onready var artificial_label: Label = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/ArtificialRow/ArtificialLabel
)
@onready var artificial_button: Button = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/ArtificialRow/ArtificialButton
)
@onready var close_shop_button: Button = (
	$ShopUI/ShopPanel/Panel/Margin/VBox/CloseButton
)
@onready var pause_ui: CanvasLayer = $PauseUI
@onready var pause_menu: Control = $PauseUI/PauseMenu
@onready var resume_button: Button = (
	$PauseUI/PauseMenu/Panel/Margin/VBox/ResumeButton
)
@onready var maps_button: Button = (
	$PauseUI/PauseMenu/Panel/Margin/VBox/MapsButton
)
@onready var equipment_button: Button = (
	$PauseUI/PauseMenu/Panel/Margin/VBox/EquipmentButton
)

var current_modal: Modal = Modal.NONE
var sale_commit_count: int = 0
var last_sale_revenue: int = 0

var _host: Node
var _game_state: Node
var _save_manager: Node
var _fish_data: Node
var _map_selection_panel: Node
var _equipment_panel: Node
var _equipment_opened_from_pause: bool = false
var _map_transition_in_progress: bool = false
var _shop_feedback_tween: Tween
var _shop_feedback_generation: int = 0
var _hud_bait_label: Label
var _hud_bait_image: TextureRect
var _rod_buttons: Dictionary = {}
var _quit_in_progress := false
var _quit_feedback: Label
var _quit_confirmation: ConfirmationDialog
var _how_to_button: Button
var _how_to_guide
var _gerson_shop: GersonShopView

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_host = get_parent()
	_game_state = get_node("/root/GameState")
	_game_state.equipped_bait_changed.connect(_refresh_hud_bait)
	_save_manager = get_node("/root/SaveManager")
	_fish_data = get_node("/root/FishData")
	assert(_host.has_method("runtime_ui_can_use_navigation_actions"))
	assert(_host.has_method("runtime_ui_set_modal_lock"))
	pause_button.pressed.connect(toggle_pause)
	shop_button.pressed.connect(toggle_shop)
	resume_button.pressed.connect(resume_gameplay)
	maps_button.pressed.connect(open_map_selection)
	equipment_button.pressed.connect(open_equipment_from_pause)
	sell_all_button.pressed.connect(sell_all_fish)
	worm_button.pressed.connect(_on_bait_button_pressed.bind("minhoca"))
	dough_button.pressed.connect(_on_bait_button_pressed.bind("massa"))
	artificial_button.pressed.connect(
		_on_bait_button_pressed.bind("artificial")
	)
	close_shop_button.pressed.connect(close_shop)
	pause_button.text = tr("ui_menu")
	shop_button.text = tr("shop")
	resume_button.text = tr("resume")
	maps_button.text = tr("ui_maps")
	equipment_button.text = tr("equipment")
	shop_title_label.text = tr("shop_title")
	inventory_header_label.text = tr("inventory")
	worm_label.text = tr("bait_minhoca")
	dough_label.text = tr("bait_massa")
	artificial_label.text = tr("bait_artificial")
	sell_all_button.text = tr("sell_all")
	close_shop_button.text = tr("close")
	shop_panel.visible = false
	pause_menu.visible = false
	_clear_shop_feedback()
	_build_visual_identity()

func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(_quit_confirmation) and _quit_confirmation.visible:
		return
	if (
		(event is InputEventKey and (event as InputEventKey).echo)
		or not event.is_pressed()
	):
		return
	if event.is_action("pausar"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action("loja"):
		toggle_shop()
		get_viewport().set_input_as_handled()
	elif event.is_action("equipment"):
		open_equipment_direct()
		get_viewport().set_input_as_handled()
	elif event.is_action("ui_cancel"):
		_handle_cancel()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if _how_to_guide != null and _how_to_guide.visible:
		_how_to_guide._close()
		return
	match current_modal:
		Modal.SHOP:
			close_shop()
		Modal.MAPS:
			_close_map_selection()
		Modal.EQUIPMENT:
			_close_equipment_panel()
		Modal.PAUSE:
			resume_gameplay()
		Modal.NONE:
			_open_pause()

func _open_pause() -> void:
	if (
		current_modal != Modal.NONE
		or (
			_host.has_method("runtime_ui_has_exclusive_modal")
			and bool(_host.call("runtime_ui_has_exclusive_modal"))
		)
	):
		return
	_set_modal(Modal.PAUSE)
	_host.call("runtime_ui_set_modal_lock", true)
	get_tree().paused = true
	pause_button.text = tr("ui_menu")
	pause_menu.visible = true
	_refresh_pause_actions()
	resume_button.grab_focus()

func resume_gameplay() -> void:
	if current_modal != Modal.PAUSE or _map_transition_in_progress:
		return
	pause_menu.visible = false
	get_tree().paused = false
	pause_button.text = tr("ui_menu")
	_host.call("runtime_ui_set_modal_lock", false)
	_set_modal(Modal.NONE)

func toggle_shop() -> void:
	if _host.has_method("runtime_ui_has_exclusive_modal") and bool(_host.call("runtime_ui_has_exclusive_modal")):
		return
	if current_modal == Modal.SHOP:
		close_shop()
		return
	if (
		current_modal != Modal.NONE
		or get_tree().paused
		or not _can_use_navigation_actions()
	):
		return
	_set_modal(Modal.SHOP)
	_host.call("runtime_ui_set_modal_lock", true)
	shop_panel.visible = true
	Motion.reveal(shop_panel)
	_clear_shop_feedback()
	_refresh_shop()
	if _gerson_shop != null:
		_gerson_shop.focus_current_tab()
	elif not sell_all_button.disabled:
		sell_all_button.grab_focus()
	else:
		worm_button.grab_focus()

func close_shop() -> void:
	if current_modal != Modal.SHOP:
		return
	Motion.reset(shop_panel)
	_clear_shop_feedback()
	shop_panel.visible = false
	_host.call("runtime_ui_set_modal_lock", false)
	_set_modal(Modal.NONE)

func open_map_selection() -> void:
	if (
		current_modal != Modal.PAUSE
		or not _can_use_navigation_actions()
		or _map_transition_in_progress
		or _map_selection_panel != null
		or _equipment_panel != null
	):
		return
	pause_menu.visible = false
	var panel := (
		load(MAP_SELECTION_PANEL_PATH) as PackedScene
	).instantiate()
	_map_selection_panel = panel
	panel.configure_for_pause_menu(true)
	panel.selection_requested.connect(_on_map_selection_requested)
	panel.close_requested.connect(_close_map_selection)
	pause_ui.add_child(panel)
	panel.populate()
	_set_modal(Modal.MAPS)

func _close_map_selection() -> void:
	if _map_transition_in_progress:
		return
	if _map_selection_panel != null:
		_map_selection_panel.queue_free()
		_map_selection_panel = null
	get_tree().paused = true
	pause_menu.visible = true
	_set_modal(Modal.PAUSE)
	_refresh_pause_actions()
	maps_button.grab_focus()

func _on_map_selection_requested(map_id: String) -> void:
	if _map_transition_in_progress:
		return
	_map_transition_in_progress = true
	if _map_selection_panel != null:
		_map_selection_panel.set_interaction_enabled(false)
	if (
		map_id.is_empty()
		or not MapRegistry.is_registered(map_id)
		or map_id == _game_state.current_map_id
		or not _game_state.is_map_available(map_id)
		or not MapRegistry.has_routable_scene(map_id)
	):
		_restore_map_selection()
		return
	var previous_act: int = _game_state.current_act
	var previous_map_id: String = _game_state.current_map_id
	var previous_unlocked_map_ids: Array = (
		_game_state.unlocked_map_ids.duplicate()
	)
	if not _game_state.select_map_destination(map_id):
		_restore_map_selection()
		return
	if not _save_manager.save_game():
		_game_state.current_act = previous_act
		_game_state.current_map_id = previous_map_id
		_game_state.unlocked_map_ids.assign(previous_unlocked_map_ids)
		_restore_map_selection()
		return
	get_tree().paused = false
	var route_error := MapRegistry.route_to_map(get_tree(), map_id, _restore_failed_map_transition.bind(previous_act, previous_map_id, previous_unlocked_map_ids))
	if route_error == OK:
		return
	_restore_failed_map_transition(previous_act, previous_map_id, previous_unlocked_map_ids)

func _restore_failed_map_transition(previous_act: int, previous_map_id: String, previous_unlocked_map_ids: Array) -> void:
	_game_state.current_act = previous_act
	_game_state.current_map_id = previous_map_id
	_game_state.unlocked_map_ids.assign(previous_unlocked_map_ids)
	_save_manager.save_game()
	get_tree().paused = true
	_restore_map_selection()

func _restore_map_selection() -> void:
	_map_transition_in_progress = false
	get_tree().paused = true
	if _map_selection_panel != null:
		_map_selection_panel.set_interaction_enabled(true)

func open_equipment_from_pause() -> void:
	if current_modal != Modal.PAUSE or not _can_use_navigation_actions():
		_refresh_pause_actions()
		return
	_open_equipment(true)

func open_equipment_direct() -> void:
	if _host.has_method("runtime_ui_has_exclusive_modal") and bool(_host.call("runtime_ui_has_exclusive_modal")):
		return
	if (
		current_modal != Modal.NONE
		or get_tree().paused
		or not _can_use_navigation_actions()
	):
		return
	_open_equipment(false)

func _open_equipment(from_pause: bool) -> void:
	if _equipment_panel != null or _map_selection_panel != null:
		return
	_equipment_opened_from_pause = from_pause
	pause_menu.visible = false
	get_tree().paused = true
	_host.call("runtime_ui_set_modal_lock", true)
	var panel := (
		load(EQUIPMENT_PANEL_PATH) as PackedScene
	).instantiate()
	_equipment_panel = panel
	panel.rod_selection_requested.connect(_on_equipment_rod_selected)
	panel.bait_selection_requested.connect(_on_equipment_bait_selected)
	panel.close_requested.connect(_close_equipment_panel)
	pause_ui.add_child(panel)
	panel.populate()
	pause_button.text = tr("ui_menu")
	_set_modal(Modal.EQUIPMENT)

func _close_equipment_panel() -> void:
	if _equipment_panel != null:
		_equipment_panel.queue_free()
		_equipment_panel = null
	if _equipment_opened_from_pause:
		get_tree().paused = true
		pause_menu.visible = true
		_set_modal(Modal.PAUSE)
		_refresh_pause_actions()
		equipment_button.grab_focus()
	else:
		get_tree().paused = false
		pause_button.text = tr("ui_menu")
		_host.call("runtime_ui_set_modal_lock", false)
		_set_modal(Modal.NONE)
	_equipment_opened_from_pause = false

func _on_equipment_rod_selected(rod_id: String) -> void:
	if (
		current_modal != Modal.EQUIPMENT
		or not _game_state.has_rod(rod_id)
		or _game_state.equipped_rod_id == rod_id
		or not _game_state.equip_rod(rod_id)
	):
		return
	if not _save_manager.save_game():
		push_error("[SharedRuntimeUI] Falha ao salvar vara equipada")
	_notify_equipment_changed()

func _on_equipment_bait_selected(bait_id: String) -> void:
	if (
		current_modal != Modal.EQUIPMENT
		or not _game_state.has_bait(bait_id)
		or _game_state.current_bait == bait_id
		or not _game_state.select_bait(bait_id)
	):
		return
	if not _save_manager.save_game():
		push_error("[SharedRuntimeUI] Falha ao salvar isca equipada")
	_notify_equipment_changed()

func _notify_equipment_changed() -> void:
	_refresh_hud_bait()
	if _equipment_panel != null:
		_equipment_panel.populate()
	if _host.has_method("runtime_ui_permanent_equipment_changed"):
		_host.runtime_ui_permanent_equipment_changed()

func _build_visual_identity() -> void:
	var hud := $ActionUI/HUD as Control
	hud.theme = UISkin.THEME
	var background := Panel.new()
	background.name = "MinimalHUDBackground"
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_theme_stylebox_override("panel", UISkin.box(0.42, 20))
	hud.add_child(background)
	hud.move_child(background, 0)
	background.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	background.offset_left = -360
	background.offset_right = -40
	background.offset_top = 28
	background.offset_bottom = 88
	shop_button.hide()
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -148
	pause_button.offset_right = -40
	pause_button.offset_top = 28
	pause_button.offset_bottom = 88
	pause_button.icon = preload("res://assets/shared/ui/icons/pause_v1.svg")
	pause_button.add_theme_constant_override("icon_max_width", 24)
	pause_button.expand_icon = true
	pause_button.add_theme_font_size_override("font_size", 18)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		pause_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		pause_button.add_theme_color_override(state, UISkin.SAND)
	pause_button.text = tr("ui_menu")
	_hud_bait_image = UISkin.image(null, Vector2.ZERO)
	hud.add_child(_hud_bait_image)
	_hud_bait_image.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_bait_image.offset_left = -344
	_hud_bait_image.offset_right = -312
	_hud_bait_image.offset_top = 38
	_hud_bait_image.offset_bottom = 78
	_hud_bait_label = Label.new()
	_hud_bait_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_bait_label.add_theme_font_size_override("font_size", 18)
	hud.add_child(_hud_bait_label)
	_hud_bait_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_bait_label.offset_left = -298
	_hud_bait_label.offset_right = -156
	_hud_bait_label.offset_top = 28
	_hud_bait_label.offset_bottom = 88
	_hud_bait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_refresh_hud_bait()
	pause_menu.theme = UISkin.THEME
	shop_panel.theme = UISkin.THEME
	UISkin.scrim(pause_menu)
	UISkin.scrim(shop_panel)
	UISkin.title($PauseUI/PauseMenu/Panel/Margin/VBox/Title)
	for button: Button in [resume_button, maps_button, equipment_button]:
		UISkin.secondary(button)
	var pause_shop := Button.new()
	pause_shop.name = "ShopFromPause"
	pause_shop.text = tr("shop")
	UISkin.secondary(pause_shop)
	pause_shop.pressed.connect(_open_shop_from_pause)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(pause_shop)
	_how_to_button = Button.new()
	_how_to_button.name = "HowToPlayButton"
	_how_to_button.text = "How to Play" if TranslationServer.get_locale().begins_with("en") else "Como Jogar"
	UISkin.secondary(_how_to_button)
	_how_to_button.pressed.connect(_open_how_to_play)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_how_to_button)
	_how_to_guide = preload("res://scripts/HowToPlay.gd").new()
	pause_ui.add_child(_how_to_guide)
	_how_to_guide.closed.connect(_close_how_to_play)
	var quit_button := Button.new()
	quit_button.name = "QuitGameButton"
	quit_button.text = tr("quit")
	UISkin.secondary(quit_button)
	quit_button.pressed.connect(_request_quit_game)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(quit_button)
	_quit_confirmation = ConfirmationDialog.new()
	UISkin.exit_confirmation(_quit_confirmation)
	_quit_confirmation.process_mode = Node.PROCESS_MODE_ALWAYS
	_quit_confirmation.confirmed.connect(_quit_game)
	_quit_confirmation.canceled.connect(AudioManager.play_ui_click)
	_quit_confirmation.canceled.connect(quit_button.grab_focus)
	pause_ui.add_child(_quit_confirmation)
	_quit_feedback = Label.new()
	_quit_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quit_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quit_feedback.hide()
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_quit_feedback)
	_build_shop_cards()
	for label_name: String in ["HookPrompt", "CatchLabel"]:
		var label := _host.get_node_or_null("UI/" + label_name) as Label
		if label != null:
			label.theme = UISkin.THEME
			label.add_theme_stylebox_override("normal", UISkin.box(0.48))
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var old_bait := _host.get_node_or_null("UI/HUD/BaitLabel") as Control
	if old_bait != null:
		old_bait.hide()

func _refresh_hud_bait() -> void:
	if _hud_bait_label == null:
		return
	_hud_bait_label.text = tr("bait_" + String(_game_state.current_bait))
	_hud_bait_image.texture = UISkin.item_texture(UISkin.BAIT_ART.get(_game_state.current_bait, ""))

func _open_shop_from_pause() -> void:
	if current_modal != Modal.PAUSE or not _can_use_navigation_actions():
		return
	resume_gameplay()
	toggle_shop()

func _open_how_to_play() -> void:
	if current_modal != Modal.PAUSE:
		return
	AudioManager.play_ui_click()
	pause_menu.hide()
	_how_to_guide.open_guide()

func _close_how_to_play() -> void:
	if current_modal == Modal.PAUSE:
		pause_menu.show()
		_how_to_button.grab_focus()

func _build_shop_cards() -> void:
	# Keep the working shop available until both approved production assets
	# have been installed. Never replace approved artwork with placeholders.
	if GersonShopView.art_available():
		_install_gerson_shop()
		return
	var panel := $ShopUI/ShopPanel/Panel as PanelContainer
	panel.offset_left = -848
	panel.offset_right = 848
	panel.offset_top = -440
	panel.offset_bottom = 440
	var body := $ShopUI/ShopPanel/Panel/Margin/VBox as VBoxContainer
	var header := HBoxContainer.new()
	body.add_child(header)
	body.move_child(header, 0)
	shop_title_label.reparent(header)
	UISkin.title(shop_title_label, 48)
	shop_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	shop_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_balance_label.reparent(header)
	shop_balance_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	close_shop_button.reparent(header)
	UISkin.secondary(close_shop_button)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	var catalog_scroll := ScrollContainer.new()
	catalog_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catalog_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	catalog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(catalog_scroll)
	var cards := GridContainer.new()
	cards.columns = 3
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("h_separation", 16)
	cards.add_theme_constant_override("v_separation", 16)
	catalog_scroll.add_child(cards)
	var rows: Array[Node] = [worm_label.get_parent(), dough_label.get_parent(), artificial_label.get_parent()]
	var labels: Array[Label] = [worm_label, dough_label, artificial_label]
	var buttons: Array[Button] = [worm_button, dough_button, artificial_button]
	var baits: Array[String] = ["minhoca", "massa", "artificial"]
	for index: int in range(3):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(280, 310)
		card.add_theme_stylebox_override("panel", UISkin.box())
		var card_style := card.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		card_style.content_margin_left = 20
		card_style.content_margin_right = 20
		card_style.content_margin_top = 24
		card_style.content_margin_bottom = 24
		card.add_theme_stylebox_override("panel", card_style)
		cards.add_child(card)
		var content := VBoxContainer.new()
		card.add_child(content)
		var picture := UISkin.image(UISkin.item_texture(UISkin.BAIT_ART[baits[index]]), Vector2(0, 100))
		content.add_child(picture)
		labels[index].reparent(content)
		labels[index].custom_minimum_size.x = 0
		UISkin.title(labels[index], 32)
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(spacer)
		buttons[index].reparent(content)
		buttons[index].custom_minimum_size.y = 64
		rows[index].hide()
	for rod: Dictionary in EquipmentRegistry.get_all_rods():
		if int(rod.get("price", 0)) > 0:
			_build_rod_shop_card(cards, rod)
	var inventory := VBoxContainer.new()
	inventory.custom_minimum_size.x = 440
	columns.add_child(inventory)
	for item: Control in [inventory_header_label, inventory_list, inventory_value_label, sell_all_button]:
		item.reparent(inventory)
	UISkin.title(inventory_header_label, 36)
	inventory_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inventory_value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sell_all_button.custom_minimum_size.y = 64
	shop_feedback_label.reparent(body)
	$ShopUI/ShopPanel/Panel/Margin/VBox/Separator.hide()

func _install_gerson_shop() -> void:
	_gerson_shop = GersonShopView.new()
	_gerson_shop.name = "GersonShopView"
	shop_panel.add_child(_gerson_shop)
	_gerson_shop.build(self)
	($ShopUI/ShopPanel/Panel as Control).hide()

func _build_rod_shop_card(cards: Container, rod: Dictionary) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(280, 310)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := UISkin.box()
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	card.add_theme_stylebox_override("panel", style)
	cards.add_child(card)
	var content := VBoxContainer.new()
	card.add_child(content)
	content.add_child(UISkin.image(UISkin.item_texture(rod.visual_path), Vector2(0, 100)))
	var title := Label.new()
	title.text = String(rod.display_name)
	UISkin.title(title, 32)
	content.add_child(title)
	var description := Label.new()
	description.text = tr("ui_rod_level_%d" % int(rod.level))
	description.add_theme_font_size_override("font_size", 18)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)
	var button := Button.new()
	button.name = String(rod.id)
	button.custom_minimum_size.y = 64
	button.pressed.connect(_on_rod_button_pressed.bind(String(rod.id)))
	content.add_child(button)
	_rod_buttons[String(rod.id)] = button

func _on_rod_button_pressed(rod_id: String) -> void:
	if current_modal != Modal.SHOP or not _rod_buttons.has(rod_id):
		return
	if _game_state.equipped_rod_id == rod_id:
		return
	var previous_money: int = _game_state.money
	var previous_owned: Array[String] = _game_state.unlocked_rod_ids.duplicate()
	var previous_equipped: String = _game_state.equipped_rod_id
	if _game_state.has_rod(rod_id):
		if not _game_state.equip_rod(rod_id):
			return
	elif not _game_state.purchase_rod(rod_id):
		_show_shop_feedback(tr("not_enough_money"), 2.0)
		return
	if not _save_manager.save_game():
		_game_state.money = previous_money
		_game_state.unlocked_rod_ids = previous_owned
		_game_state.equipped_rod_id = previous_equipped
		_show_shop_feedback(tr("ui_rod_save_failed"), 3.0)
		_refresh_shop()
		return
	_notify_equipment_changed()
	_refresh_shop()

func sell_all_fish() -> bool:
	if current_modal != Modal.SHOP:
		return false
	if _game_state.fish_inventory.is_empty():
		_show_shop_feedback(tr("empty_inventory"), 2.0)
		return false
	var total_value: int = 0
	for fish: Dictionary in _game_state.fish_inventory:
		total_value += _fish_data.calculate_price(
			String(fish["species_id"]), float(fish["weight"])
		)
	if not _game_state.add_money(total_value):
		return false
	_game_state.clear_fish_inventory()
	sale_commit_count += 1
	last_sale_revenue = total_value
	print(
		"[SharedRuntimeUI] SELL_COMMIT revenue=%d resulting_coins=%d"
		% [total_value, _game_state.money]
	)
	if not _save_manager.save_game():
		push_error("[SharedRuntimeUI] Falha ao salvar após vender peixes")
	_show_shop_feedback(
		"%s\n+%d %s" % [tr("fish_sold"), total_value, tr("money")],
		2.0
	)
	_refresh_shop()
	sale_committed.emit(total_value)
	return true

func _refresh_shop() -> void:
	var balance_text := "%s: %d" % [tr("money"), _game_state.money]
	var balance_changed := shop_balance_label.text != balance_text
	shop_balance_label.text = balance_text
	if balance_changed and shop_panel.visible:
		Motion.reveal(shop_balance_label, Motion.PANEL_SECONDS, 0.45)
	var lines: Array[String] = []
	var total_value: int = 0
	var locale := TranslationServer.get_locale()
	for fish: Dictionary in _game_state.fish_inventory:
		var species: Dictionary = _fish_data.get_species(
			String(fish["species_id"])
		)
		var fish_name := (
			String(species.get("name_en", fish["species_id"]))
			if locale.begins_with("en")
			else String(species.get("name_pt", fish["species_id"]))
		)
		var price: int = _fish_data.calculate_price(
			String(fish["species_id"]), float(fish["weight"])
		)
		total_value += price
		lines.append(
			"%s — %.2f kg — %d %s"
			% [fish_name, fish["weight"], price, tr("money")]
		)
	inventory_list.text = (
		tr("empty_inventory") if lines.is_empty() else "\n".join(lines)
	)
	inventory_value_label.text = (
		"%s: %d %s" % [tr("inventory_value"), total_value, tr("money")]
	)
	sell_all_button.disabled = _game_state.fish_inventory.is_empty()
	_refresh_bait_button(worm_button, "minhoca")
	_refresh_bait_button(dough_button, "massa")
	_refresh_bait_button(artificial_button, "artificial")
	for rod_id: String in _rod_buttons:
		var button: Button = _rod_buttons[rod_id]
		var equipped: bool = _game_state.equipped_rod_id == rod_id
		var owned: bool = _game_state.has_rod(rod_id)
		var price := int(EquipmentRegistry.get_rod_entry(rod_id).price)
		var affordable: bool = _game_state.money >= price
		button.disabled = equipped or (not owned and not affordable)
		if equipped:
			button.text = tr("equipped")
		elif owned:
			button.text = tr("equip")
		elif not affordable:
			button.text = "%s · %d" % [tr("not_enough_money"), price]
		else:
			button.text = tr("buy_for") % price

func _refresh_bait_button(button: Button, bait_id: String) -> void:
	var owned: bool = _game_state.has_bait(bait_id)
	var price := int(_game_state.BAIT_PRICES.get(bait_id, 0))
	button.disabled = _game_state.current_bait == bait_id or (not owned and _game_state.money < price)
	if _game_state.current_bait == bait_id:
		button.text = tr("equipped")
	elif owned:
		button.text = tr("equip")
	elif _game_state.money < price:
		button.text = "%s · %d" % [tr("not_enough_money"), price]
	else:
		button.text = tr("buy_for") % _game_state.BAIT_PRICES.get(bait_id, 0)

func _on_bait_button_pressed(bait_id: String) -> void:
	if current_modal != Modal.SHOP:
		return
	if _game_state.has_bait(bait_id):
		if _game_state.select_bait(bait_id):
			_save_manager.save_game()
			_notify_equipment_changed()
			_refresh_shop()
		return
	var price := int(_game_state.BAIT_PRICES.get(bait_id, 0))
	if _game_state.money < price:
		_show_shop_feedback(tr("not_enough_money"), 2.0)
		return
	if (
		not _game_state.spend_money(price)
		or not _game_state.unlock_bait(bait_id)
		or not _game_state.select_bait(bait_id)
	):
		return
	_save_manager.save_game()
	_notify_equipment_changed()
	_show_shop_feedback(tr("bait_unlocked"), 2.0)
	_refresh_shop()

func _request_quit_game() -> void:
	if current_modal != Modal.PAUSE or _map_transition_in_progress or _quit_in_progress:
		return
	AudioManager.play_ui_click()
	_quit_confirmation.title = ""
	_quit_confirmation.dialog_text = tr("ui_quit_confirm")
	_quit_confirmation.ok_button_text = tr("quit")
	_quit_confirmation.cancel_button_text = tr("ui_cancel_exit")
	_quit_confirmation.popup_centered(Vector2i(580, 170))
	_quit_confirmation.get_cancel_button().grab_focus()

func _quit_game() -> void:
	if current_modal != Modal.PAUSE or _map_transition_in_progress or _quit_in_progress:
		return
	if not _save_manager.save_game():
		_quit_feedback.text = tr("ui_exit_save_failed")
		_quit_feedback.show()
		return
	_quit_in_progress = true
	AudioManager.play_ui_click()
	await get_tree().create_timer(AudioManager.MENU_CLICK.get_length(), true).timeout
	get_tree().quit()

func _refresh_pause_actions() -> void:
	var enabled := _can_use_navigation_actions()
	maps_button.disabled = not enabled
	equipment_button.disabled = not enabled
	($PauseUI/PauseMenu/Panel/Margin/VBox/ShopFromPause as Button).disabled = not enabled

func _can_use_navigation_actions() -> bool:
	return bool(_host.call("runtime_ui_can_use_navigation_actions"))

func _handle_cancel() -> void:
	if _how_to_guide != null and _how_to_guide.visible:
		_how_to_guide._close()
		return
	match current_modal:
		Modal.SHOP:
			close_shop()
		Modal.PAUSE:
			resume_gameplay()
		Modal.MAPS:
			_close_map_selection()
		Modal.EQUIPMENT:
			_close_equipment_panel()
		Modal.NONE:
			_open_pause()

func _set_modal(modal: Modal) -> void:
	if current_modal == modal:
		return
	current_modal = modal
	modal_changed.emit(current_modal)

func _show_shop_feedback(text: String, duration: float) -> void:
	_shop_feedback_generation += 1
	if _shop_feedback_tween != null and _shop_feedback_tween.is_valid():
		_shop_feedback_tween.kill()
	shop_feedback_label.text = text
	shop_feedback_label.visible = true
	shop_feedback_label.modulate.a = 1.0
	var generation := _shop_feedback_generation
	_shop_feedback_tween = create_tween()
	_shop_feedback_tween.tween_property(
		shop_feedback_label, "modulate:a", 0.0, duration
	).set_delay(duration * 0.5)
	_shop_feedback_tween.tween_callback(
		_finish_shop_feedback.bind(generation)
	)

func _finish_shop_feedback(generation: int) -> void:
	if generation != _shop_feedback_generation:
		return
	shop_feedback_label.text = ""
	shop_feedback_label.visible = _gerson_shop != null
	shop_feedback_label.modulate.a = 1.0
	_shop_feedback_tween = null

func _clear_shop_feedback() -> void:
	_shop_feedback_generation += 1
	if _shop_feedback_tween != null and _shop_feedback_tween.is_valid():
		_shop_feedback_tween.kill()
	_shop_feedback_tween = null
	shop_feedback_label.text = ""
	shop_feedback_label.visible = _gerson_shop != null
	shop_feedback_label.modulate.a = 1.0
