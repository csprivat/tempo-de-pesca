extends PanelContainer

signal closed
signal language_changed

const Motion = preload("res://scripts/UIMotion.gd")
var _options_status: Label
var _display_mode: OptionButton
var _content: VBoxContainer
var _close: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var options_theme := UISkin.menu_theme().duplicate() as Theme
	options_theme.set_color("font_color", "Label", UISkin.PAPER_INK)
	theme = options_theme
	add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	custom_minimum_size.x = 552
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	add_child(page)
	var content := VBoxContainer.new()
	_content = content
	content.add_theme_constant_override("separation", 8)
	var heading := Label.new()
	heading.text = tr("options")
	heading.set_meta("translation_key", "options")
	UISkin.menu_title(heading)
	heading.add_theme_color_override("font_color", UISkin.PAPER_INK)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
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
		_style_slider(slider)
		content.add_child(slider)
		_add_rule(content)
	var vibration_label := Label.new()
	vibration_label.text = tr("ui_vibration")
	vibration_label.set_meta("translation_key", "ui_vibration")
	content.add_child(vibration_label)
	var vibration_slider := HSlider.new()
	vibration_slider.name = "VibrationIntensity"
	vibration_slider.max_value = 1.0
	vibration_slider.step = 0.05
	vibration_slider.value = FishingHaptics.intensity
	vibration_slider.custom_minimum_size.y = 40
	vibration_slider.value_changed.connect(_set_vibration_intensity)
	_style_slider(vibration_slider)
	content.add_child(vibration_slider)
	_add_rule(content)
	var label := Label.new()
	label.text = tr("ui_language")
	label.set_meta("translation_key", "ui_language")
	content.add_child(label)
	var language := OptionButton.new()
	language.name = "LanguageSelect"
	UISkin.paper_menu_command(language)
	language.add_item("Português")
	language.add_item("English")
	language.select(1 if TranslationServer.get_locale().begins_with("en") else 0)
	language.item_selected.connect(_select_language)
	language.get_popup().visibility_changed.connect(_align_language_popup.bind(language), CONNECT_DEFERRED)
	content.add_child(language)
	_add_rule(content)
	var display_label := Label.new()
	display_label.set_meta("translation_key", "ui_display_mode")
	content.add_child(display_label)
	_display_mode = OptionButton.new()
	_display_mode.name = "DisplayMode"
	UISkin.paper_menu_command(_display_mode)
	_display_mode.add_item("")
	_display_mode.add_item("")
	_display_mode.item_selected.connect(_select_display_mode)
	_display_mode.get_popup().visibility_changed.connect(_align_language_popup.bind(_display_mode), CONNECT_DEFERRED)
	content.add_child(_display_mode)
	content.move_child(display_label, 0)
	content.move_child(_display_mode, 1)
	var display_rule := _add_rule(content)
	content.move_child(display_rule, 2)
	var motion_toggle := CheckButton.new()
	motion_toggle.name = "ReducedMotion"
	UISkin.paper_menu_command(motion_toggle)
	motion_toggle.text = tr("ui_reduce_motion")
	motion_toggle.set_meta("translation_key", "ui_reduce_motion")
	Motion.load_preferences()
	motion_toggle.button_pressed = Motion.reduced
	motion_toggle.toggled.connect(_set_reduced_motion)
	content.add_child(motion_toggle)
	_options_status = Label.new()
	_options_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_options_status.hide()
	page.add_child(_options_status)
	var close := Button.new()
	_close = close
	close.name = "CloseOptions"
	close.text = tr("back")
	UISkin.paper_menu_command(close)
	close.custom_minimum_size.y = 52
	UISkin.menu_icon(close, UISkin.MENU_BACK_ICON, 22)
	close.set_meta("translation_key", "back")
	close.pressed.connect(closed.emit)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(close)
	get_viewport().size_changed.connect(_center)
	resized.connect(_center)
	_refresh_labels()
	_center()
	hide()

func _align_language_popup(language: OptionButton) -> void:
	var popup := language.get_popup()
	if popup.visible and get_window().gui_embed_subwindows:
		var anchor := language.get_global_rect()
		var bottom := get_viewport_rect().end.y
		var y := anchor.end.y + 4.0
		if y + popup.size.y > bottom:
			y = maxf(0.0, anchor.position.y - popup.size.y - 4.0)
		popup.position = Vector2i(anchor.position.x, y)

func _select_language(index: int) -> void:
	AudioManager.play_ui_click()
	var error := Localization.set_language("pt_BR" if index == 0 else "en")
	_refresh_labels()
	language_changed.emit()
	_options_status.text = tr("ui_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _set_audio_level(value: float, bus: String) -> void:
	var error := AudioManager.set_preferred_level(bus, value)
	_options_status.text = tr("ui_audio_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _set_vibration_intensity(value: float) -> void:
	var error := FishingHaptics.set_intensity(value)
	_options_status.text = tr("ui_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _center() -> void:
	var available := get_viewport_rect().size
	size = Vector2(custom_minimum_size.x, minf(890.0, available.y - 48.0))
	position = (available - size) * 0.5

func open_panel() -> void:
	_display_mode.select(1 if DisplayPreferences.fullscreen else 0)
	show()
	_center()
	Motion.reveal(self)
	(find_child("CloseOptions", true, false) as Button).grab_focus()

func close_panel() -> void:
	Motion.reset(self)
	hide()

func _refresh_labels() -> void:
	for child: Node in _content.get_children():
		if child.has_meta("translation_key"):
			child.set("text", tr(String(child.get_meta("translation_key"))))
	(get_child(0).get_child(0) as Label).text = tr("options")
	_close.text = tr("back")
	_display_mode.set_item_text(0, tr("ui_windowed"))
	_display_mode.set_item_text(1, tr("ui_fullscreen"))

func _select_display_mode(index: int) -> void:
	var error := DisplayPreferences.set_fullscreen(index == 1)
	_display_mode.select(1 if DisplayPreferences.fullscreen else 0)
	_options_status.text = tr("ui_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK

func _set_reduced_motion(value: bool) -> void:
	var error := Motion.set_reduced(value)
	Motion.reset(self)
	_options_status.text = tr("ui_motion_preferences_failed") if error != OK else ""
	_options_status.visible = error != OK


func _add_rule(parent: Control) -> ColorRect:
	var rule := ColorRect.new()
	rule.color = Color("c7b997")
	rule.custom_minimum_size.y = 2
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rule)
	return rule

func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("c2b598")
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	var filled := track.duplicate() as StyleBoxFlat
	filled.bg_color = Color("6c8a79")
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", filled)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled)
	var handle := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	handle.fill(Color("8d7b60"))
	handle.fill_rect(Rect2i(2, 2, 20, 20), Color("fff4de"))
	slider.add_theme_icon_override("grabber", ImageTexture.create_from_image(handle))
	handle.fill(Color("356461"))
	handle.fill_rect(Rect2i(3, 3, 18, 18), Color("fff4de"))
	slider.add_theme_icon_override("grabber_highlight", ImageTexture.create_from_image(handle))
