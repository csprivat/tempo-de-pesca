extends SceneTree

func _initialize() -> void:
	var theme: Theme = load("res://assets/shared/ui/themes/tempo_de_pesca_v2.tres")
	assert(theme != null)
	assert(theme.default_font != null)
	assert(theme.has_stylebox("focus", "Button"))
	assert(theme.has_stylebox("normal", "SecondaryButton"))
	assert(theme.has_font("font", "Title"))
	for path: String in [
		"res://assets/shared/ui/brand/tempo_de_pesca_logo_v2.png",
		"res://assets/shared/ui/brand/tempo_de_pesca_compact_v2.svg",
		"res://assets/shared/ui/brand/tempo_de_pesca_symbol_v1.svg",
		"res://assets/shared/ui/brand/tempo_de_pesca_app_icon_v1.svg",
	]:
		assert(load(path) is Texture2D, path)
	for name: String in ["play", "pause", "back", "close", "check", "lock", "map", "rod", "fish", "coin", "float", "trophy"]:
		assert(load("res://assets/shared/ui/icons/%s_v1.svg" % name) is Texture2D)
	var body: Font = theme.default_font
	var title: Font = theme.get_font("font", "Title")
	for character: String in "ÁáÀàÂâÃãÉéÊêÍíÓóÔôÕõÚúÜüÇç0123456789":
		assert(body.has_char(character.unicode_at(0)), character)
		assert(title.has_char(character.unicode_at(0)), character)
	print("UI_FOUNDATION_RESOURCES_OK")
	quit()
