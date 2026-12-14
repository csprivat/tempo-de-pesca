extends Node

var failures := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	if DisplayServer.get_name() == "headless":
		# The dummy display defaults to 64x64 even with --resolution.
		get_tree().root.size = Vector2i(1280, 720) if "--720p" in OS.get_cmdline_user_args() else Vector2i(1920, 1080)
		await get_tree().process_frame
	GameState.reset_new_game()
	if "--act1" in OS.get_cmdline_user_args():
		await _run_boat()
		_finish()
		return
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
	var rig: ItacimirimCameraController = scene.get_node("Arthur/CameraRig")
	for fish: FishAI in scene.fishing.encounter_controller.get_active_fish():
		fish.set_meta("bite_retry_after_msec", 2147483647)
	var bait_id := "isca_fundo" if act3 else "minhoca"
	GameState.unlock_bait(bait_id)
	GameState.select_bait(bait_id)
	await _capture("navigation", scene)
	var navigation_bottom := _visible_world_rect(scene.camera).end.y
	scene.fishing.request_aim()
	await _check_transition(scene.camera, navigation_bottom, rig.interacted_navigation_bottom_y, "shore to aim")
	await get_tree().create_timer(rig.transition_duration + 0.25).timeout
	await _capture("aim", scene)
	var aim_bottom := _visible_world_rect(scene.camera).end.y
	scene.fishing.cast_power = GameState.get_rod_power() * 0.55
	scene.fishing._start_cast()
	await _check_transition(scene.camera, aim_bottom, rig.get_fishing_limit_bottom(), "aim to fishing")
	await get_tree().create_timer(1.6).timeout
	await _capture("fishing", scene)
	await _check_lure_at_bottom(scene, bait_id)
	var fishing_bottom := _visible_world_rect(scene.camera).end.y
	scene.fishing.cancel_fishing()
	await _check_transition(scene.camera, fishing_bottom, rig.interacted_navigation_bottom_y, "fishing to shore")
	await get_tree().create_timer(rig.transition_duration + 0.25).timeout
	await _capture("return", scene)
	if not act3:
		GameState.unlock_bait("plug_costeiro")
		GameState.select_bait("plug_costeiro")
		scene.fishing.controller.set_facing_left(true)
		scene.fishing.request_aim()
		scene.fishing.cast_power = GameState.get_rod_power() * 0.55
		scene.fishing._start_cast()
		await get_tree().create_timer(1.8).timeout
		await _check_lure_at_bottom(scene, "plug_costeiro")
	scene.queue_free()
	await get_tree().process_frame
	scene = packed.instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await _capture("navigation", scene)
	_finish()

func _finish() -> void:
	print("ACT2_CAMERA_PROBE_OK" if failures == 0 else "ACT2_CAMERA_PROBE_FAILED")
	get_tree().quit(failures)

func _run_boat() -> void:
	var scene := (load("res://scenes/FishingSpot.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	scene.set_physics_process(false)
	var camera: Camera2D = scene.camera
	var start_y := _visible_world_rect(camera).get_center().y
	await _save_capture("navigation", scene)
	scene._enter_phase(scene.Phase.AIM)
	await get_tree().create_timer(0.15).timeout
	var tween: Tween = scene._camera_tween
	var in_progress_zoom := camera.zoom.x
	var in_progress_y := _visible_world_rect(camera).get_center().y
	_check(in_progress_zoom > 1.0 and in_progress_zoom < 1.8, "Dique zoom moves smoothly toward fishing")
	_check(in_progress_y > start_y and in_progress_y < scene.CAMERA_FISHING_Y, "Dique camera has an intermediate view")
	await _save_capture("aim_transition", scene)
	scene.cast_power = GameState.get_rod_power() * 0.15
	scene._do_cast()
	_check(scene._camera_tween == tween, "Dique cast keeps the active camera transition")
	for step in range(600):
		if scene.current_phase != scene.Phase.CAST:
			break
		scene._process_cast(1.0 / 60.0)
	_check(scene._camera_tween == tween, "Dique water contact keeps the active camera transition")
	await get_tree().create_timer(0.85).timeout
	_check(camera.zoom.is_equal_approx(scene.CAMERA_FISHING_ZOOM), "Dique reaches its original fishing zoom")
	for fish: FishAI in scene.fish_in_scene:
		fish.set_meta("bite_retry_after_msec", 2147483647)
	Input.action_press("afundar_isca")
	for step in range(1200):
		if scene.current_phase != scene.Phase.WAIT or scene.hook_position.y >= scene.MAX_HOOK_Y - 0.01:
			break
		scene._process_wait(1.0 / 60.0)
	Input.action_release("afundar_isca")
	var view := _visible_world_rect(camera)
	var lure: Vector2 = scene.get_bait_contact_global_position()
	_check(scene.current_phase == scene.Phase.WAIT and scene.hook_position.y >= scene.MAX_HOOK_Y - 0.01, "Dique lure reaches the depth limit")
	_check(view.grow(-12.0).has_point(lure), "Dique lure stays inside the actual camera view")
	print("CAMERA_TACKLE dique center=", view.get_center(), " tackle=", lure, " clearance=", view.end.y - lure.y)
	await _save_capture("bottom_minhoca", scene)
	scene._enter_phase(scene.Phase.NAVIGATE)
	await get_tree().create_timer(0.2).timeout
	_check(camera.zoom.x > 1.0 and camera.zoom.x < 1.8, "Dique zoom moves smoothly back to navigation")
	await get_tree().create_timer(0.75).timeout
	_check(camera.zoom.is_equal_approx(scene.CAMERA_NAVIGATION_ZOOM), "Dique restores its navigation view")
	await _save_capture("return", scene)
	scene.queue_free()
	await get_tree().process_frame

func _visible_world_rect(camera: Camera2D) -> Rect2:
	var view_size := get_viewport().get_visible_rect().size / camera.zoom
	return Rect2(camera.get_screen_center_position() - view_size * 0.5, view_size)

func _check_transition(camera: Camera2D, start: float, target: float, label: String) -> void:
	var previous := start
	var direction := signf(target - start)
	for i in range(5):
		await get_tree().create_timer(0.05).timeout
		var current := _visible_world_rect(camera).end.y
		_check((current - previous) * direction >= -1.0, label + " moves in one direction")
		_check(absf(current - previous) < absf(target - start) * 0.6, label + " has no abrupt jump")
		previous = current
	_check((previous - start) * direction > 2.0 and (target - previous) * direction > 2.0, label + " has an intermediate view")
	print("CAMERA_TRANSITION ", label, " start=", start, " intermediate=", previous, " target=", target)

func _check_lure_at_bottom(scene: Node, bait_id: String) -> void:
	var fishing: ArthurFishingFoundation = scene.fishing
	for tick in range(600):
		if fishing.current_phase != ArthurFishingFoundation.Phase.CAST:
			break
		fishing._process_cast(1.0 / 60.0)
	var limit_y := fishing.get_valid_terminal_endpoint_rect().end.y
	for tick in range(1200):
		if fishing.current_phase != ArthurFishingFoundation.Phase.WAIT or fishing.lure_position.y >= limit_y - 0.01:
			break
		fishing._process_wait_with_reel(1.0 / 60.0, false, 1.0)
	_check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT and fishing.lure_position.y >= limit_y - 0.01, bait_id + " reaches the bed")
	var view := _visible_world_rect(scene.camera)
	var tackle := fishing.equipment_rig.get_bait_contact_global_position()
	var line_end := fishing.get_line_terminal_attachment_global_position()
	var floor_y := fishing._get_lure_environment_bottom_y()
	_check(floor_y - tackle.y >= 0.0 and floor_y - tackle.y <= 13.0, bait_id + " stays close to the bed")
	_check(view.grow(-12.0).has_point(tackle) and view.grow(-12.0).has_point(line_end), bait_id + " tackle stays visible in the actual camera view")
	print("CAMERA_TACKLE ", bait_id, " center=", view.get_center(), " view_bottom=", view.end.y, " tackle=", tackle, " clearance=", view.end.y - tackle.y)
	await _capture("bottom_" + bait_id, scene)

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _capture(label: String, scene: Node) -> void:
	var camera: Camera2D = scene.camera
	camera.force_update_scroll()
	var bottom := _visible_world_rect(camera).end.y
	var water: Node2D = scene.get_node("Underwater")
	var rig: ItacimirimCameraController = scene.get_node("Arthur/CameraRig")
	print("CAMERA ", scene.name, " ", label, " bottom=", bottom, " underwater=", water.visible)
	var fishing_view := label == "fishing" or label.begins_with("bottom_")
	if fishing_view and scene.name == &"Itacimirim":
		var view_height := get_viewport().get_visible_rect().size.y / camera.zoom.y
		var underwater_fraction := (bottom - 1080.0) / view_height
		if underwater_fraction < 0.43 or bottom > 1580.1:
			failures += 1
			push_error("Fishing view must show a larger submerged field within scenery bounds")
	var boundary := rig.navigation_bottom_y if label == "navigation" else rig.interacted_navigation_bottom_y
	if not fishing_view and (bottom > boundary + 0.1 or water.visible != (label != "navigation")):
		failures += 1
		push_error("Incorrect navigation camera state: " + label)
	if label in ["aim", "return"] and bottom <= rig.navigation_bottom_y:
		failures += 1
		push_error("Partial underwater view missing: " + label)
	await _save_capture(label, scene)

func _save_capture(label: String, scene: Node) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/act2_camera"))
		var size := DisplayServer.window_get_size()
		get_viewport().get_texture().get_image().save_png("res://.validation/act2_camera/%s_%dx%d_%s.png" % [scene.name, size.x, size.y, label])
