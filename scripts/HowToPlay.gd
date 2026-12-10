extends Control

const Motion = preload("res://scripts/UIMotion.gd")

signal closed

var _title: Label
var _columns: Array[Label] = []
var _headings: Array[Label] = []
var _back: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var guide_theme := UISkin.menu_theme().duplicate() as Theme
	guide_theme.set_color("font_color", "Label", UISkin.PAPER_INK)
	theme = guide_theme
	UISkin.scrim(self, UISkin.MENU_SCRIM)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UISkin.paper_menu_panel())
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -760
	panel.offset_right = 760
	panel.offset_top = -430
	panel.offset_bottom = 430
	add_child(panel)
	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 32)
	panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	margin.add_child(layout)
	_title = Label.new()
	UISkin.menu_title(_title, 40)
	_title.add_theme_color_override("font_color", UISkin.PAPER_INK)
	layout.add_child(_title)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 32)
	layout.add_child(columns)
	for i in range(2):
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 12)
		columns.add_child(column)
		var heading := Label.new()
		var bold_font := FontVariation.new()
		bold_font.base_font = preload("res://assets/shared/ui/fonts/signika_variable.ttf")
		bold_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
		heading.add_theme_font_override("font", bold_font)
		heading.add_theme_font_size_override("font_size", 24)
		column.add_child(heading)
		_headings.append(heading)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		label.add_theme_font_size_override("font_size", 23)
		label.add_theme_constant_override("line_spacing", 11)
		column.add_child(label)
		_columns.append(label)
	_back = Button.new()
	UISkin.paper_menu_command(_back)
	_back.custom_minimum_size.y = 56
	UISkin.menu_icon(_back, UISkin.MENU_BACK_ICON)
	_back.custom_minimum_size.x = 260
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(_close)
	layout.add_child(_back)
	hide()

func open_guide() -> void:
	var english := TranslationServer.get_locale().begins_with("en")
	_title.text = "How to Play" if english else "Como Jogar"
	_back.text = tr("back")
	_columns[0].text = ("KEYBOARD AND MOUSE\n\nMove / adjust aim   A / D or ← / →\n\nStart aiming   Space, ↑ or left click\n\nCast   Hold and release Space, ↑ or left click\n\nHook   Space, ↑, W or left click\n\nReel   Hold W or left click\n\nLower bait   Hold S or right click\n\nPause / back   Esc\n\nShop   L" if english else "TECLADO E MOUSE\n\nMover / ajustar mira   A / D ou ← / →\n\nIniciar mira   Espaço, ↑ ou clique esquerdo\n\nArremessar   Segure e solte Espaço, ↑ ou clique esquerdo\n\nFisgar   Espaço, ↑, W ou clique esquerdo\n\nRecolher   Segure W ou clique esquerdo\n\nAfundar isca   Segure S ou clique direito\n\nPausar / voltar   Esc\n\nLoja   L")
	_columns[1].text = ("XBOX CONTROLLER\n\nMove / adjust aim   Left stick or D-pad ← / →\n\nStart aiming   A\n\nCast   Hold and release A\n\nHook   A or press RT\n\nReel   Hold RT\n\nLower bait   Hold LT\n\nPause   Menu     Back   B\n\nShop   X\n\nMENU NAVIGATION\n\nChoose   Left stick or D-pad\nConfirm   A / Enter     Back   B / Esc" if english else "CONTROLE XBOX\n\nMover / ajustar mira   Analógico esquerdo ou direcional ← / →\n\nIniciar mira   A\n\nArremessar   Segure e solte A\n\nFisgar   A ou pressione RT\n\nRecolher   Segure RT\n\nAfundar isca   Segure LT\n\nPausar   Menu     Voltar   B\n\nLoja   X\n\nNAVEGAÇÃO NOS MENUS\n\nSelecionar   Analógico esquerdo ou direcional\nConfirmar   A / Enter     Voltar   B / Esc")
	for i in range(_columns.size()):
		var text := _columns[i].text.replace("\n\n", "\n")
		var first_break := text.find("\n")
		_headings[i].text = text.left(first_break)
		text = text.substr(first_break + 1)
		_columns[i].text = text.replace("     ", "\n").replace("   ", ": ")
	show()
	Motion.reveal(self)
	_back.grab_focus()

func _close() -> void:
	Motion.reset(self)
	hide()
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
