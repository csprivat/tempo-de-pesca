extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if ".validation" not in OS.get_user_data_dir():
		push_error("Use an isolated validation profile")
		get_tree().quit(1)
		return
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	var groups := scene.get_node("Underwater/CardumesOrnamentais")
	var origins: Array[Vector2] = []
	for group: Node2D in groups.get_children():
		origins.append(group.global_position)
		assert(group.get("_members").size() == 7)
	scene.get_node("Underwater").show()
	var rig := scene.player.get_node("CameraRig")
	rig.set_process(false)
	rig.set_physics_process(false)
	scene.camera.position_smoothing_enabled = false
	scene.camera.limit_bottom = 1600
	scene.camera.global_position = Vector2(1960, 1060)
	scene.camera.zoom = Vector2(1.0, 1.0)
	scene.camera.force_update_scroll()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://.validation/act3/visual")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir.path_join("pituacu_cardumes_camera.png"))
	var before: float = groups.get_child(1).get("_elapsed")
	await get_tree().create_timer(0.3).timeout
	assert(float(groups.get_child(1).get("_elapsed")) > before)
	scene.camera.global_position = Vector2(2300, 1250)
	scene.camera.zoom = Vector2(1.6, 1.6)
	scene.camera.force_update_scroll()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("pituacu_cardumes_zoom.png"))
	for index in range(groups.get_child_count()):
		assert((groups.get_child(index) as Node2D).global_position.is_equal_approx(origins[index]))
	print("PITUACU_ORNAMENTAL_PROBE_OK")
	get_tree().quit()
