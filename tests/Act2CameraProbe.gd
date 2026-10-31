extends Node

var failures := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	var act3 := "--act3" in OS.get_cmdline_user_args()
	if act3:
		GameState.complete_act("act_2")
	GameState.select_map_destination("pituacu" if act3 else "itacimirim")
	var packed: PackedScene = load("res://scenes/Pituacu.tscn" if act3 else "res://scenes/Itacimirim.tscn")
	var scene = packed.instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await _capture("navigation", scene)
	scene.fishing.request_aim()
	await get_tree().create_timer(0.8).timeout
	await _capture("aim", scene)
	scene.fishing.cast_power = GameState.get_rod_power() * 0.55
	scene.fishing._start_cast()
	await get_tree().create_timer(1.6).timeout
	await _capture("fishing", scene)
	scene.fishing.cancel_fishing()
	await get_tree().process_frame
	await _capture("return", scene)
	scene.queue_free()
	await get_tree().process_frame
	scene = packed.instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await _capture("navigation", scene)
	print("ACT2_CAMERA_PROBE_OK" if failures == 0 else "ACT2_CAMERA_PROBE_FAILED")
	get_tree().quit(failures)

func _capture(label: String, scene: Node) -> void:
	var camera: Camera2D = scene.camera
	camera.force_update_scroll()
	var bottom := camera.get_screen_center_position().y + get_viewport().get_visible_rect().size.y / camera.zoom.y * 0.5
	var water: Node2D = scene.get_node("Underwater")
	var rig: ItacimirimCameraController = scene.get_node("Arthur/CameraRig")
	print("CAMERA ", scene.name, " ", label, " bottom=", bottom, " underwater=", water.visible)
	if label == "fishing" and scene.name == &"Itacimirim":
		var view_height := get_viewport().get_visible_rect().size.y / camera.zoom.y
		var underwater_fraction := (bottom - 1080.0) / view_height
		if underwater_fraction < 0.43 or bottom > 1580.1:
			failures += 1
			push_error("Fishing view must show a larger submerged field within scenery bounds")
	var boundary := rig.navigation_bottom_y if label == "navigation" else rig.interacted_navigation_bottom_y
	if label != "fishing" and (bottom > boundary + 0.1 or water.visible != (label != "navigation")):
		failures += 1
		push_error("Incorrect navigation camera state: " + label)
	if label in ["aim", "return"] and bottom <= rig.navigation_bottom_y:
		failures += 1
		push_error("Partial underwater view missing: " + label)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/act2_camera"))
		var size := DisplayServer.window_get_size()
		get_viewport().get_texture().get_image().save_png("res://.validation/act2_camera/%s_%dx%d_%s.png" % [scene.name, size.x, size.y, label])
