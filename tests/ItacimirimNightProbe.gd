extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("ITACIMIRIM_NIGHT_FAILED: " + message)

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	await get_tree().process_frame
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene := (load("res://scenes/Itacimirim.tscn") as PackedScene).instantiate() as ItacimirimEnvironment
	add_child(scene)
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	var arthur := scene.get_node("Arthur/ArthurVisual") as ArthurAct2Visual
	var fabio := scene.fabio_idle
	var material := scene.character_night_material
	check(arthur.sprite.material == material and fabio.material == material, "both visible sprites use the night material")
	for state in range(8):
		arthur.play_state(state)
		check(arthur.sprite.material == material, "Arthur retains grade across all eight states")
	for animation: StringName in [&"idle", &"walk"]:
		fabio._apply_animation(animation == &"walk", 1.0)
		check(fabio.material == material, "Fabio retains grade in idle and walk")
	check(scene.mid_coast.material != material and scene.far_sky.material != material, "scenery excluded")
	check(scene.player.get_node("FishingAdapter/EquipmentRig").material != material, "equipment excluded")
	if DisplayServer.get_name() != "headless":
		var viewport := SubViewport.new()
		viewport.size = Vector2i(512, 512)
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(viewport)
		var sample := Sprite2D.new()
		sample.position = Vector2(256, 256)
		viewport.add_child(sample)
		for character: AnimatedSprite2D in [arthur.sprite, fabio]:
			var animations: Array = [&"idle", &"walk"] if character == fabio else [&"idle", &"walk", &"aim", &"cast", &"wait", &"hook", &"fight", &"catch"]
			for animation: StringName in animations:
				sample.texture = character.sprite_frames.get_frame_texture(animation, 0)
				sample.material = null
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var before := viewport.get_texture().get_image()
				sample.material = material
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var after := viewport.get_texture().get_image()
				var alpha_changes := 0
				var opaque := 0
				var before_light := 0.0
				var after_light := 0.0
				for y in range(512):
					for x in range(512):
						var a := before.get_pixel(x, y)
						var b := after.get_pixel(x, y)
						if a.a != b.a:
							alpha_changes += 1
						if a.a > 0.9:
							opaque += 1
							before_light += a.get_luminance()
							after_light += b.get_luminance()
				check(alpha_changes == 0, "unchanged alpha including antialiased edges: " + animation)
				check(opaque > 100 and after_light > before_light * 0.60 and after_light < before_light * 0.90, "gentle exposure without crushing details: " + animation)
				print("NIGHT_ALPHA_OK %s/%s changes=%d luminance_ratio=%.3f" % [character.name, animation, alpha_changes, after_light / maxf(before_light, 0.001)])
		viewport.queue_free()
	scene.queue_free()
	await get_tree().process_frame
	print("ITACIMIRIM_NIGHT_OK" if failures == 0 else "ITACIMIRIM_NIGHT_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
