extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("DIQUE_WATER_FAILED: " + message)

func settle() -> void:
	for i in range(6):
		await get_tree().process_frame

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	var scene := (load("res://scenes/FishingSpot.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await settle()
	var surface := scene.get_node("StableBackground/WaterSurfaceMotion") as DiqueWaterSurface
	check(surface.materials.size() == 3, "all water tiles animated")
	check(surface.water_clock > 0.0, "production clock advances")
	var reflection := surface.reflection_material
	check(reflection != null, "scene supplies the statue reflection material")
	for statue: Node in scene.get_node("StatuesParallax").get_children():
		if statue is Sprite2D:
			check(statue.material == reflection, "painted reflection shares the water clock: " + String(statue.name))
	check(is_equal_approx(float(reflection.get_shader_parameter("water_clock")), surface.water_clock), "reflection and surface share the same phase")
	for i in range(3):
		check(is_equal_approx(float(surface.materials[i].get_shader_parameter("edge_blend")), 0.0 if i == 0 else 0.06), "original tile blending preserved")
	var previous_clock := surface.water_clock
	get_tree().paused = true
	await settle()
	check(is_equal_approx(surface.water_clock, previous_clock), "clock freezes when paused")
	check(is_equal_approx(float(reflection.get_shader_parameter("water_clock")), previous_clock), "reflection freezes when paused")
	get_tree().paused = false
	surface.enabled = false
	await settle()
	check(is_equal_approx(surface.water_clock, previous_clock), "disabled clock stays still")
	check(is_zero_approx(float(surface.materials[0].get_shader_parameter("ripple_strength"))), "disable restores undistorted texture")
	check(is_zero_approx(float(reflection.get_shader_parameter("reflection_amplitude"))), "disable restores the painted reflection")
	surface.enabled = true
	var tile := scene.get_node("StableBackground/WaterBaseCenter") as Sprite2D
	var initial_transform := tile.global_transform
	var initial_boat_position: Vector2 = scene.boat.global_position
	await settle()
	check(tile.global_transform == initial_transform, "water geometry unchanged")
	check(scene.boat.global_position.is_equal_approx(initial_boat_position), "water does not move boat")
	if DisplayServer.get_name() != "headless":
		# Freeze production animation for A/B inspection; only shader clock changes.
		scene.process_mode = Node.PROCESS_MODE_DISABLED
		scene.get_node("UnderwaterAtmosphere").hide()
		surface.water_clock = 0.0
		surface._sync_materials()
		await settle()
		await RenderingServer.frame_post_draw
		var first := get_viewport().get_texture().get_image()
		first.save_png("res://.validation/dique-water-before.png")
		reflection.set_shader_parameter("water_clock", 2.0)
		await settle()
		await RenderingServer.frame_post_draw
		var reflected := get_viewport().get_texture().get_image()
		reflected.save_png("res://.validation/dique-statues-reflection.png")
		surface.water_clock = 2.0
		surface._sync_materials()
		await settle()
		await RenderingServer.frame_post_draw
		var second := get_viewport().get_texture().get_image()
		second.save_png("res://.validation/dique-water-after.png")
		var changed := 0
		var outside_changed := 0
		var reflection_changed := 0
		var reflection_outside := 0
		var inverse := tile.get_canvas_transform().affine_inverse()
		for y in range(0, second.get_height(), 4):
			for x in range(0, second.get_width(), 4):
				var world: Vector2 = inverse * Vector2(x, y)
				if first.get_pixel(x, y) != reflected.get_pixel(x, y):
					reflection_changed += 1
					if world.y <= 563.0 or world.y >= 707.0:
						reflection_outside += 1
				if first.get_pixel(x, y) != second.get_pixel(x, y):
					changed += 1
					if world.y < 540.0 or world.y > 812.0:
						outside_changed += 1
		check(changed > 30, "shader produces visible animated water")
		check(outside_changed == 0, "animation restricted to surface band")
		check(reflection_changed > 30 and reflection_outside == 0, "reflection moves within its band while the statues remain still")
		print("DIQUE_WATER_RENDER changed_samples=%d outside_band=%d" % [changed, outside_changed])
		print("DIQUE_REFLECTION_RENDER changed_samples=%d outside_band=%d" % [reflection_changed, reflection_outside])
		# Also inspect the final composition with the existing underwater light.
		scene.get_node("UnderwaterAtmosphere").show()
		await settle()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.validation/dique-water-composition.png")
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for player: AudioStreamPlayer in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await get_tree().create_timer(0.1, true).timeout
	scene.queue_free()
	await settle()
	print("DIQUE_WATER_OK" if failures == 0 else "DIQUE_WATER_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
