extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("ITACIMIRIM_OCEAN_FAILED: " + message)

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func snapshot(path: String) -> Image:
	await settle()
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	check(image.save_png(path) == OK, "snapshot saved")
	return image

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene := (load("res://scenes/Itacimirim.tscn") as PackedScene).instantiate() as ItacimirimEnvironment
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await settle()
	var ocean := scene.far_ocean as ItacimirimOceanSurface
	var clouds := scene.get_node("Surface/FarSkyOcean/Clouds") as Sprite2D
	check(clouds.texture.get_image().get_format() == Image.FORMAT_RGBA8, "cloud layer has real alpha")
	check(clouds.get_parent() == scene.far_sky, "clouds inherit sky parallax and fishing fade")
	check(clouds.cloud_clock > 0.0 and clouds.position.x > 0.0, "cloud drift advances")
	var cloud_clock: float = clouds.cloud_clock
	var cloud_position := clouds.position
	check(ocean != null and ocean.water_clock > 0.0, "ocean uses advancing pausable clock")
	check(ocean.material != scene.far_sky.material, "sky remains separate")
	check(bool(ocean.panorama_material.get_shader_parameter("panorama_base")), "underlying panorama keeps its sky visible")
	check(is_equal_approx(float(ocean.panorama_material.get_shader_parameter("water_clock")), ocean.water_clock), "underlying painted water shares animation clock")
	check(not scene.foam_left.visible and not scene.foam_right.visible, "translucent rock foam overlays disabled")
	var rock_position := scene.mid_coast.global_position
	var foam_left_offset := scene.foam_left.position - scene.mid_coast.position
	var foam_right_offset := scene.foam_right.position - scene.mid_coast.position
	var clock := ocean.water_clock
	get_tree().paused = true
	await settle()
	check(is_equal_approx(clock, ocean.water_clock), "pause freezes ocean")
	check(is_equal_approx(cloud_clock, clouds.cloud_clock), "pause freezes cloud clock")
	check(clouds.position == cloud_position, "pause freezes cloud position")
	get_tree().paused = false
	# Sample a complete long cycle without waiting three real minutes.
	clouds.set_process(false)
	for step in range(720):
		var previous: Vector2 = clouds.position
		clouds._process(0.25)
		check(absf(clouds.position.x) <= clouds.amplitude_pixels + 0.001, "cloud drift remains bounded")
		check(absf(clouds.position.x - previous.x) < 0.13, "cloud cycle has no jump")
		check(is_zero_approx(clouds.position.y), "clouds have no vertical bob")
	clouds.set_process(true)
	ocean.enabled = false
	await settle()
	check(is_equal_approx(clock, ocean.water_clock), "disabled effect freezes clock")
	check(is_zero_approx(float(ocean.ocean_material.get_shader_parameter("effect_strength"))), "disable restores painted water")
	ocean.enabled = true
	var player_position := scene.player.global_position
	var ground_position := (scene.get_node("PlayableGround") as Node2D).global_position
	await settle()
	check(scene.player.global_position.is_equal_approx(player_position), "player unmoved")
	check((scene.get_node("PlayableGround") as Node2D).global_position == ground_position, "ground remains fixed")
	check(scene.mid_coast.global_position == rock_position, "rocks remain fixed")
	check(scene.foam_left.position - scene.mid_coast.position == foam_left_offset, "left foam remains attached to rock")
	check(scene.foam_right.position - scene.mid_coast.position == foam_right_offset, "right foam remains attached to rock")
	if DisplayServer.get_name() != "headless":
		scene.process_mode = Node.PROCESS_MODE_DISABLED
		ocean.water_clock = 0.0
		ocean._sync_material()
		var first: Image = await snapshot("res://.validation/itacimirim-ocean-before.png")
		ocean.water_clock = 2.0
		ocean._sync_material()
		var second: Image = await snapshot("res://.validation/itacimirim-ocean-after.png")
		# Diagnostic comparison only: briefly show the removed overlays to
		# inspect the ghosting against the clean production composition.
		scene.foam_left.show()
		scene.foam_right.show()
		scene.foam_left.modulate.a = 0.6
		scene.foam_right.modulate.a = 0.6
		await snapshot("res://.validation/itacimirim-foam-overlay-diagnostic.png")
		scene.foam_left.hide()
		scene.foam_right.hide()
		var changed := 0
		var protected_changed := 0
		var inverse := ocean.get_global_transform_with_canvas().affine_inverse()
		for y in range(0, second.get_height(), 4):
			for x in range(0, second.get_width(), 4):
				if first.get_pixel(x, y) != second.get_pixel(x, y):
					changed += 1
					var source_pixel := (inverse * Vector2(x, y) / ocean.texture.get_size() + Vector2(0.5, 0.5)) * Vector2(3840, 1080)
					if source_pixel.y <= 690.0:
						protected_changed += 1
		check(changed > 30, "rendered ocean visibly animates")
		check(protected_changed == 0, "sky moon and horizon unchanged")
		print("ITACIMIRIM_OCEAN_RENDER changed_samples=%d protected_changes=%d" % [changed, protected_changed])
		# The base panorama must animate even without the overlay. This catches
		# the static painted-water copy that was diluted under the first effect.
		ocean.hide()
		ocean.water_clock = 0.0
		ocean._sync_material()
		var base_first: Image = await snapshot("res://.validation/itacimirim-ocean-base-before.png")
		ocean.water_clock = 2.0
		ocean._sync_material()
		var base_second: Image = await snapshot("res://.validation/itacimirim-ocean-base-after.png")
		var base_changed := 0
		for y in range(0, base_second.get_height(), 4):
			for x in range(0, base_second.get_width(), 4):
				if base_first.get_pixel(x, y) != base_second.get_pixel(x, y):
					base_changed += 1
		check(base_changed > 30, "water painted into underlying background visibly animates")
		print("ITACIMIRIM_BACKGROUND_WATER changed_samples=%d" % base_changed)
		ocean.show()
		scene.process_mode = Node.PROCESS_MODE_INHERIT
	# Use real production transitions rather than setting clipping by hand.
	scene.fishing.request_aim()
	await get_tree().create_timer(0.8).timeout
	scene.fishing.cast_power = GameState.get_rod_power() * 0.55
	scene.fishing._start_cast()
	await get_tree().create_timer(1.6).timeout
	check(scene.underwater.visible, "cast reveals underwater")
	check(is_equal_approx(float(ocean.ocean_material.get_shader_parameter("lower_clip_strength")), 1.0), "shoreline clipping survives ocean animation")
	check(is_equal_approx(ocean.modulate.a, 0.30), "surface fades during fishing")
	check(is_equal_approx(clouds.get_parent().modulate.a, 0.30), "clouds share fishing fade")
	check(is_equal_approx(scene.mid_coast.modulate.a, 1.0), "rocks remain opaque")
	check(not scene.foam_left.visible and not scene.foam_right.visible, "cast cannot restore bad foam overlays")
	if DisplayServer.get_name() != "headless":
		await snapshot("res://.validation/itacimirim-ocean-fishing.png")
	scene.fishing.cancel_fishing()
	await get_tree().create_timer(0.8).timeout
	check(is_equal_approx(ocean.modulate.a, 1.0), "surface restores on return")
	check(is_equal_approx(clouds.get_parent().modulate.a, 1.0), "clouds restore with sky on return")
	check(not scene.foam_left.visible and not scene.foam_right.visible, "return cannot restore bad foam overlays")
	check(is_equal_approx(float(ocean.ocean_material.get_shader_parameter("lower_clip_strength")), 1.0), "post-interaction coastline preserved")
	if DisplayServer.get_name() != "headless":
		await snapshot("res://.validation/itacimirim-ocean-return.png")
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for player: AudioStreamPlayer in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await get_tree().create_timer(0.1, true).timeout
	scene.queue_free()
	await settle()
	print("ITACIMIRIM_OCEAN_OK" if failures == 0 else "ITACIMIRIM_OCEAN_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
