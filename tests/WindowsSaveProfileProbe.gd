extends SceneTree

const LEGACY_SAVE := "user://act_1_save.json"
const PROFILE_RESOURCE := "res://windows_save_profile.id"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.validation/") or arguments.size() != 1:
		_fail("Use an isolated .validation profile and pass first, resume or second.")
		return
	var saves = root.get_node("SaveManager")
	var game = root.get_node("GameState")
	if not OS.has_feature("windows_distribution") or not saves._save_profile_valid:
		_fail("Windows package has no valid export profile.")
		return
	var mode := arguments[0]
	if mode not in ["first", "resume", "second"]:
		_fail("Unknown probe mode.")
		return
	if mode == "first":
		game.money = 731
		if not saves._write_text_file(LEGACY_SAVE, JSON.stringify(saves._build_save_data())):
			_fail("Could not seed a legacy save.")
			return
		game.reset_new_game()
	if mode == "resume":
		if not saves.has_save() or not saves.load_game() or game.money != 843:
			_fail("Progress from this export did not resume.")
			return
	else:
		var menu = load("res://scenes/Main.tscn").instantiate()
		root.add_child(menu)
		var fresh: bool = not saves.has_save() and not saves.load_game() and game.money == 0 and game.current_act == 1
		fresh = fresh and menu.btn_new_game.visible and not menu.btn_continue.visible and not menu.btn_maps.visible
		menu.queue_free()
		await process_frame
		if not fresh:
			_fail("Fresh export inherited progress or displayed Continue.")
			return
		if mode == "first":
			game.money = 842
			if not saves.save_game():
				_fail("Could not create the first save in this export.")
				return
			game.money = 843
			if not saves.save_game():
				_fail("Could not replace the first save and create its backup.")
				return
	var legacy: Dictionary = saves._read_valid_save(LEGACY_SAVE)
	if int(legacy.get("coins", 0)) != 731:
		_fail("Legacy save unexpectedly changed.")
		return
	print("WINDOWS_SAVE_PROFILE_OK ", mode, " ", FileAccess.get_file_as_string(PROFILE_RESOURCE).strip_edges())
	quit()

func _fail(reason: String) -> void:
	push_error(reason)
	quit(1)
