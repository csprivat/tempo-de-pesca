extends Node

const OUTPUT_DIR := "res://.validation/act3/visual"
var failures := 0

func _ready() -> void:
	call_deferred("_run")

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error("ACT3_VISUAL_CHECK_FAILED: " + label)

func _run() -> void:
	if not check_isolated_profile():
		get_tree().quit(1)
		return
	if DisplayServer.get_name() == "headless":
		# The visual fixture targets the game's 16:9 composition; the dummy
		# display can otherwise start with a square viewport.
		get_tree().root.size = Vector2i(1920, 1080)
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	GameState.unlock_bait("artificial")
	GameState.unlock_rod("rod_fabio")
	GameState.equip_rod("rod_fabio")
	GameState.select_map_destination("pituacu")
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	for i in range(4):
		scene.encounter._process_population_lifecycle(1.0)
		await get_tree().process_frame
	check(scene.encounter.get_active_fish().size() == 5, "population visible")
	var bed_image := scene.underwater_bed.texture.get_image()
	var bed_used_rect := bed_image.get_used_rect()
	var bed_top := scene.underwater_bed.position.y - bed_image.get_height() * 0.5
	var bed_content_top := bed_top + bed_used_rect.position.y
	var bed_content_bottom := bed_content_top + bed_used_rect.size.y
	check(
		bed_content_top < 1500.0 and bed_content_bottom >= 1590.0,
		"underwater bed visible inside fishing domain"
	)
	check(
		not scene.get_node("UI/LocationLabel").visible
		and not scene.get_node("UI/PrototypeLabel").visible
		and not scene.get_node("UI/ObjectiveLabel").visible,
		"top-left presentation labels remain hidden"
	)
	check(
		is_equal_approx(scene.player.global_position.y, 1015.0)
		and 1080.0 - scene.player.global_position.y <= 65.0,
		"Arthur starts close to the water margin"
	)
	var cristian_rod := scene.father.get_node("RodGrip") as Node2D
	check(not cristian_rod.visible, "Cristian keeps the rod hidden while idle")
	scene.father._set_state(CristianFishingNPC.State.FISHING)
	var waiting_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	var waiting_butt: Vector2 = scene.father._get_rod_butt_for_presentation()
	var waiting_tip: Vector2 = scene.father._get_rod_tip_for_presentation()
	check(
		cristian_rod.visible
		and cristian_rod.position.distance_to(waiting_grip) < 1.0
		and
		waiting_grip.distance_to(
			Geometry2D.get_closest_point_to_segment(waiting_grip, waiting_butt, waiting_tip)
		) < 1.0,
		"Cristian reel rod follows the fishing hand"
	)
	scene.father._finish_cycle()
	await capture("pituacu_navigation_layout.png")
	for review_x in [3000.0, 2700.0, 2040.0]:
		scene.player.position.x = review_x
		for review_frame in range(75):
			await get_tree().physics_frame
		if review_x != 2040.0:
			await capture("pituacu_buildings_%d.png" % int(review_x))
	var start_x := scene.player.global_position.x
	var sky_start_x := scene.sky.position.x
	var buildings_start_x := scene.buildings.position.x
	var far_start_x := scene.far_lagoon.position.x
	var mid_start_x := scene.mid_opposite_shore.position.x
	var bank_start_x := scene.playable_bank_tree.position.x
	var underwater_far_start_x := scene.underwater_far.position.x
	var underwater_bed_start_x := scene.underwater_bed.position.x
	Input.action_press("mover_esquerda")
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(
		absf(scene.player.velocity.x) > 0.0
		and absf(scene.player.velocity.x) < scene.player.movement_speed,
		"Arthur accelerates smoothly from rest"
	)
	for i in range(43):
		await get_tree().physics_frame
	Input.action_release("mover_esquerda")
	check(scene.player.global_position.x < start_x - 120.0, "Arthur moves and camera can follow")
	await capture("pituacu_parallax_left.png")
	check(
		absf(scene.far_lagoon.position.x - far_start_x) > 0.5
		and absf(scene.mid_opposite_shore.position.x - mid_start_x)
		> absf(scene.far_lagoon.position.x - far_start_x),
		"surface layers use distinct parallax speeds"
	)
	check(
		(scene.sky.position.x - sky_start_x) * (scene.far_lagoon.position.x - far_start_x) < 0.0
		and absf(scene.sky.position.x - sky_start_x) > absf(scene.far_lagoon.position.x - far_start_x) * 10.0,
		"sky and distant vegetation move independently"
	)
	check(
		absf(scene.buildings.position.x - buildings_start_x) > 1.0
		and absf(scene.buildings.position.x - buildings_start_x) < absf(scene.sky.position.x - sky_start_x)
		and (scene.buildings.position.x - buildings_start_x) * (scene.far_lagoon.position.x - far_start_x) < 0.0,
		"buildings have independent intermediate parallax"
	)
	var sky_half_width := scene.sky.texture.get_width() * scene.sky.scale.x * 0.5
	var view_half_width := get_viewport().get_visible_rect().size.x / scene.camera.zoom.x * 0.5
	for camera_x in [1084.0, 2757.0]:
		var sky_center: float = 1920.0 + (camera_x - 2040.0) * scene.sky_camera_follow
		check(sky_center - sky_half_width <= camera_x - view_half_width and sky_center + sky_half_width >= camera_x + view_half_width, "sky covers both camera limits")
	check(
		is_equal_approx(scene.playable_bank_tree.position.x, bank_start_x),
		"playable bank remains fixed under characters"
	)
	check(
		absf(scene.underwater_bed.position.x - underwater_bed_start_x)
		> absf(scene.underwater_far.position.x - underwater_far_start_x),
		"underwater layers use distinct parallax speeds"
	)
	for i in range(20):
		await get_tree().physics_frame
		if is_zero_approx(scene.player.velocity.x):
			break
	check(is_zero_approx(scene.player.velocity.x), "Arthur decelerates to a stable stop")
	Input.action_press("mover_direita")
	for i in range(45):
		await get_tree().physics_frame
	Input.action_release("mover_direita")
	for i in range(20):
		await get_tree().physics_frame
		if is_zero_approx(scene.player.velocity.x):
			break
	check(absf(scene.player.global_position.x - start_x) < 35.0, "Arthur returns without drift")

	var fishing := scene.fishing
	GameState.current_bait = "minhoca"
	fishing.request_aim()
	fishing.cast_power = GameState.get_rod_power() * 0.55
	fishing._start_cast()
	for i in range(240):
		if fishing.current_phase == ArthurFishingFoundation.Phase.WAIT:
			break
		await get_tree().physics_frame
	check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "cast reaches WAIT")
	# Headless frames run faster than real time; wait for the camera tween
	# and smoothing before checking the visible fishing area.
	var camera_rig := scene.player.get_node("CameraRig") as ItacimirimCameraController
	await get_tree().create_timer(camera_rig.transition_duration + 0.5).timeout
	var viewport_size := get_viewport().get_visible_rect().size
	var water_surface_screen := (
		get_viewport().get_canvas_transform()
		* Vector2(scene.player.global_position.x, 1080.0)
	)
	check(
		water_surface_screen.y <= viewport_size.y * 0.60,
		"submerged fishing area occupies at least 40 percent of the screen"
	)
	check(
		_is_animated_sprite_fully_visible(scene.player.arthur_visual.sprite),
		"Arthur remains fully visible with enlarged submerged area"
	)
	check(
		_is_animated_sprite_fully_visible(scene.father.get_node("Visual") as AnimatedSprite2D),
		"Cristian remains fully visible with enlarged submerged area"
	)
	scene.father.set_process(false)
	scene.father.reset_presentation()
	scene.father.eligible = true
	check(scene.father.begin_cast(false), "Cristian autonomous water cast begins")
	scene.father._process(0.45)
	(scene.father.get_node("Visual") as AnimatedSprite2D).frame = 13
	await capture("pituacu_cristian_cast_mid.png")
	scene.father._process(0.50)
	await get_tree().process_frame
	check(scene.father.state == CristianFishingNPC.State.FISHING, "Cristian lure settles in water")
	check(
		scene.father.to_global(scene.father._lure).y >= 1080.0,
		"Cristian random target is visibly inside the water"
	)
	await capture("pituacu_cristian_water_cast.png")
	scene.father._process(scene.father._water_wait_duration + 0.1)
	await get_tree().process_frame
	check(
		scene.father.state == CristianFishingNPC.State.RECOVERING,
		"Cristian enters recovery after water wait"
	)
	var father_visual := scene.father.get_node("Visual") as AnimatedSprite2D
	check(
		father_visual.animation == &"recovering"
		and father_visual.sprite_frames.get_frame_count(&"recovering") == 3,
		"Cristian recovery visibly pulls the rod backward in three poses"
	)
	await capture("pituacu_cristian_recovering.png")
	scene.father._process(1.5)
	check(scene.father.state == CristianFishingNPC.State.WAITING, "Cristian retrieves autonomous cast")
	check(scene.father.begin_cast(true), "Cristian snag begins in visible WAIT state")
	scene.father._process(0.95)
	await get_tree().process_frame
	check(scene.father.state == CristianFishingNPC.State.SNAGGED, "Cristian lure reaches branch")
	check(scene.father.get_node("SnagLabel").visible, "snag message is readable")
	check(scene.father.get_node("RodGrip").visible, "Cristian rod remains visible during snag")
	check(fishing.fishing_line.visible and fishing.equipment_rig.terminal_rig.visible, "Arthur line and bait visible")
	await capture("pituacu_wait_and_snag.png")
	father_visual.frame = 8
	await capture("pituacu_cristian_snag_reaction.png")

	fishing.cancel_fishing()
	scene._apply_capture_progression("traira", FishAI.SizeClass.TROPHY, true)
	check(GameState.pending_pituacu_celebration, "trophy completion pending")
	scene._resume_celebration()
	for i in range(55):
		await get_tree().process_frame
	check(scene.celebration_active, "celebration active")
	var continue_button := scene.get_node("Celebration/Panel/Continue") as Button
	check(continue_button.visible, "continue option visible")
	check(not scene.father.get_node("SnagLabel").visible, "snag message clears for celebration")
	await capture("pituacu_celebration.png")
	continue_button.pressed.emit()
	await get_tree().process_frame
	check(is_instance_valid(scene._ending_cutscene), "continuation launches native ending cutscene")
	check(GameState.pending_pituacu_celebration, "ending remains pending during cutscene")
	scene._ending_cutscene.finish()
	await get_tree().process_frame
	await get_tree().process_frame
	var credits: CanvasLayer = null
	for child: Node in scene.get_children():
		if child.get_script() == load("res://scripts/FinalCredits.gd"):
			credits = child as CanvasLayer
	check(is_instance_valid(credits), "ending opens final credits")
	check(GameState.pending_pituacu_celebration, "completion remains pending during credits")
	if not is_instance_valid(credits):
		get_tree().quit(1)
		return
	credits.finish()
	check(not GameState.pending_pituacu_celebration, "credits persist presentation completion")
	var menu_deadline := Time.get_ticks_msec() + 10000
	while SceneTransition.busy and Time.get_ticks_msec() < menu_deadline:
		await get_tree().process_frame
	check(not SceneTransition.busy and not get_tree().paused, "credits restore unpaused menu")
	check(get_tree().current_scene != null and get_tree().current_scene.scene_file_path == "res://scenes/Main.tscn", "credits return to main menu")
	print("ACT3_VISUAL_PROBE_OK" if failures == 0 else "ACT3_VISUAL_PROBE_FAILED: %d" % failures)
	get_tree().quit(0 if failures == 0 else 1)

func check_isolated_profile() -> bool:
	if ".validation" in OS.get_user_data_dir():
		return true
	push_error("ACT3_VISUAL_CHECK_FAILED: isolated save directory")
	return false

func capture(file_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var absolute_dir := ProjectSettings.globalize_path(OUTPUT_DIR)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	var error := get_viewport().get_texture().get_image().save_png(absolute_dir.path_join(file_name))
	check(error == OK, "capture saved: " + file_name)

func _is_animated_sprite_fully_visible(sprite: AnimatedSprite2D) -> bool:
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return false
	var texture_size := Vector2(texture.get_size())
	var local_origin := sprite.offset
	if sprite.centered:
		local_origin -= texture_size * 0.5
	var local_rect := Rect2(local_origin, texture_size)
	var canvas_transform: Transform2D = sprite.get_global_transform_with_canvas()
	var screen_rect := Rect2(canvas_transform * local_rect.position, Vector2.ZERO)
	for corner: Vector2 in [
		local_rect.position + Vector2(local_rect.size.x, 0.0),
		local_rect.end,
		local_rect.position + Vector2(0.0, local_rect.size.y),
	]:
		screen_rect = screen_rect.expand(canvas_transform * corner)
	return get_viewport().get_visible_rect().encloses(screen_rect)
