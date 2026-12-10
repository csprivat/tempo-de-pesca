class_name SharedRuntimeUI
extends Node

const Motion = preload("res://scripts/UIMotion.gd")

signal modal_changed(modal: int)
signal sale_committed(revenue: int)

const FishInventoryView = preload("res://scripts/FishInventoryView.gd")

enum Modal { NONE, SHOP, PAUSE, MAPS, FISH, OPTIONS }

const MAP_SELECTION_PANEL_PATH := "res://scenes/MapSelectionPanel.tscn"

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

var current_modal: Modal = Modal.NONE
var sale_commit_count: int = 0
var last_sale_revenue: int = 0

var _host: Node
var _game_state: Node
var _save_manager: Node
var _fish_data: Node
var _map_selection_panel: Node
var _map_transition_in_progress: bool = false
var _shop_feedback_tween: Tween
var _shop_feedback_generation: int = 0
var _hud_bait_label: Label
var _hud_bait_image: TextureRect
var _rod_buttons: Dictionary = {}
var _bait_buttons: Dictionary = {}
var _quit_in_progress := false
var _quit_feedback: Label
var _quit_confirmation: ConfirmationDialog
var _options_button: Button
var _options_panel: PanelContainer
var _how_to_button: Button
var _how_to_guide
static var joypad_prompts := false
var _fish_from_capture := false
var _fish_inventory_button: Button
var _fish_inventory: FishInventoryView
var _gerson_shop: GersonShopView

func _ready() -> void:
	add_to_group(&"runtime_ui")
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
	sell_all_button.pressed.connect(sell_all_fish)
	close_shop_button.pressed.connect(close_shop)
	pause_button.text = tr("ui_menu")
	shop_button.text = tr("shop")
	_refresh_control_prompts()
	maps_button.text = tr("ui_maps")
	shop_title_label.text = tr("shop_title")
	inventory_header_label.text = tr("inventory")
	sell_all_button.text = tr("sell_all")
	shop_panel.visible = false
	pause_menu.visible = false
	_clear_shop_feedback()
	_build_visual_identity()

func _input(event: InputEvent) -> void:
	var previous := joypad_prompts
	if (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) >= 0.5):
		joypad_prompts = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		joypad_prompts = false
	if previous != joypad_prompts:
		_refresh_control_prompts()

func _refresh_control_prompts() -> void:
	resume_button.text = action_prompt(tr("resume"), true)
	close_shop_button.text = action_prompt(tr("close"), false)

static func control_tip(key: String) -> String:
	if joypad_prompts and key in ["instruction_aim", "instruction_wait", "instruction_hook", "fight_hud_intro"]:
		key += "_joypad"
	return TranslationServer.translate(key)

static func action_prompt(label: String, confirm: bool) -> String:
	var shortcut := ("A" if confirm else "B") if joypad_prompts else ("Enter" if confirm else "Esc")
	return "%s · %s" % [shortcut, label]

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
		Modal.FISH:
			_close_fish_inventory()
		Modal.OPTIONS:
			_close_options()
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
	_gerson_shop.show_greeting()
	_clear_shop_feedback()
	_refresh_shop()
	_gerson_shop.focus_current_tab()

func close_shop() -> void:
	if current_modal != Modal.SHOP:
		return
	Motion.reset(shop_panel)
	_gerson_shop.hide_greeting()
	_clear_shop_feedback()
	shop_panel.visible = false
	_host.call("runtime_ui_set_modal_lock", false)
	_set_modal(Modal.NONE)

func _open_fish_inventory() -> void:
	if current_modal != Modal.PAUSE or _map_transition_in_progress:
		return
	_show_fish_inventory()

func can_open_capture_species() -> bool:
	return current_modal == Modal.NONE and not get_tree().paused and _can_use_navigation_actions() and not _map_transition_in_progress

func open_capture_species(species_id: String) -> bool:
	if not can_open_capture_species() or not _game_state.caught_fish.has(species_id):
		return false
	_fish_from_capture = true
	_host.call("runtime_ui_set_modal_lock", true)
	get_tree().paused = true
	_show_fish_inventory(species_id)
	return true

func _show_fish_inventory(species_id: String = "") -> void:
	_fish_inventory = FishInventoryView.new()
	_fish_inventory.closed.connect(_close_fish_inventory)
	pause_menu.hide()
	_set_modal(Modal.FISH)
	pause_ui.add_child(_fish_inventory)
	_fish_inventory.populate(_game_state.caught_fish, species_id)
	Motion.reveal(_fish_inventory)

func _close_fish_inventory() -> void:
	if current_modal != Modal.FISH:
		return
	_fish_inventory.hide()
	_fish_inventory.queue_free()
	_fish_inventory = null
	if _fish_from_capture:
		_fish_from_capture = false
		_set_modal(Modal.PAUSE)
		resume_gameplay()
		return
	pause_menu.show()
	_set_modal(Modal.PAUSE)
	_fish_inventory_button.grab_focus()

func open_map_selection() -> void:
	if (
		current_modal != Modal.PAUSE
		or not _can_use_navigation_actions()
		or _map_transition_in_progress
		or _map_selection_panel != null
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

func _notify_equipment_changed() -> void:
	_refresh_hud_bait()
	if _host.has_method("runtime_ui_permanent_equipment_changed"):
		_host.runtime_ui_permanent_equipment_changed()

func _build_visual_identity() -> void:
	var hud := $ActionUI/HUD as Control
	hud.theme = UISkin.THEME
	var background := Panel.new()
	background.name = "MinimalHUDBackground"
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	background.self_modulate.a = 0.42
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
	UISkin.paper_menu_command(pause_button)
	pause_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_button.add_theme_font_size_override("font_size", 18)
	pause_button.add_theme_color_override("font_outline_color", Color("fff4de"))
	pause_button.add_theme_constant_override("outline_size", 2)
	for state: String in ["normal", "disabled"]:
		pause_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for state: String in ["hover", "hover_pressed", "pressed"]:
		var highlight := pause_button.get_theme_stylebox(state).duplicate() as StyleBoxFlat
		highlight.bg_color.a = 0.42
		highlight.shadow_size = 0
		pause_button.add_theme_stylebox_override(state, highlight)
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
	UISkin.menu_command_text(_hud_bait_label, 18, UISkin.PAPER_INK)
	_hud_bait_label.add_theme_color_override("font_outline_color", Color("fff4de"))
	_hud_bait_label.add_theme_constant_override("outline_size", 2)
	hud.add_child(_hud_bait_label)
	_hud_bait_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_bait_label.offset_left = -298
	_hud_bait_label.offset_right = -156
	_hud_bait_label.offset_top = 28
	_hud_bait_label.offset_bottom = 88
	_hud_bait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_refresh_hud_bait()
	pause_menu.theme = UISkin.menu_theme()
	shop_panel.theme = UISkin.THEME
	UISkin.scrim(pause_menu, UISkin.MENU_SCRIM)
	UISkin.scrim(shop_panel)
	var pause_panel := $PauseUI/PauseMenu/Panel as PanelContainer
	pause_panel.add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	var pause_title: Label = $PauseUI/PauseMenu/Panel/Margin/VBox/Title
	UISkin.menu_title(pause_title, 46)
	pause_title.add_theme_color_override("font_color", UISkin.PAPER_INK)
	var pause_shop := Button.new()
	pause_shop.name = "ShopFromPause"
	pause_shop.text = tr("shop")
	pause_shop.pressed.connect(_open_shop_from_pause)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(pause_shop)
	_fish_inventory_button = Button.new()
	_fish_inventory_button.name = "FishInventoryButton"
	_fish_inventory_button.text = "Fish Collection" if TranslationServer.get_locale().begins_with("en") else "Inventário de Peixes"
	_fish_inventory_button.pressed.connect(_open_fish_inventory)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_fish_inventory_button)
	_how_to_button = Button.new()
	_how_to_button.name = "HowToPlayButton"
	_how_to_button.text = "How to Play" if TranslationServer.get_locale().begins_with("en") else "Como Jogar"
	_how_to_button.pressed.connect(_open_how_to_play)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_how_to_button)
	_how_to_guide = preload("res://scripts/HowToPlay.gd").new()
	pause_ui.add_child(_how_to_guide)
	_how_to_guide.closed.connect(_close_how_to_play)
	_options_button = Button.new()
	_options_button.name = "OptionsButton"
	_options_button.text = tr("options")
	_options_button.pressed.connect(_open_options)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_options_button)
	_options_panel = preload("res://scripts/OptionsPanel.gd").new()
	pause_ui.add_child(_options_panel)
	_options_panel.closed.connect(_close_options)
	_options_panel.language_changed.connect(_refresh_options_entry)
	var quit_button := Button.new()
	quit_button.name = "QuitGameButton"
	quit_button.text = tr("quit")
	quit_button.pressed.connect(_request_quit_game)
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(quit_button)
	var pause_actions: Array[Button] = [resume_button, maps_button, pause_shop, _fish_inventory_button, _how_to_button, _options_button, quit_button]
	var pause_icons: Array[Texture2D] = [
		UISkin.MENU_PLAY_ICON, preload("res://assets/shared/ui/icons/maps_v1.svg"),
		preload("res://assets/shared/ui/icons/shop_v1.svg"),
		preload("res://assets/shared/ui/icons/fish_v1.svg"),
		preload("res://assets/shared/ui/icons/how_to_play_v1.svg"), preload("res://assets/shared/ui/icons/options_v1.svg"), UISkin.MENU_EXIT_ICON,
	]
	for index in range(pause_actions.size()):
		var action := pause_actions[index]
		UISkin.paper_menu_command(action)
		UISkin.menu_icon(action, pause_icons[index], 28)
		action.custom_minimum_size.y = 62
	_quit_confirmation = ConfirmationDialog.new()
	UISkin.exit_confirmation(_quit_confirmation, true)
	_quit_confirmation.process_mode = Node.PROCESS_MODE_ALWAYS
	_quit_confirmation.confirmed.connect(_quit_game)
	_quit_confirmation.canceled.connect(AudioManager.play_ui_click)
	_quit_confirmation.canceled.connect(quit_button.grab_focus)
	pause_ui.add_child(_quit_confirmation)
	_quit_feedback = Label.new()
	_quit_feedback.add_theme_color_override("font_color", UISkin.PAPER_INK)
	_quit_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quit_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quit_feedback.hide()
	$PauseUI/PauseMenu/Panel/Margin/VBox.add_child(_quit_feedback)
	_install_gerson_shop()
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
	_hud_bait_image.self_modulate = EquipmentRegistry.get_bait_tint(_game_state.current_bait)

func _open_shop_from_pause() -> void:
	if current_modal != Modal.PAUSE or not _can_use_navigation_actions():
		return
	resume_gameplay()
	toggle_shop()

func _open_options() -> void:
	if current_modal != Modal.PAUSE or _map_transition_in_progress or _quit_in_progress:
		return
	pause_menu.hide()
	_set_modal(Modal.OPTIONS)
	AudioManager.play_ui_click()
	_options_panel.open_panel()

func _close_options() -> void:
	if current_modal != Modal.OPTIONS:
		return
	AudioManager.play_ui_click()
	_options_panel.close_panel()
	_set_modal(Modal.PAUSE)
	pause_menu.show()
	_options_button.grab_focus()

func _refresh_options_entry() -> void:
	_options_button.text = tr("options")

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

func _install_gerson_shop() -> void:
	_gerson_shop = GersonShopView.new()
	_gerson_shop.name = "GersonShopView"
	shop_panel.add_child(_gerson_shop)
	_gerson_shop.build(self)
	($ShopUI/ShopPanel/Panel as Control).hide()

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
	elif not _game_state.purchase_rod(rod_id, false):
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
	var focused := shop_panel.get_viewport().gui_get_focus_owner()
	for bait_id: String in _bait_buttons:
		_refresh_bait_button(_bait_buttons[bait_id], bait_id)
	for rod_id: String in _rod_buttons:
		var button: Button = _rod_buttons[rod_id]
		var equipped: bool = _game_state.equipped_rod_id == rod_id
		var owned: bool = _game_state.has_rod(rod_id)
		var price := int(EquipmentRegistry.get_rod_entry(rod_id).get("price", 0))
		var affordable: bool = _game_state.money >= price
		var icon := UISkin.MENU_LOCK_ICON if price <= 0 else UISkin.MENU_COINS_ICON
		UISkin.menu_icon(button, UISkin.MENU_PLAY_ICON if owned else icon, 20)
		button.disabled = equipped or (not owned and (price <= 0 or not affordable))
		_gerson_shop.refresh_equipped(button, equipped)
		if equipped:
			button.text = tr("equipped")
		elif owned:
			button.text = tr("equip")
		elif price <= 0:
			button.text = tr("ui_shop_rod_story_reward")
		elif not affordable:
			button.text = "%s · %d" % [tr("not_enough_money"), price]
		else:
			button.text = tr("buy_for") % price
	if focused is Button and focused.disabled and _gerson_shop.is_ancestor_of(focused):
		_gerson_shop.focus_current_tab()

func create_bait_button(bait_id: String) -> Button:
	var button := Button.new()
	button.name = bait_id
	button.pressed.connect(_on_bait_button_pressed.bind(bait_id))
	_bait_buttons[bait_id] = button
	return button

func _refresh_bait_button(button: Button, bait_id: String) -> void:
	var owned: bool = _game_state.has_bait(bait_id)
	var offered: bool = _game_state.is_bait_offered(bait_id)
	var price := int(_game_state.BAIT_PRICES.get(bait_id, 0))
	var icon := UISkin.MENU_COINS_ICON if offered else UISkin.MENU_LOCK_ICON
	UISkin.menu_icon(button, UISkin.MENU_PLAY_ICON if owned else icon, 20)
	button.disabled = _game_state.current_bait == bait_id or (not owned and (not offered or _game_state.money < price))
	_gerson_shop.refresh_equipped(button, _game_state.current_bait == bait_id)
	if _game_state.current_bait == bait_id:
		button.text = tr("equipped")
	elif owned:
		button.text = tr("equip")
	elif not offered:
		var map_id: String = EquipmentRegistry.get_bait_entry(bait_id).get("required_map_id", "")
		var map_label: String = MapRegistry.get_map_metadata(map_id).get("display_name", "")
		button.text = tr("ui_shop_unlock_map") % map_label if not map_label.is_empty() else tr("equipment_unavailable")
	elif _game_state.money < price:
		button.text = "%s · %d" % [tr("not_enough_money"), price]
	else:
		button.text = tr("buy_for") % price

func _on_bait_button_pressed(bait_id: String) -> void:
	if current_modal != Modal.SHOP:
		return
	var owned: bool = _game_state.has_bait(bait_id)
	if bait_id == _game_state.current_bait or (not owned and not _game_state.is_bait_offered(bait_id)):
		return
	var price := 0 if owned else int(_game_state.BAIT_PRICES[bait_id])
	if _game_state.money < price:
		_show_shop_feedback(tr("not_enough_money"), 2.0)
		return
	var previous_bait: String = _game_state.current_bait
	if not owned:
		if not _game_state.unlock_bait(bait_id):
			return
		_game_state.money -= price
	else:
		_game_state.select_bait(bait_id)
	if not _save_manager.save_game():
		_game_state.select_bait(previous_bait)
		if not owned:
			_game_state.unlocked_baits.erase(bait_id)
			_game_state.money += price
		_show_shop_feedback(tr("ui_bait_save_failed"), 2.0)
		_refresh_shop()
		return
	_notify_equipment_changed()
	if not owned:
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
		Modal.FISH:
			_close_fish_inventory()
		Modal.OPTIONS:
			_close_options()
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
