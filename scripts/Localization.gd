extends Node

const PREFERENCES_PATH := "user://preferences.cfg"

func set_language(locale: String) -> Error:
	if locale not in ["pt_BR", "en"]:
		return ERR_INVALID_PARAMETER
	TranslationServer.set_locale(locale)
	var preferences := ConfigFile.new()
	preferences.load(PREFERENCES_PATH)
	preferences.set_value("interface", "locale", locale)
	return preferences.save(PREFERENCES_PATH)

func _ready() -> void:
	_load_translations()

func _load_translations() -> void:
	var file = FileAccess.open("res://translations/translations.csv", FileAccess.READ)
	if not file:
		push_error("[Localization] Não foi possível abrir translations.csv")
		return
	
	var header = file.get_csv_line()
	if header.size() < 3:
		push_error("[Localization] CSV inválido — precisa de 3 colunas: keys,pt_br,en")
		return
	
	# header[0] = "keys", header[1] = "pt_br", header[2] = "en"
	var pt_translation = Translation.new()
	pt_translation.locale = "pt_BR"
	
	var en_translation = Translation.new()
	en_translation.locale = "en"
	
	while not file.eof_reached():
		var row = file.get_csv_line()
		if row.size() < 3 or row[0] == "":
			continue
		pt_translation.add_message(row[0], row[1])
		en_translation.add_message(row[0], row[2])
	
	file.close()
	
	TranslationServer.add_translation(pt_translation)
	TranslationServer.add_translation(en_translation)
	var preferences := ConfigFile.new()
	var locale := "pt_BR"
	if preferences.load(PREFERENCES_PATH) == OK:
		var saved: Variant = preferences.get_value("interface", "locale", "pt_BR")
		if saved is String and saved in ["pt_BR", "en"]:
			locale = saved
	TranslationServer.set_locale(locale)
	print("[Localization] Traduções carregadas: PT-BR + EN")
