extends Control

const MAP_SELECTION_PANEL_SCENE: PackedScene = preload("res://scenes/MapSelectionPanel.tscn")
const TITLE_MUSIC: AudioStream = preload("res://assets/audio/music/growing_up_scott_buckley.mp3")
const TITLE_MUSIC_VOLUME_DB := -12.0

@onready var btn_new_game: Button = $VBox/BtnNewGame
@onready var btn_continue: Button = $VBox/BtnContinue
@onready var btn_maps: Button = $VBox/BtnMaps
@onready var btn_options: Button = $VBox/BtnOptions
@onready var btn_quit: Button = $VBox/BtnQuit

var _map_selection_panel: MapSelectionPanel
var _transition_in_progress: bool = false
var _keep_music_for_intro := false
var _presentation: Control
var _new_game_confirmation: ConfirmationDialog
var _quit_confirmation: ConfirmationDialog
var _options_panel: PanelContainer
var _options_status: Label
var _how_to_button: Button
var _how_to_guide

func _ready() -> void:
	theme = UISkin.THEME
	_build_presentation()
	btn_new_game.text = tr("new_game")
	btn_continue.text = tr("continue")
	btn_maps.text = tr("ui_maps")
	btn_options.text = tr("options")
	btn_quit.text = tr("quit")
	_refresh_save_actions()
	for button: Button in [btn_new_game, btn_continue, btn_maps, btn_options, btn_quit]:
		button.pressed.connect(AudioManager.play_ui_click)
	btn_new_game.pressed.connect(_on_new_game)
	btn_continue.pressed.connect(_on_continue)
	btn_maps.pressed.connect(_on_maps)
	btn_options.pressed.connect(_on_options)
	btn_quit.pressed.connect(_on_quit)
	_focus_primary()
	AudioManager.play_music(TITLE_MUSIC, "Music", TITLE_MUSIC_VOLUME_DB, 2.5)

func _exit_tree() -> void:
	if is_instance_valid(AudioManager) and not _keep_music_for_intro:
		AudioManager.stop_music("Music", 0.8)

func _on_new_game() -> void:
	if _transition_in_progress:
		return
	if SaveManager.has_save():
		_new_game_confirmation.popup_centered(Vector2i(640, 220))
		return
	_start_new_game()

func _start_new_game() -> void:
	_transition_in_progress = true
	_keep_music_for_intro = true
	SaveManager.delete_save()
	GameState.reset_new_game()
	if SceneTransition.change_to("res://scenes/Intro.tscn", _restore_transition) != OK:
		_restore_transition()

func _on_continue() -> void:
	if _transition_in_progress:
		return
	_transition_in_progress = true
	if not SaveManager.load_game():
		push_error("[Main] Falha ao carregar o save para continuar")
		_refresh_save_actions()
		_transition_in_progress = false
		return
	var route_error: Error = MapRegistry.route_to_map(get_tree(), GameState.current_map_id, _restore_transition)
	if route_error != OK:
		push_error(
			"[Main] Falha ao continuar para o mapa '%s': %s"
			% [GameState.current_map_id, error_string(route_error)]
		)
		_transition_in_progress = false

func _on_maps() -> void:
	if _transition_in_progress or _map_selection_panel != null:
		return
	_transition_in_progress = true
	if not SaveManager.load_game():
		push_error("[Main] Falha ao carregar o save para abrir mapas")
		_refresh_save_actions()
		_transition_in_progress = false
		return
	var panel: MapSelectionPanel = MAP_SELECTION_PANEL_SCENE.instantiate()
	_map_selection_panel = panel
	panel.selection_requested.connect(_on_map_selection_requested)
	panel.close_requested.connect(_on_map_selection_closed)
	add_child(panel)
	panel.populate()
	$VBox.visible = false
	_presentation.visible = false
	_transition_in_progress = false

func _on_map_selection_requested(map_id: String) -> void:
	if _transition_in_progress:
		return
	_transition_in_progress = true
	if _map_selection_panel != null:
		_map_selection_panel.set_interaction_enabled(false)
	if not MapRegistry.is_registered(map_id):
		_reject_map_selection(map_id, "registration")
		return
	if not GameState.is_map_available(map_id):
		_reject_map_selection(map_id, "unlock")
		return
	if not MapRegistry.has_routable_scene(map_id):
		_reject_map_selection(map_id, "routable_scene")
		return
	var previous_act: int = GameState.current_act
	var previous_map_id: String = GameState.current_map_id
	var previous_unlocked_map_ids: Array[String] = (
		GameState.unlocked_map_ids.duplicate()
	)
	if not GameState.select_map_destination(map_id):
		_reject_map_selection(map_id, "destination")
		return
	if not SaveManager.save_game():
		GameState.current_act = previous_act
		GameState.current_map_id = previous_map_id
		GameState.unlocked_map_ids.assign(previous_unlocked_map_ids)
		push_error("[Main] Falha ao salvar a seleção do mapa '%s'" % map_id)
		_restore_map_selection_interaction()
		return
	var route_error: Error = MapRegistry.route_to_map(get_tree(), map_id, _restore_map_selection_interaction)
	if route_error != OK:
		push_error(
			"[Main] Falha ao selecionar o mapa '%s': %s"
			% [map_id, error_string(route_error)]
		)
		_restore_map_selection_interaction()

func _reject_map_selection(map_id: String, stage: String) -> void:
	push_error("[Main] Seleção de mapa rejeitada map_id='%s' stage=%s" % [map_id, stage])
	_restore_map_selection_interaction()

func _restore_map_selection_interaction() -> void:
	_transition_in_progress = false
	if _map_selection_panel != null:
		_map_selection_panel.set_interaction_enabled(true)

func _restore_transition() -> void:
	_transition_in_progress = false
	_keep_music_for_intro = false
	_refresh_save_actions()
	_focus_primary()

func _on_map_selection_closed() -> void:
	if _transition_in_progress:
		return
	if _map_selection_panel != null:
		_map_selection_panel.queue_free()
		_map_selection_panel = null
	$VBox.visible = true
	_presentation.visible = true
	_refresh_save_actions()
	_focus_primary()

func _refresh_save_actions() -> void:
	var has_save: bool = SaveManager.has_save()
	btn_continue.disabled = not has_save
	btn_maps.disabled = not has_save
	btn_continue.visible = has_save
	btn_maps.visible = has_save
	btn_continue.theme_type_variation = &"Button"
	btn_new_game.theme_type_variation = &"SecondaryButton" if has_save else &"Button"
	btn_continue.icon = preload("res://assets/shared/ui/icons/play_v1.svg")
	btn_new_game.icon = preload("res://assets/shared/ui/icons/new_game_v1.svg")

func _on_options() -> void:
	_options_panel.visible = true
	$VBox.hide()
	_presentation.hide()
	(_options_panel.find_child("CloseOptions", true, false) as Button).grab_focus()

func _on_quit() -> void:
	if _transition_in_progress:
		return
	_quit_confirmation.title = ""
	_quit_confirmation.dialog_text = tr("ui_quit_confirm")
	_quit_confirmation.ok_button_text = tr("quit")
	_quit_confirmation.cancel_button_text = tr("ui_cancel_exit")
	_quit_confirmation.popup_centered(Vector2i(580, 170))
	_quit_confirmation.get_cancel_button().grab_focus()

func _confirm_quit() -> void:
	if _transition_in_progress:
		return
	_transition_in_progress = true
	AudioManager.play_ui_click()
	await get_tree().create_timer(AudioManager.MENU_CLICK.get_length()).timeout
	get_tree().quit()

func _focus_primary() -> void:
	(btn_continue if btn_continue.visible else btn_new_game).grab_focus()

func _build_presentation() -> void:
	var backdrop := UISkin.image(preload("res://assets/shared/ui/backgrounds/title_water_memory_v1.png"), Vector2.ZERO)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(backdrop)
	move_child(backdrop, 0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var animated_backdrop := TitleAnimatedBackground.new()
	add_child(animated_backdrop)
	move_child(animated_backdrop, 1)
	animated_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_presentation = Control.new()
	_presentation.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_presentation)
	move_child(_presentation, 2)
	var sidebar := Panel.new()
	sidebar.add_theme_stylebox_override("panel", UISkin.box(0.94, 20))
	sidebar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_presentation.add_child(sidebar)
	UISkin.place(sidebar, Rect2(64, 48, 520, 970))
	var logo := UISkin.image(preload("res://assets/shared/ui/brand/tempo_de_pesca_logo_v2.png"), Vector2.ZERO)
	_presentation.add_child(logo)
	UISkin.place(logo, Rect2(80, 65, 488, 283))
	var tagline := Label.new()
	tagline.text = tr("ui_tagline")
	tagline.set_meta("translation_key", "ui_tagline")
	tagline.add_theme_font_size_override("font_size", 24)
	_presentation.add_child(tagline)
	UISkin.place(tagline, Rect2(112, 341, 424, 40))
	var version := Label.new()
	version.text = tr("ui_alpha_version")
	version.set_meta("translation_key", "ui_alpha_version")
	version.add_theme_font_size_override("font_size", 20)
	_presentation.add_child(version)
	UISkin.place(version, Rect2(112, 950, 424, 40))
	$VBox/Title.hide()
	$VBox.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	$VBox.grow_horizontal = Control.GROW_DIRECTION_END
	$VBox.grow_vertical = Control.GROW_DIRECTION_END
	$VBox.add_theme_constant_override("separation", 20)
	$VBox.move_child(btn_continue, 0)
	_how_to_button = Button.new()
	_how_to_button.name = "HowToPlayButton"
	_how_to_button.icon = preload("res://assets/shared/ui/icons/how_to_play_v1.svg")
	_how_to_button.text = "How to Play" if TranslationServer.get_locale().begins_with("en") else "Como Jogar"
	$VBox.add_child(_how_to_button)
	$VBox.move_child(_how_to_button, btn_quit.get_index())
	_how_to_button.pressed.connect(_open_how_to_play)
	_how_to_guide = preload("res://scripts/HowToPlay.gd").new()
	add_child(_how_to_guide)
	_how_to_guide.closed.connect(_close_how_to_play)
	btn_maps.icon = preload("res://assets/shared/ui/icons/maps_v1.svg")
	btn_options.icon = preload("res://assets/shared/ui/icons/options_v1.svg")
	btn_quit.icon = preload("res://assets/shared/ui/icons/exit_v1.svg")
	for button: Button in [btn_new_game, btn_continue, btn_maps, btn_options, _how_to_button, btn_quit]:
		UISkin.secondary(button, 26)
		button.custom_minimum_size = Vector2(424, 64)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_constant_override("h_separation", 20)
		button.add_theme_constant_override("icon_max_width", 28)
		button.expand_icon = true
	_new_game_confirmation = ConfirmationDialog.new()
	_new_game_confirmation.title = tr("new_game")
	_new_game_confirmation.dialog_text = tr("ui_replace_save")
	_new_game_confirmation.ok_button_text = tr("new_game")
	_new_game_confirmation.cancel_button_text = tr("back")
	_new_game_confirmation.confirmed.connect(AudioManager.play_ui_click)
	_new_game_confirmation.canceled.connect(AudioManager.play_ui_click)
	_new_game_confirmation.confirmed.connect(_start_new_game)
	_new_game_confirmation.canceled.connect(_focus_primary)
	add_child(_new_game_confirmation)
	_quit_confirmation = ConfirmationDialog.new()
	UISkin.exit_confirmation(_quit_confirmation)
	_quit_confirmation.confirmed.connect(_confirm_quit)
	_quit_confirmation.canceled.connect(AudioManager.play_ui_click)
	_quit_confirmation.canceled.connect(btn_quit.grab_focus)
	add_child(_quit_confirmation)
	_build_options()
	resized.connect(_layout_presentation)
	_layout_presentation()

func _layout_presentation() -> void:
	var factor := minf(size.x / 1920.0, size.y / 1080.0)
	var origin := (size - Vector2(1920, 1080) * factor) * 0.5
	_presentation.position = origin
	_presentation.scale = Vector2.ONE * factor
	$VBox.scale = Vector2.ONE * factor
	$VBox.position = origin + Vector2(112, 416) * factor
	$VBox.size = Vector2(424, 0)
	if _options_panel != null:
		_options_panel.position = (size - _options_panel.size) * 0.5

func _build_options() -> void:
	_options_panel = PanelContainer.new()
	_options_panel.custom_minimum_size = Vector2(600, 540)
	add_child(_options_panel)
	var content := VBoxContainer.new()
	_options_panel.add_child(content)
	var heading := Label.new()
	heading.text = tr("options")
	heading.set_meta("translation_key", "options")
	UISkin.title(heading)
	content.add_child(heading)
	for bus: String in ["Music", "SFX"]:
		var audio_label := Label.new()
		audio_label.text = tr("ui_music" if bus == "Music" else "ui_effects")
		audio_label.set_meta("translation_key", "ui_music" if bus == "Music" else "ui_effects")
		content.add_child(audio_label)
		var slider := HSlider.new()
		slider.name = bus + "Volume"
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.01
		slider.value = AudioManager.get_preferred_level(bus)
		slider.custom_minimum_size.y = 40
		slider.value_changed.connect(_set_audio_level.bind(bus))
		content.add_child(slider)
	var label := Label.new()
	label.text = tr("ui_language")
	label.set_meta("translation_key", "ui_language")
	content.add_child(label)
	var language := OptionButton.new()
	language.name = "LanguageSelect"
	language.add_item("Português")
	language.add_item("English")
	language.select(1 if TranslationServer.get_locale().begins_with("en") else 0)
	language.item_selected.connect(_select_language)
	content.add_child(language)
	_options_status = Label.new()
	_options_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_options_status.hide()
	content.add_child(_options_status)
	var close := Button.new()
	close.name = "CloseOptions"
	close.text = tr("back")
	close.set_meta("translation_key", "back")
	close.pressed.connect(_close_options)
	content.add_child(close)
	_options_panel.hide()

func _close_options() -> void:
	AudioManager.play_ui_click()
	_options_panel.hide()
	$VBox.show()
	_presentation.show()
	_focus_primary()

func _select_language(index: int) -> void:
	AudioManager.play_ui_click()
	var error := Localization.set_language("pt_BR" if index == 0 else "en")
	_refresh_translations()
	_options_status.text = tr("ui_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _set_audio_level(value: float, bus: String) -> void:
	var error := AudioManager.set_preferred_level(bus, value)
	_options_status.text = tr("ui_audio_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _refresh_translations() -> void:
	_how_to_button.text = "How to Play" if TranslationServer.get_locale().begins_with("en") else "Como Jogar"
	btn_new_game.text = tr("new_game")
	btn_continue.text = tr("continue")
	btn_maps.text = tr("ui_maps")
	btn_options.text = tr("options")
	btn_quit.text = tr("quit")
	_new_game_confirmation.dialog_text = tr("ui_replace_save")
	_new_game_confirmation.title = tr("new_game")
	_new_game_confirmation.ok_button_text = tr("new_game")
	_new_game_confirmation.cancel_button_text = tr("back")
	_translate_children(self)

func _open_how_to_play() -> void:
	if _transition_in_progress:
		return
	AudioManager.play_ui_click()
	$VBox.hide()
	_how_to_guide.open_guide()

func _close_how_to_play() -> void:
	$VBox.show()
	_how_to_button.grab_focus()

func _translate_children(parent: Node) -> void:
	for child: Node in parent.get_children():
		if child.has_meta("translation_key"):
			child.set("text", tr(String(child.get_meta("translation_key"))))
		_translate_children(child)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _options_panel.visible:
		_close_options()
		get_viewport().set_input_as_handled()
