extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	var background: Node2D = scene.get_node("StableBackground")
	var paths := ["StableBackground/SkyLeft", "StableBackground/CityArtwork", "StableBackground/ShoreLeft", "CornerForeground/ForegroundLeft"]
	var previous: Array[Vector2] = []
	for x: float in [960.0, 1920.0, 2880.0]:
		scene.boat.position.x = x
		scene.camera.force_update_scroll()
		scene.camera.reset_smoothing()
		await get_tree().create_timer(0.15).timeout
		var current: Array[Vector2] = []
		for path: String in paths:
			var item: Node2D = scene.get_node(path)
			current.append(item.get_global_transform_with_canvas().origin)
		if not previous.is_empty():
			for i in range(3):
				assert(absf(current[i].x - previous[i].x) < absf(current[i + 1].x - previous[i + 1].x), "nearer scenery moves faster than farther scenery")
		previous = current
		var camera_center: Vector2 = scene.camera.get_screen_center_position()
		var half_width: float = get_viewport().get_visible_rect().size.x / scene.camera.zoom.x * 0.5
		var sky_left: Sprite2D = background.get_node("SkyLeft")
		var sky_right: Sprite2D = background.get_node("SkyRight")
		var city: Sprite2D = background.get_node("CityArtwork")
		assert(sky_left.position.x - 1024 <= camera_center.x - half_width)
		assert(sky_right.position.x + 1024 >= camera_center.x + half_width)
		assert(is_equal_approx(sky_left.position.x + 1024, sky_right.position.x - 1024), "sky seam remains closed")
		assert(city.position.x - city.texture.get_width() * city.scale.x / 2 <= camera_center.x - half_width)
		assert(city.position.x + city.texture.get_width() * city.scale.x / 2 >= camera_center.x + half_width)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.validation/dique_parallax"))
			get_viewport().get_texture().get_image().save_png("res://.validation/dique_parallax/%d.png" % int(x))
	print("DIQUE_PARALLAX_OK")
	get_tree().quit()
