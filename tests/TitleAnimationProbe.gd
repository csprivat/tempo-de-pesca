extends Node

const OUTPUT := "res://.validation/title_animation"
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("TITLE_ANIMATION_FAILED: " + label)

func settle() -> void:
	for i in range(6):
		await get_tree().process_frame

func capture(path: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	get_viewport().get_texture().get_image().save_png(OUTPUT.path_join(path))

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
	await settle()
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	get_tree().root.add_child(main)
	await settle()
	var backdrop := main.get_node("TitleAnimatedBackground") as TitleAnimatedBackground
	check(backdrop.player.is_playing() and backdrop.player.sprite_frames.get_animation_loop(&"water"), "complete background starts and loops")
	check(backdrop.player.sprite_frames.get_frame_count(&"water") == 97, "all 97 source frames used")
	check(is_equal_approx(backdrop.player.sprite_frames.get_animation_speed(&"water"), 24.0), "original video rate preserved")
	check(backdrop.player.material == null and backdrop.player.modulate.a == 1.0, "opaque normal blending")
	var first_texture := backdrop.player.sprite_frames.get_frame_texture(&"water", 0) as AtlasTexture
	var atlas_image := first_texture.atlas.get_image()
	if atlas_image.is_compressed():
		atlas_image.decompress()
	var first_image := atlas_image.get_region(Rect2i(first_texture.region))
	if first_image.is_compressed():
		first_image.decompress()
	check(first_image.get_size() == Vector2i(2256, 1680), "upscaled frames are used by the game")
	check(first_image.detect_alpha() == Image.ALPHA_NONE, "frame preserves entire opaque scene")
	check(backdrop.clip_contents and backdrop.mouse_filter == Control.MOUSE_FILTER_IGNORE, "overlay cannot intercept menu input")
	check(is_equal_approx(backdrop.player.scale.x, backdrop.player.scale.y), "source aspect ratio preserved")
	check(backdrop.player.scale.x * 2256 >= backdrop.size.x - 0.1 and backdrop.player.scale.y * 1680 >= backdrop.size.y - 0.1, "complete image covers viewport")
	check(main.get_child(0) is TextureRect and main.get_child(1) == backdrop, "static fallback behind animation")
	backdrop.hide()
	await capture("00_title_static_base.png")
	backdrop.show()
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var first_frame := backdrop.player.frame
	await capture("01_title_animated_1080.png")
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	check(first_frame != backdrop.player.frame, "animation frames advance")
	print("TITLE_TEXTURE_MEMORY_BYTES=", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)))
	main.btn_options.pressed.emit()
	check(main._options_panel.visible and backdrop.player.is_playing(), "options preserve animated background")
	main._close_options()
	check(main.btn_new_game.has_focus() or main.btn_continue.has_focus(), "closing options restores primary focus")
	await get_tree().create_timer(3.2).timeout
	check(backdrop.player.is_playing(), "background continues beyond first complete cycle")
	await capture("02_title_after_loop_1080.png")
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await settle()
	await capture("03_title_animated_720.png")
	main.queue_free()
	await settle()
	check(not is_instance_valid(backdrop), "spritesheet releases with title scene")
	await get_tree().create_timer(1.0).timeout
	print("TITLE_ANIMATION_OK" if failures == 0 else "TITLE_ANIMATION_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
