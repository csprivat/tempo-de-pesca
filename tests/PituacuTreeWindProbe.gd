extends Node

const OUTPUT := "res://.validation/act3/tree_wind"
var failures := 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("TREE_WIND_CHECK_FAILED: " + message)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	var tree := scene.get_node("SurfaceArt/PlayableBankTree/PauBrasil") as Sprite2D
	tree.set_process(false)
	var anchor := tree.get_node("SnagAnchor") as Marker2D
	var transform_before := tree.global_transform
	var anchor_before := anchor.global_position
	var texture_before := tree.texture
	check(tree.texture.get_image().get_width() == tree.texture.get_width(), "source image resolution preserved")
	check(tree.material == null, "no UV displacement shader on original tree")
	check(tree.get_node("FolhagemInterna") != null and tree.get_node("FolhasFrontais") != null, "two independent leaf layers")
	check(tree.wind_groups.size() == 14 and tree.leaf_pivots.size() == 70, "clusters match user-marked canopy regions")
	for seconds in [0.0, 4.0, 8.0, 12.0, 20.0]:
		tree.set("_elapsed", seconds)
		tree._process(0.0)
		check(tree.global_transform == transform_before and anchor.global_position == anchor_before, "tree geometry and snag attachment remain fixed")
		check(tree.texture == texture_before, "original tree art retained")
		for entry: Dictionary in tree.leaf_pivots:
			check(entry.node.position == entry.origin and entry.sprite.scale == entry.scale, "leaves keep anchored stems and rigid shapes")
			var shader_offset: Vector2 = entry.material.get_shader_parameter("wind_offset")
			var tree_offset: Vector2 = (shader_offset * entry.scale).rotated(entry.angle)
			check(tree_offset.is_equal_approx(tree.wind_groups[entry.group].offset), "all leaf tips in group follow same wind displacement")
			check(entry.node.rotation == entry.angle, "no independent leaf rotation")
		check(tree.wind_groups[0].offset.x >= 0.0 and tree.wind_groups[5].offset.x >= 0.0, "shared breeze direction")

	var held: float = tree.get("_elapsed")
	tree.set_process(true)
	get_tree().paused = true
	await get_tree().create_timer(0.15, true).timeout
	check(tree.get("_elapsed") == held, "wind clock pauses with gameplay")
	get_tree().paused = false
	tree.set_process(false)
	scene.player.position.x = 1084.0
	await get_tree().create_timer(0.8).timeout
	scene.camera.zoom *= 1.0
	await get_tree().process_frame
	check(tree.global_transform == transform_before, "camera and zoom do not move tree")
	if DisplayServer.get_name() != "headless":
		await _render_comparison(tree)
	scene.queue_free()
	await get_tree().process_frame
	print("PITUACU_TREE_WIND_OK" if failures == 0 else "PITUACU_TREE_WIND_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func _render_comparison(source: Sprite2D) -> void:
	var dir := ProjectSettings.globalize_path(OUTPUT)
	DirAccess.make_dir_recursive_absolute(dir.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(dir.path_join("game_frames"))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join("in_game.png"))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(800, 800)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var plate := Sprite2D.new()
	plate.texture = source.texture
	plate.position = Vector2(400, 390)
	plate.scale = Vector2.ONE * 0.51
	plate.set_script(load("res://scripts/PituacuTreeWind.gd"))
	viewport.add_child(plate)
	plate.set_process(false)
	var baseline: Image
	var moving: Image
	for frame in range(81):
		# The first still is the original artwork; preview then runs at normal speed.
		plate.set("_elapsed", 0.0 if frame == 0 else 4.0 + frame * 0.1)
		plate._process(0.0)
		source.set("_elapsed", 0.0 if frame == 0 else 4.0 + frame * 0.1)
		source._process(0.0)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var rendered := viewport.get_texture().get_image()
		if frame == 0:
			baseline = rendered
			rendered.save_png(dir.path_join("original.png"))
		else:
			rendered.save_png(dir.path_join("frames/frame%04d.png" % (frame - 1)))
			get_viewport().get_texture().get_image().save_png(dir.path_join("game_frames/frame%04d.png" % (frame - 1)))
		if frame == 60:
			moving = rendered
			rendered.save_png(dir.path_join("wind.png"))
	var crown_changes := 0
	var root_changes := 0
	var snag_changes := 0
	var roots_y := roundi(390 + source.texture.get_height() * 0.20 * 0.51)
	var snag_pixel := Vector2(400, 390) + Vector2(405, 20) * 0.51
	for y in range(800):
		for x in range(800):
			var a := baseline.get_pixel(x, y)
			var b := moving.get_pixel(x, y)
			var diff := absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) + absf(a.a - b.a)
			if diff > 0.012:
				if y > roots_y:
					root_changes += 1
				else:
					crown_changes += 1
				if Vector2(x, y).distance_to(snag_pixel) < 12.0:
					snag_changes += 1
	check(crown_changes > 100, "visible slow foliage motion rendered")
	check(root_changes == 0, "rendered roots remain pixel-identical")
	check(snag_changes == 0, "rendered snag branch remains pixel-identical")
	print("TREE_WIND_RENDER_DIFF crown=%d roots=%d snag=%d" % [crown_changes, root_changes, snag_changes])
	viewport.queue_free()
