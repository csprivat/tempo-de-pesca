extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("PITUACU_LAGOON_FAILED: " + message)

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func snapshot(path: String) -> Image:
	await settle()
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	check(image.save_png(path) == OK, "screenshot saved")
	return image

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	if DisplayServer.get_name() == "headless":
		get_tree().root.size = Vector2i(1920, 1080)
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	GameState.select_map_destination("pituacu")
	var scene := (load("res://scenes/Pituacu.tscn") as PackedScene).instantiate() as PituacuEnvironment
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await settle()
	var lagoon := scene.far_lagoon as PituacuLagoonSurface
	check(lagoon != null and lagoon.water_clock > 0.0, "background lagoon animation active")
	check(lagoon.material != scene.sky.material, "sky has its separate material")
	var clock := lagoon.water_clock
	get_tree().paused = true
	await settle()
	check(is_equal_approx(lagoon.water_clock, clock), "pause freezes water")
	get_tree().paused = false
	lagoon.enabled = false
	await settle()
	check(is_equal_approx(lagoon.water_clock, clock), "disabled clock remains frozen")
	check(is_zero_approx(float(lagoon.surface_material.get_shader_parameter("effect_strength"))), "disable restores painted lake")
	lagoon.enabled = true
	var bank_transform := scene.playable_bank_tree.global_transform
	var player_position := scene.player.global_position
	var tree := scene.get_node("SurfaceArt/PlayableBankTree/PauBrasil") as Sprite2D
	var tree_transform := tree.global_transform
	await settle()
	check(scene.playable_bank_tree.global_transform == bank_transform, "bank geometry unchanged")
	check(scene.player.global_position == player_position, "water cannot move player")
	check(tree.global_transform == tree_transform, "tree trunk unchanged")
	check(scene.get_node("SurfaceLife").has_method("_draw"), "existing freshwater contact effects retained")
	if DisplayServer.get_name() != "headless":
		scene.process_mode = Node.PROCESS_MODE_DISABLED
		# Keep TIME-driven grass out of the controlled A/B sample.
		var life := scene.get_node("SurfaceLife") as Node2D
		life.hide()
		lagoon.water_clock = 0.0
		lagoon._sync_material()
		var first: Image = await snapshot("res://.validation/pituacu-lagoon-before.png")
		lagoon.water_clock = 2.0
		lagoon._sync_material()
		var second: Image = await snapshot("res://.validation/pituacu-lagoon-after.png")
		var inverse := lagoon.get_global_transform_with_canvas().affine_inverse()
		var changed := 0
		var protected_changed := 0
		for y in range(0, second.get_height(), 4):
			for x in range(0, second.get_width(), 4):
				if first.get_pixel(x, y) != second.get_pixel(x, y):
					changed += 1
					var source := inverse * Vector2(x, y) + lagoon.texture.get_size() * 0.5
					if source.y <= 710.0:
						protected_changed += 1
		check(changed > 30, "rendered background water animates")
		check(protected_changed == 0, "sky forest and distant bank remain unchanged")
		print("PITUACU_LAGOON_RENDER changed_samples=%d protected_changes=%d" % [changed, protected_changed])
		life.show()
		await snapshot("res://.validation/pituacu-lagoon-composition.png")
		scene.process_mode = Node.PROCESS_MODE_INHERIT
	scene.fishing.request_aim()
	await get_tree().create_timer(0.8).timeout
	scene.fishing.cast_power = GameState.get_rod_power() * 0.55
	scene.fishing._start_cast()
	await get_tree().create_timer(1.6).timeout
	check(scene.get_node("Underwater").visible, "real cast reveals underwater")
	check(scene.playable_bank_tree.global_transform == bank_transform, "casting preserves bank geometry")
	if DisplayServer.get_name() != "headless":
		await snapshot("res://.validation/pituacu-lagoon-fishing.png")
	scene.fishing.cancel_fishing()
	await get_tree().create_timer(0.8).timeout
	check(scene.fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE, "cancel returns to navigation")
	if DisplayServer.get_name() != "headless":
		await snapshot("res://.validation/pituacu-lagoon-return.png")
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for player: AudioStreamPlayer in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await get_tree().create_timer(0.1, true).timeout
	scene.queue_free()
	await settle()
	print("PITUACU_LAGOON_OK" if failures == 0 else "PITUACU_LAGOON_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
