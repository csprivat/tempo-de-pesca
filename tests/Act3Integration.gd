extends Node

var game: Node
var saves: Node
var failures: int = 0
const DT := 1.0 / 60.0

func _ready() -> void:
	call_deferred("_run")

func check(condition: bool, label: String) -> bool:
	if not condition:
		failures += 1
		push_error("ACT3_CHECK_FAILED: " + label)
	return condition

func _action_has_physical_key(action: StringName, physical_keycode: int) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventKey
			and (event as InputEventKey).physical_keycode == physical_keycode
		):
			return true
	return false

func _action_has_joy_button(action: StringName, button_index: int) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventJoypadButton
			and (event as InputEventJoypadButton).button_index == button_index
		):
			return true
	return false

func _action_has_joy_axis(action: StringName, axis: int, axis_value: float) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if (
			event is InputEventJoypadMotion
			and (event as InputEventJoypadMotion).axis == axis
			and is_equal_approx((event as InputEventJoypadMotion).axis_value, axis_value)
		):
			return true
	return false

func _test_complete_keyboard_bindings() -> void:
	var expected_bindings := {
		&"mover_esquerda": [KEY_A, KEY_LEFT],
		&"mover_direita": [KEY_D, KEY_RIGHT],
		&"recolher": [KEY_W],
		&"afundar_isca": [KEY_S],
		&"arremessar": [KEY_SPACE, KEY_UP],
		&"fisgar": [KEY_SPACE, KEY_UP],
		&"ui_left": [KEY_A, KEY_LEFT],
		&"ui_right": [KEY_D, KEY_RIGHT],
		&"ui_up": [KEY_W, KEY_UP],
		&"ui_down": [KEY_S, KEY_DOWN],
	}
	for action: StringName in expected_bindings:
		for physical_keycode: int in expected_bindings[action]:
			check(
				_action_has_physical_key(action, physical_keycode),
				"keyboard binding %s includes key %d" % [action, physical_keycode]
			)

func _test_complete_gamepad_bindings() -> void:
	check(not InputMap.has_action(&"equipment"), "standalone equipment shortcut removed")
	var expected_buttons := {
		&"mover_esquerda": JOY_BUTTON_DPAD_LEFT,
		&"mover_direita": JOY_BUTTON_DPAD_RIGHT,
		&"arremessar": JOY_BUTTON_A,
		&"fisgar": JOY_BUTTON_A,
		&"pausar": JOY_BUTTON_START,
		&"loja": JOY_BUTTON_X,
		&"ui_left": JOY_BUTTON_DPAD_LEFT,
		&"ui_right": JOY_BUTTON_DPAD_RIGHT,
		&"ui_up": JOY_BUTTON_DPAD_UP,
		&"ui_down": JOY_BUTTON_DPAD_DOWN,
		&"ui_accept": JOY_BUTTON_A,
		&"ui_cancel": JOY_BUTTON_B,
	}
	for action: StringName in expected_buttons:
		check(
			_action_has_joy_button(action, expected_buttons[action]),
			"gamepad binding %s includes button %d" % [action, expected_buttons[action]]
		)
	var expected_axes := {
		&"mover_esquerda": Vector2(JOY_AXIS_LEFT_X, -1.0),
		&"mover_direita": Vector2(JOY_AXIS_LEFT_X, 1.0),
		&"recolher": Vector2(JOY_AXIS_TRIGGER_RIGHT, 1.0),
		&"afundar_isca": Vector2(JOY_AXIS_TRIGGER_LEFT, 1.0),
		&"ui_left": Vector2(JOY_AXIS_LEFT_X, -1.0),
		&"ui_right": Vector2(JOY_AXIS_LEFT_X, 1.0),
		&"ui_up": Vector2(JOY_AXIS_LEFT_Y, -1.0),
		&"ui_down": Vector2(JOY_AXIS_LEFT_Y, 1.0),
	}
	for action: StringName in expected_axes:
		var binding: Vector2 = expected_axes[action]
		check(
			_action_has_joy_axis(action, int(binding.x), binding.y),
			"gamepad binding %s includes axis %d direction %.0f" % [
				action, int(binding.x), binding.y
			]
		)

func _test_shared_terminal_resumes_sinking_after_retrieval() -> void:
	var water_bounds := Rect2(Vector2(120.0, 540.0), Vector2(3600.0, 360.0))
	var rod_position := Vector2(960.0, 500.0)
	for bait_id: String in ["minhoca", "massa"]:
		var position := Vector2(960.0, 720.0)
		var velocity := Vector2.ZERO
		var retrieval_active := false
		var retrieval_started := false
		for frame: int in range(12):
			var retrieve_step := FishingWaitBaitMotionModel.advance(
				position, velocity, DT, true, 0.0, bait_id,
				960.0, rod_position, water_bounds,
				retrieval_active, retrieval_started
			)
			position = retrieve_step.position
			velocity = retrieve_step.velocity
			retrieval_active = retrieve_step.retrieval_active
			retrieval_started = retrieve_step.retrieval_started
		var release_step := FishingWaitBaitMotionModel.advance(
			position, velocity, DT, false, 0.0, bait_id,
			960.0, rod_position, water_bounds,
			retrieval_active, retrieval_started
		)
		position = release_step.position
		velocity = release_step.velocity
		retrieval_active = release_step.retrieval_active
		retrieval_started = release_step.retrieval_started
		var released_y := position.y
		for frame: int in range(30):
			var sink_step := FishingWaitBaitMotionModel.advance(
				position, velocity, DT, false, 0.0, bait_id,
				960.0, rod_position, water_bounds,
				retrieval_active, retrieval_started
			)
			position = sink_step.position
			velocity = sink_step.velocity
			retrieval_active = sink_step.retrieval_active
			retrieval_started = sink_step.retrieval_started
		check(
			not retrieval_active and not retrieval_started,
			"shared terminal clears retrieval state on release: " + bait_id
		)
		check(
			position.y > released_y + 1.0 and velocity.y > 0.0,
			"shared weighted terminal resumes sinking after release: " + bait_id
		)

func _test_smooth_ground_motion(controller: ArthurGroundController) -> void:
	var first_step := controller.advance_horizontal_velocity(0.0, 1.0, DT)
	check(
		first_step > 0.0 and first_step < controller.movement_speed,
		"Arthur accelerates instead of snapping to maximum speed"
	)
	var accelerated := first_step
	for frame: int in range(60):
		accelerated = controller.advance_horizontal_velocity(accelerated, 1.0, DT)
	check(
		is_equal_approx(accelerated, controller.movement_speed),
		"Arthur reaches authored maximum speed"
	)
	var braking := controller.advance_horizontal_velocity(accelerated, 0.0, DT)
	check(
		braking > 0.0 and braking < accelerated,
		"Arthur decelerates progressively after input release"
	)
	var reversing := controller.advance_horizontal_velocity(accelerated, -1.0, DT)
	check(
		reversing >= 0.0 and reversing < accelerated,
		"Arthur crosses zero before reversing direction"
	)
	for frame: int in range(60):
		reversing = controller.advance_horizontal_velocity(reversing, -1.0, DT)
	check(
		is_equal_approx(reversing, -controller.movement_speed),
		"Arthur completes smooth direction reversal"
	)
	var visual := controller.arthur_visual
	visual.play_state(ArthurAct2Visual.State.WALK)
	visual.set_walk_speed_ratio(0.5)
	check(
		is_equal_approx(visual.sprite.speed_scale, 0.5),
		"walk cadence follows half movement speed"
	)
	visual.set_walk_speed_ratio(0.0)
	check(
		is_equal_approx(visual.sprite.speed_scale, visual.minimum_walk_speed_scale),
		"walk cadence uses a controlled low-speed floor"
	)
	visual.play_state(ArthurAct2Visual.State.IDLE)

func _test_multiframe_action_contract(controller: ArthurGroundController, wait_frame_count: int) -> void:
	var visual := controller.arthur_visual
	var original_frames := visual.sprite.sprite_frames
	check(original_frames.get_frame_count(&"wait") == wait_frame_count and original_frames.get_animation_loop(&"wait"), "waiting uses the authored pose sequence for the map")
	var wait_rig := controller.get_node("FishingAdapter/EquipmentRig") as ArthurAct2EquipmentRig
	visual.play_state(ArthurAct2Visual.State.WAIT)
	wait_rig.apply_rod_state(ArthurAct2Visual.State.WAIT)
	var first_grip := wait_rig.rod_grip.position
	if wait_frame_count > 1:
		visual.sprite.frame = 8
		check(wait_rig.rod_grip.position.distance_to(first_grip) > 0.5, "waiting rod follows animated hand frames")
	visual.play_state(ArthurAct2Visual.State.IDLE)
	var original_release_frame := visual.cast_release_frame
	visual.cast_release_frame = -1
	var texture := original_frames.get_frame_texture(&"idle", 0)
	var synthetic := SpriteFrames.new()
	for default_animation: StringName in synthetic.get_animation_names():
		synthetic.remove_animation(default_animation)
	var frame_counts := {
		&"idle": 1,
		&"walk": 8,
		&"aim": 4,
		&"cast": 6,
		&"wait": 4,
		&"hook": 5,
		&"fight": 6,
		&"catch": 6,
	}
	for animation: StringName in frame_counts:
		synthetic.add_animation(animation)
		synthetic.set_animation_loop(animation, animation in [&"idle", &"walk", &"wait", &"fight"])
		synthetic.set_animation_speed(animation, 8.0)
		for frame: int in range(frame_counts[animation]):
			synthetic.add_frame(animation, texture)
	visual.sprite.sprite_frames = synthetic
	var events: Array[StringName] = []
	var event_receiver := func(event_name: StringName, _state: int, _frame: int) -> void:
		events.append(event_name)
	visual.presentation_event.connect(event_receiver)
	visual.play_state(ArthurAct2Visual.State.CAST)
	visual._emit_presentation_event_for_frame(ArthurAct2Visual.State.CAST, 2)
	visual.play_state(ArthurAct2Visual.State.HOOK)
	visual._emit_presentation_event_for_frame(ArthurAct2Visual.State.HOOK, 2)
	visual.play_state(ArthurAct2Visual.State.FIGHT)
	visual._emit_presentation_event_for_frame(ArthurAct2Visual.State.FIGHT, 0)
	visual.play_state(ArthurAct2Visual.State.CATCH)
	visual._emit_presentation_event_for_frame(ArthurAct2Visual.State.CATCH, 5)
	check(
		events == [&"cast_release", &"hook_pull", &"fight_contact", &"catch_hold"],
		"multiframe actions emit authored presentation landmarks"
	)
	visual.presentation_event.disconnect(event_receiver)
	visual.sprite.sprite_frames = original_frames
	visual.cast_release_frame = original_release_frame
	visual.play_state(ArthurAct2Visual.State.IDLE)

	var rig := controller.fishing.equipment_rig
	var original_cast_grips := rig.cast_grips_by_frame
	rig.cast_grips_by_frame = PackedVector2Array([Vector2(10.0, 20.0), Vector2(30.0, 40.0)])
	check(
		rig.get_grip_position_for_state(ArthurAct2Visual.State.CAST, 1) == Vector2(30.0, 40.0),
		"equipment grip follows the active action frame"
	)
	rig.cast_grips_by_frame = original_cast_grips

func _test_natural_bait_visual(controller: ArthurGroundController) -> void:
	var rig := controller.fishing.equipment_rig
	for bait_id in ["minhoca", "massa", "artificial"]:
		rig.configure_terminal(bait_id, Vector2(1600, 1200))
		check(rig.terminal_rig.visible, "bait terminal is visible: " + bait_id)
		if bait_id == "artificial":
			check(rig.plug_visual.visible and not rig.natural_bait_sprite.visible and not rig.hook.visible, "artificial bait uses plug")
			check(rig.plug_sprite.scale.is_equal_approx(Vector2.ONE * rig.TERMINAL_SCALE), "plug uses the shared terminal scale")
			rig.update_terminal(Vector2(1600, 1200), 0.0, false, 1.0)
			var right_offset := rig.get_bait_contact_global_position() - rig.get_line_terminal_attachment_global_position()
			rig.update_terminal(Vector2(1600, 1200), 0.0, false, -1.0)
			var left_offset := rig.get_bait_contact_global_position() - rig.get_line_terminal_attachment_global_position()
			check(right_offset.x < -8.0 and left_offset.is_equal_approx(Vector2(-right_offset.x, right_offset.y)), "the treble-hook contact mirrors independently of the tow eye")
		else:
			var expected := rig.WORM_TEXTURE if bait_id == "minhoca" else rig.DOUGH_TEXTURE
			var expected_scale := rig.WORM_SCALE if bait_id == "minhoca" else rig.DOUGH_SCALE
			check(rig.natural_bait_sprite.visible and rig.hook.visible and rig.natural_bait_sprite.texture == expected, "natural bait shown on hook: " + bait_id)
			check(rig.natural_bait_sprite.scale.is_equal_approx(Vector2.ONE * expected_scale), "natural bait uses the shared scale: " + bait_id)
			check(rig.natural_bait_sprite.global_position.distance_to(rig.hook_mouth_attachment.global_position) < 0.1, "natural bait follows hook contact")
			check(rig.hook.scale.is_equal_approx(Vector2.ONE * rig.TERMINAL_SCALE), "hook uses the shared terminal scale")
			check(rig.get_line_terminal_attachment_global_position().is_equal_approx(rig.get_terminal_line_point()), "line attachment stays at the sinker")
	rig.clear_terminal()

func _run() -> void:
	seed(31012)
	await get_tree().process_frame
	await get_tree().process_frame
	game = get_tree().root.get_node("GameState")
	saves = get_tree().root.get_node("SaveManager")
	_test_complete_keyboard_bindings()
	_test_complete_gamepad_bindings()
	_test_shared_terminal_resumes_sinking_after_retrieval()
	# Runner always supplies isolated application data directories.
	if not check(".validation" in OS.get_user_data_dir(), "isolated save directory"):
		get_tree().quit(1)
		return
	if "--resume" in OS.get_cmdline_user_args():
		await _test_resume()
		_finish()
		return
	if "--finished" in OS.get_cmdline_user_args():
		check("act_3" in game.completed_act_ids and game.is_act_unlocked("act_4"), "completion survives another process")
		check(not game.pending_pituacu_celebration, "celebration not repeated")
		_finish()
		return
	game.reset_new_game()
	check(not game.is_map_available("pituacu"), "Pituaçu locked on new game")
	game.complete_act("act_1")
	check(not game.is_map_available("pituacu"), "ACT I alone does not unlock Pituaçu")
	game.complete_act("act_2")
	check(game.is_map_available("pituacu"), "ACT II unlocks Pituaçu")
	game.unlock_bait("artificial")
	game.unlock_rod("rod_fabio")
	game.equip_rod("rod_fabio")
	check(game.select_map_destination("pituacu"), "select Pituaçu")
	check(game.player_age == 12, "Arthur age")
	var legacy: Dictionary = saves._build_save_data()
	legacy.erase("pending_pituacu_celebration")
	var normalized: Dictionary = saves._validate_save_data(legacy)
	check(not normalized.is_empty() and not normalized.pending_pituacu_celebration, "old v2 save defaults")
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await get_tree().process_frame
	_test_population_entrance(scene.encounter)
	_test_smooth_ground_motion(scene.player)
	_test_multiframe_action_contract(scene.player, 25)
	var rig := scene.fishing.equipment_rig
	check(
		rig.rod_handle_behind_hands != null
		and rig.rod_handle_behind_hands.z_index < scene.fishing.visual.sprite.z_index
		and rig.rod_sprite.z_index > scene.fishing.visual.sprite.z_index,
		"Pituaçu rod layers sandwich Arthur's hands"
	)
	for state: ArthurAct2Visual.State in [
		ArthurAct2Visual.State.WAIT, ArthurAct2Visual.State.HOOK, ArthurAct2Visual.State.FIGHT
	]:
		_test_shore_hand_grip(scene.fishing, state)
	_test_natural_bait_visual(scene.player)
	var arthur_frames: SpriteFrames = scene.player.arthur_visual.sprite.sprite_frames
	check(arthur_frames.get_frame_count(&"walk") == 25, "ACT III Arthur imported walk set")
	var act3_idle := arthur_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	check(
		act3_idle != null and act3_idle.atlas.resource_path.begins_with(
			"res://assets/acts/act_3/characters/arthur/frames/"
		),
		"ACT III Arthur uses its final visual without replacing shared controller"
	)
	var father_visual := scene.father.get_node("Visual") as AnimatedSprite2D
	check(father_visual.sprite_frames.has_animation(&"celebrating"), "Cristian final state set")
	for animation: StringName in [&"waiting", &"walking", &"aim", &"fishing", &"snagged"]:
		check(father_visual.sprite_frames.get_frame_count(animation) == 25, "Cristian %s uses the supplied sheet" % animation)
	check(father_visual.sprite_frames.get_frame_count(&"casting") == 27, "Cristian aims before casting")
	var snag_frame := father_visual.sprite_frames.get_frame_texture(&"snagged", 0) as AtlasTexture
	check(
		snag_frame != null
		and snag_frame.atlas.resource_path.ends_with("cristian_ato3_enrosco_sheet.png"),
		"Cristian tree snag uses the dedicated enrosco sheet"
	)
	var cristian_rod := scene.father.get_node("RodGrip") as Node2D
	var cristian_rod_sprite := scene.father.get_node("RodGrip/RodSprite") as Sprite2D
	check(
		cristian_rod_sprite.texture.resource_path.ends_with("rod_fabio_mare_mansa_v1.png"),
		"Cristian uses a rod with a spinning reel"
	)
	scene.father._set_state(CristianFishingNPC.State.SNAGGED)
	var snag_start_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	father_visual.frame = 8
	var snag_reaction_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	check(
		cristian_rod.visible
		and snag_start_grip.distance_to(snag_reaction_grip) > 10.0
		and cristian_rod.position.distance_to(snag_reaction_grip) < 1.0
		and is_equal_approx(cristian_rod.rotation, scene.father._get_rod_angle_for_presentation()),
		"Cristian keeps the spinning rod aligned with his hand during the snag"
	)
	scene.father._set_state(CristianFishingNPC.State.CASTING)
	father_visual.frame = 2
	var early_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	father_visual.frame = 10
	var back_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	father_visual.frame = 16
	var forward_grip: Vector2 = scene.father._get_rod_grip_for_presentation()
	check(
		early_grip.distance_to(back_grip) > 30.0
		and back_grip.distance_to(forward_grip) > 40.0
		and cristian_rod.position.distance_to(forward_grip) < 1.0,
		"Cristian reel follows both the backswing and forward cast hand"
	)
	scene.father._set_state(CristianFishingNPC.State.FISHING)
	father_visual.frame = 0
	var fishing_grip_start: Vector2 = cristian_rod.position
	father_visual.frame = 18
	var fishing_grip_raised: Vector2 = cristian_rod.position
	check(
		fishing_grip_start.distance_to(fishing_grip_raised) > 8.0
		and fishing_grip_raised.distance_to(scene.father._get_rod_grip_for_presentation()) < 1.0,
		"Cristian rod follows the raised hands during the fishing wait"
	)
	father_visual.frame = 24
	check(cristian_rod.position.distance_to(fishing_grip_start) < 1.0, "Cristian fishing rod returns with the hands at the end of the loop")
	var line_start: Vector2 = scene.father._get_rod_tip_for_presentation()
	var line_end := line_start + Vector2(-10.0, 340.0)
	var line_points: PackedVector2Array = scene.father._get_line_points(line_start, line_end)
	check(
		line_points.size() == 25
		and line_points[0].distance_to(line_start) < 0.01
		and line_points[-1].distance_to(line_end) < 0.01
		and line_points[12].distance_to(
			Geometry2D.get_closest_point_to_segment(line_points[12], line_start, line_end)
		) > 10.0,
		"Cristian fishing line hangs in a smooth visible curve"
	)
	scene.father._set_state(CristianFishingNPC.State.RECOVERING)
	check(
		father_visual.animation == &"recovering"
		and father_visual.sprite_frames.get_frame_count(&"recovering") == 3,
		"Cristian recovery uses a three-pose pull-back animation"
	)
	var recovery_states: Array[CristianFishingNPC.State] = [
		CristianFishingNPC.State.CASTING,
		CristianFishingNPC.State.CASTING,
		CristianFishingNPC.State.FISHING,
	]
	for recovery_frame: int in range(recovery_states.size()):
		father_visual.frame = recovery_frame
		var pose_state: CristianFishingNPC.State = recovery_states[recovery_frame]
		check(
			scene.father._get_recovery_pose_state() == pose_state
			and cristian_rod.position.distance_to(scene.father._get_rod_grip_for_presentation()) < 1.0
			and is_equal_approx(cristian_rod.rotation, scene.father._get_rod_angle_for_presentation()),
			"Cristian recovery rod follows pose frame %d" % recovery_frame
		)
	scene.father._finish_cycle()
	check(
		scene.fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE,
		"ACT III starts UI input regression in navigation"
	)
	Input.action_press(&"arremessar")
	scene.player._physics_process(DT)
	Input.action_release(&"arremessar")
	check(
		scene.fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE,
		"consumed UI cast action is not polled by ACT II/III controller"
	)
	var world_cast_event := InputEventAction.new()
	world_cast_event.action = &"arremessar"
	world_cast_event.pressed = true
	scene.player._unhandled_input(world_cast_event)
	check(
		scene.fishing.current_phase == ArthurFishingFoundation.Phase.AIM,
		"unhandled world cast input still starts aiming"
	)
	scene.fishing.cancel_fishing()
	scene.runtime_ui_set_modal_lock(true)
	scene.player._unhandled_input(world_cast_event)
	check(
		scene.fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE,
		"modal UI lock blocks cast input"
	)
	scene.runtime_ui_set_modal_lock(false)
	for species_id: String in ["traira", "tainha"]:
		var fish_record: Dictionary = FishData.get_species(species_id)
		var fish_frames := load(String(fish_record.get("sprite", ""))) as SpriteFrames
		check(
			fish_frames != null and fish_frames.get_frame_count(&"swim") == 25 and fish_frames.get_frame_count(&"fight") == 25,
			"ACT III final swim set: " + species_id
		)
		check(
			String(fish_record.get("sprite", "")).begins_with(
				"res://assets/acts/act_3/fish/" + species_id + "/"
			),
			"ACT III no longer uses provisional fish art: " + species_id
		)
	check(
		String(FishData.get_species("tucunare").get("sprite", ""))
		== "res://assets/acts/act_1/fish/tucunare/tucunare_swim.tres",
		"ACT III reuses approved tucunaré"
	)
	scene.set_process(false)
	_stop_tree_processing(scene)
	scene.encounter._process_population_lifecycle(1.0)
	check(scene.encounter.get_active_fish().size() == 5, "three species population")
	check(scene.encounter.is_story_trophy_armed(), "trophy available without unapproved prerequisites")
	var tainhas := scene.encounter.get_active_fish("tainha")
	var tucunares := scene.encounter.get_active_fish("tucunare")
	var trairas := scene.encounter.get_active_fish("traira")
	check(
		tainhas.size() == 3 and tucunares.size() == 1 and trairas.size() == 1,
		"ACT III species distribution keeps 3:1:1 proportion"
	)
	var tainha_lengths: Array[float] = []
	for fish: FishAI in tainhas:
		tainha_lengths.append(fish.individual_length_cm)
	tainha_lengths.sort()
	check(
		tainha_lengths.size() == 3
		and tainha_lengths[2] - tainha_lengths[0] >= 8.0,
		"same-species tainha population has readable size variation"
	)
	var tainha_home_min_x := INF
	var tainha_home_max_x := -INF
	for fish: FishAI in tainhas:
		var home_x := fish.encounter_home_center.x + fish.encounter_home_offset.x
		tainha_home_min_x = minf(tainha_home_min_x, home_x)
		tainha_home_max_x = maxf(tainha_home_max_x, home_x)
	check(
		tainha_home_max_x - tainha_home_min_x >= 1200.0,
		"tainha slots are distributed across the enlarged fishing area"
	)
	var trophy := trairas[0] as FishAI
	check(trophy.individual_length_cm <= 62.0 and trophy.size_class == FishAI.SizeClass.TROPHY, "Pituaçu keeps a trophy within the species range")
	var lagoon_tucunare := tucunares[0] as FishAI
	var tucunare_ratio := lagoon_tucunare.normalized_size_ratio
	var tucunare_length := lagoon_tucunare.individual_length_cm
	var tucunare_weight := lagoon_tucunare.individual_weight
	var tucunare_sprite_scale := lagoon_tucunare.sprite.scale
	var regular_max_y := -INF
	for fish: FishAI in tainhas + tucunares:
		regular_max_y = maxf(regular_max_y, fish.global_position.y)
	check(
		bool(trophy.get_meta("act_3_story_trophy", false))
		and trophy.global_position.y > regular_max_y,
		"story trophy remains in the deepest population band"
	)
	var population_rect := scene.encounter.get_population_water_rect()
	check(
		trophy.global_position.y
		>= population_rect.position.y + population_rect.size.y * 0.70,
		"largest fish occupies the deepest visible third"
	)
	_test_npc(scene.father)
	_test_pituacu_water_boundary(scene)
	_test_shore_lure_descent(scene.fishing, scene.encounter, EquipmentRegistry.BAIT_BOTTOM_LURE_ID)
	await _catch_species(scene, "tainha", false)
	check("act_3" not in game.completed_act_ids, "regular catch cannot complete act")
	await _catch_species(scene, "tucunare", true)
	check("act_3" not in game.completed_act_ids, "tucunaré cannot complete act")
	await _catch_species(scene, "traira", false)
	check("act_3" in game.completed_act_ids, "trophy completes act")
	check(game.is_act_unlocked("act_4"), "next act unlocked without invented map")
	check(scene.celebration_active, "celebration launched")
	check(father_visual.animation == &"celebrating", "Cristian joins celebration")
	check(game.pending_pituacu_celebration, "pending celebration saved")
	var count: int = game.fish_inventory.size()
	scene._apply_capture_progression("traira", FishAI.SizeClass.TROPHY, true)
	check(game.fish_inventory.size() == count and game.completed_act_ids.count("act_3") == 1, "idempotent progress")
	# Preserve pending ACT III save for separate-process recovery test.
	var pituacu_snapshot: Dictionary = saves._build_save_data()
	scene.queue_free()
	await get_tree().process_frame
	await _test_act2()
	saves._apply_save_data(pituacu_snapshot)
	check(saves.save_game(), "restore isolated pending save")
	# ACT I still loads its own production scene and established population.
	var dique: Node = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(dique)
	get_tree().current_scene = dique
	await get_tree().process_frame
	await get_tree().physics_frame
	check(dique != null, "ACT I scene startup")
	var natural_visual := dique.get_node("Hook/NaturalBaitVisual") as Node2D
	var artificial_visual := dique.get_node("Hook/ArtificialBaitVisual") as Node2D
	var universal_hook := dique.get_node("Hook/NaturalBaitVisual/UniversalHook") as Sprite2D
	var sinker := dique.get_node("Hook/NaturalBaitVisual/Sinker") as Sprite2D
	var worm_bait := dique.get_node("Hook/NaturalBaitVisual/WormBait") as Sprite2D
	var dough_bait := dique.get_node("Hook/NaturalBaitVisual/DoughBait") as Sprite2D
	var plug := dique.get_node("Hook/ArtificialBaitVisual/Plug") as Sprite2D
	dique._configure_terminal_visual("minhoca")
	check(
		natural_visual.visible and not artificial_visual.visible
		and worm_bait.visible and not dough_bait.visible,
		"ACT I worm bait uses its own image"
	)
	check(
		universal_hook.texture != null and sinker.texture != null
		and worm_bait.texture != null and dough_bait.texture != null,
		"ACT I natural terminal and bait images are assigned"
	)
	check(
		universal_hook.scale.is_equal_approx(Vector2.ONE * ArthurAct2EquipmentRig.TERMINAL_SCALE)
		and sinker.scale.is_equal_approx(universal_hook.scale)
		and plug.scale.is_equal_approx(universal_hook.scale)
		and worm_bait.scale.is_equal_approx(Vector2.ONE * ArthurAct2EquipmentRig.WORM_SCALE)
		and dough_bait.scale.is_equal_approx(Vector2.ONE * ArthurAct2EquipmentRig.DOUGH_SCALE),
		"ACT I uses the same tackle proportions as shore fishing"
	)
	dique._configure_terminal_visual("massa")
	check(
		natural_visual.visible and not artificial_visual.visible
		and dough_bait.visible and not worm_bait.visible,
		"ACT I dough bait uses its own image"
	)
	dique._configure_terminal_visual("artificial")
	check(
		artificial_visual.visible and not natural_visual.visible and plug.texture != null,
		"ACT I artificial bait image is assigned"
	)
	_test_dique_water_entry(dique)
	_test_dique_bite_contact(dique)
	var dique_tucunare := (load("res://scenes/Fish.tscn") as PackedScene).instantiate() as FishAI
	check(dique_tucunare.set_species(FishData.get_species("tucunare")), "Dique tucunaré uses the shared species data")
	dique_tucunare.normalized_size_ratio = tucunare_ratio
	dique_tucunare._apply_specimen_size()
	check(is_equal_approx(dique_tucunare.individual_length_cm, tucunare_length)
		and is_equal_approx(dique_tucunare.individual_weight, tucunare_weight)
		and dique_tucunare.sprite.scale.is_equal_approx(tucunare_sprite_scale),
		"same tucunaré specimen has the same length, weight, and sprite scale in both maps")
	dique_tucunare.free()
	dique.queue_free()
	await get_tree().process_frame
	_finish()

func _test_dique_water_entry(dique: Node) -> void:
	var splash := dique.get_node("WaterEntrySplash") as CPUParticles2D
	game.select_bait("minhoca")
	dique.cast_power = game.get_rod_power() * 0.55
	dique._do_cast()
	check(dique.current_phase == dique.Phase.CAST and not splash.emitting, "Dique waits for contact before emitting")
	for tick in range(600):
		if dique.current_phase != dique.Phase.CAST:
			break
		dique._process_cast(DT)
	check(dique.current_phase == dique.Phase.WAIT and splash.emitting, "Dique emits once when the cast touches water")
	check(
		splash.global_position.is_equal_approx(dique.hook_position)
			and is_equal_approx(splash.global_position.y, dique.WATER_SURFACE_Y),
		"Dique splash matches the cast contact point on the fishing surface"
	)

func _test_dique_bite_contact(dique: Node) -> void:
	_stop_tree_processing(dique)
	for bait_id: String in ["minhoca", "artificial"]:
		var species_id := "tilapia" if bait_id == "minhoca" else "tucunare"
		var fish := (load("res://scenes/Fish.tscn") as PackedScene).instantiate() as FishAI
		check(fish.set_species(FishData.get_species(species_id)), "Dique bite fixture has calibrated mouth")
		fish.force_size_class(FishAI.SizeClass.SMALL)
		dique.fish_container.add_child(fish)
		fish.set_physics_process(false)
		game.unlock_bait(bait_id)
		game.select_bait(bait_id)
		dique._enter_phase(dique.Phase.WAIT)
		dique._configure_terminal_visual(bait_id)
		dique.hook_position = Vector2(1020.0, 665.0)
		dique.hook_sprite.global_position = dique.hook_position
		dique.cast_origin_x = dique.hook_position.x
		dique.lure_velocity = Vector2.ZERO
		var candidates: Array[FishAI] = [fish]
		dique.fish_in_scene = candidates
		var contact: Vector2 = dique.get_bait_contact_global_position()
		fish.set_facing_left(true)
		var mouth_offset := fish.get_mouth_anchor_global_position() - fish.global_position
		fish.global_position = contact - mouth_offset + Vector2(28.0, 0.0)
		for tick in range(240):
			if dique.current_phase != dique.Phase.WAIT:
				break
			dique._process_wait(DT)
			fish._physics_process(DT)
		check(dique.current_phase == dique.Phase.HOOK, "Dique fish reaches and bites the bait: " + bait_id)
		_check_bite_contact(fish, dique.get_bait_contact_global_position(), dique._get_tackle_line_attachment(), "Dique " + bait_id)
		if bait_id == "artificial":
			check(dique._get_tackle_line_attachment().x < dique.get_bait_contact_global_position().x, "Dique plug tow eye stays outside the left-facing mouth")
		dique._release_fish()

func _check_bite_contact(fish: FishAI, contact: Vector2, line_attachment: Vector2, label: String) -> void:
	check(contact.distance_to(fish.get_mouth_anchor_global_position()) < 0.1, label + " mouth meets the bait")
	check(line_attachment.distance_to(contact) > 8.0, label + " line attachment stays separate from the bite")

func _test_pituacu_water_boundary(scene: PituacuEnvironment) -> void:
	var fishing := scene.fishing
	check(is_equal_approx(fishing.water_surface_y, 1080.0), "Pituaçu water surface matches visible shoreline")
	var cast_origin := Vector2(1800, 900)
	var above := fishing._apply_ato_2_water_contact(Vector2(1900, 1000), Vector2(1910, 1079), Vector2(0, 100), cast_origin, 1.0)
	check(not above.contact, "airborne lure above the shoreline does not enter water")
	var in_water := fishing._apply_ato_2_water_contact(Vector2(1900, 1079), Vector2(1910, 1080), Vector2(0, 100), cast_origin, 1.0)
	check(in_water.contact, "cast contacts water at the visible shoreline")
	fishing.cancel_fishing()
	fishing.controller.set_facing_left(false)
	fishing.request_aim()
	fishing.cast_power = game.get_rod_power() * 0.55
	fishing._start_cast()
	var splash := fishing.water_entry_splash
	check(not splash.emitting, "Pituaçu leaves the emitter idle while the bait is airborne")
	for i in range(600):
		if fishing.current_phase != ArthurFishingFoundation.Phase.CAST:
			break
		fishing._process_cast(DT)
	if not check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "boundary test reaches water"):
		return
	check(splash.emitting and fishing._water_entry_splash_played, "Pituaçu emits as the cast crosses the lagoon edge")
	check(is_equal_approx(splash.global_position.y, fishing.water_surface_y), "Pituaçu splash sits on the visible shoreline")
	var domain := fishing.lure_water_domain
	var entry := domain.to_local(splash.global_position)
	check(Geometry2D.is_point_in_polygon(entry + Vector2.DOWN, domain.polygon), "Pituaçu splash is within the horizontal limits of fishable water")
	fishing.lure_position = Vector2(fishing.lure_position.x, 1081.0)
	fishing.lure_velocity = Vector2.ZERO
	fishing._process_wait_with_reel(0.1, true)
	check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT and fishing.terminal_out_of_water, "reaching the surface starts the out-of-water retrieval")
	check(fishing.fishing_line.visible and fishing.equipment_rig.terminal_rig.visible, "line and tackle stay visible above water")
	check(fishing.encounter_controller.selected_fish == null, "leaving water releases a selected fish")
	var surface_position := fishing.lure_position
	fishing._process_wait_with_reel(0.2, false)
	check(fishing.lure_position.is_equal_approx(surface_position), "releasing reel holds the tackle out of water")
	fishing._process_wait_with_reel(0.2, true)
	check(fishing.lure_position.y < fishing.water_surface_y and fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "reeling continues above the water")
	for i in range(500):
		if fishing.current_phase != ArthurFishingFoundation.Phase.WAIT:
			break
		fishing._process_wait_with_reel(DT, true)
	check(fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE and not fishing.terminal_out_of_water, "completed retrieval returns to navigation")

func _test_shore_lure_descent(fishing: ArthurFishingFoundation, encounter: ShoreFishingEncounter, bait_id: String) -> void:
	var previous_bait: String = game.current_bait
	game.unlock_bait(bait_id)
	check(game.select_bait(bait_id), "bait equipped for the depth check: " + bait_id)
	var floor_y := fishing._get_lure_environment_bottom_y()
	check(is_equal_approx(floor_y, 1500.0), "shore fishing domain reaches the authored bed")
	var retry_times: Dictionary = {}
	for fish: FishAI in encounter.get_active_fish():
		retry_times[fish] = int(fish.get_meta("bite_retry_after_msec", 0))
		fish.set_meta("bite_retry_after_msec", 2147483647)
	for hold_sink: bool in [false, true]:
		fishing.cancel_fishing()
		fishing.controller.set_facing_left(false)
		fishing.request_aim()
		fishing.cast_power = game.get_rod_power() * 0.30
		fishing._start_cast()
		for tick in range(600):
			if fishing.current_phase != ArthurFishingFoundation.Phase.CAST:
				break
			fishing._process_cast(DT)
		var limit_y := fishing.get_valid_terminal_endpoint_rect().end.y
		var elapsed_ticks := 0
		if hold_sink:
			Input.action_press("afundar_isca")
		while (
			fishing.current_phase == ArthurFishingFoundation.Phase.WAIT
			and elapsed_ticks < 9000
			and fishing.lure_position.y < limit_y - 0.01
		):
			fishing._process_wait(DT)
			elapsed_ticks += 1
		Input.action_release("afundar_isca")
		var terminal_y := fishing.equipment_rig.get_terminal_line_point().y
		var tackle_y := terminal_y if EquipmentRegistry.is_artificial_bait(bait_id) else fishing.equipment_rig.get_bait_contact_global_position().y
		var floor_clearance := floor_y - tackle_y
		check(is_equal_approx(terminal_y, limit_y) and floor_clearance >= 0.0 and floor_clearance <= 12.0, "%s reaches the bed, manual sink=%s" % [bait_id, hold_sink])
		var line := fishing.fishing_line
		if check(line.get_point_count() > 0, "fishing line is drawn at the bed"):
			var line_tip := line.to_global(line.get_point_position(line.get_point_count() - 1))
			check(line_tip.is_equal_approx(fishing.get_line_terminal_attachment_global_position()), "fishing line follows the terminal to the bed")
		fishing._process_wait(DT)
		check(is_equal_approx(fishing.lure_position.y, limit_y), "terminal rests at the legal depth")
		print("SHORE_LURE_DEPTH bait=%s manual=%s depth=%.1f clearance=%.1f seconds=%.2f" % [bait_id, hold_sink, tackle_y, floor_clearance, elapsed_ticks * DT])
	fishing.cancel_fishing()
	game.select_bait(previous_bait)
	for fish: FishAI in retry_times:
		fish.set_meta("bite_retry_after_msec", retry_times[fish])

func _stop_tree_processing(node: Node) -> void:
	node.set_physics_process(false)
	for child: Node in node.get_children():
		_stop_tree_processing(child)

func _catch_species(scene: Node, species_id: String, left: bool) -> void:
	var fishing: ArthurFishingFoundation = scene.get_node("Arthur/FishingAdapter")
	var encounter: ShoreFishingEncounter = fishing.encounter_controller
	fishing.cancel_fishing()
	for i in range(4):
		encounter._process_population_lifecycle(1.0)
		await get_tree().process_frame
	var candidates := encounter.get_active_fish(species_id)
	if not check(not candidates.is_empty(), "fish exists: " + species_id):
		return
	var fish := candidates[0]
	var bait_id := "minhoca"
	match species_id:
		"tucunare": bait_id = "artificial"
		"carapicu": bait_id = "camarao"
		"corre_costa": bait_id = "sardinha"
		"pampo_galhudo": bait_id = EquipmentRegistry.BAIT_COASTAL_PLUG_ID
		"traira": bait_id = EquipmentRegistry.BAIT_BOTTOM_LURE_ID
	if bait_id in ["camarao", "sardinha"] or bait_id in EquipmentRegistry.REGIONAL_BAIT_IDS:
		game.unlock_bait(bait_id)
	check(game.select_bait(bait_id), species_id + " equips the selected bait")
	fishing.controller.set_facing_left(left)
	fishing.request_aim()
	# Keep the larger ACT III trophy away from the far shoreline boundary so
	# its full readable body can align the authored mouth anchor with the bait.
	fishing.cast_power = game.get_rod_power() * (0.30 if species_id == "traira" else 0.55)
	var terminal_session_before := fishing.equipment_rig.terminal_session_id
	var projected_cast_origin := fishing.equipment_rig.get_projected_cast_tip_global_position(fishing.visual.cast_release_frame, fishing.aim_angle) if fishing.visual.cast_release_frame >= 0 else Vector2.ZERO
	fishing._start_cast()
	if fishing.visual.cast_release_frame >= 0:
		check(fishing._cast_pending, "ACT II waits for authored release")
		check(not fishing.fishing_line.visible and not fishing.equipment_rig.terminal_rig.visible, "no airborne tackle during windup")
		fishing._process_cast(0.4)
		check(fishing._cast_pending and fishing.equipment_rig.terminal_session_id == terminal_session_before, "windup does not launch early")
	for i in range(600):
		if fishing.current_phase != ArthurFishingFoundation.Phase.CAST:
			break
		fishing._process_cast(DT)
	if not check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, species_id + " cast reaches water"):
		return
	if fishing.use_flexible_line:
		check(is_equal_approx(fishing.lure_position.y, fishing.water_surface_y), "line enters the water at the surface")
		var splash := fishing.water_entry_splash
		if check(splash != null, "Itacimirim has a water entry emitter"):
			check(not fishing._water_entry_splash_played, "splash waits for the fishable boundary")
		var line := fishing.fishing_line
		var waiting_grip := fishing.equipment_rig.rod_grip.position
		check(line.to_global(line.points[0]).distance_to(fishing.equipment_rig.get_rod_tip().global_position) < 0.1, "line stays attached when the rod changes to WAIT")
		for tick in range(26):
			fishing._process_wait_with_reel(DT, false)
		if splash != null:
			for tick in range(120):
				if fishing._water_entry_splash_played or fishing.current_phase != ArthurFishingFoundation.Phase.WAIT:
					break
				fishing._process_wait_with_reel(DT, false)
			if check(fishing._water_entry_splash_played and splash.emitting and splash.one_shot, "entering the fishable area starts a single burst"):
				var entry_position := splash.global_position
				var domain := fishing.lure_water_domain
				var entry := domain.to_local(entry_position)
				check(Geometry2D.is_point_in_polygon(entry + Vector2.DOWN, domain.polygon), "splash is next to fishable water")
				check(not Geometry2D.is_point_in_polygon(entry + Vector2.UP, domain.polygon), "splash is aligned with the upper boundary")
				fishing._process_wait_with_reel(DT, false)
				check(splash.global_position.is_equal_approx(entry_position), "splash stays at the boundary as the lure sinks")
		check(fishing.lure_position.y > fishing.water_surface_y and fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "line settles underwater in the waiting phase")
		check(fishing.visual.sprite.animation == &"wait" and fishing.visual.sprite.frame == 0, "Arthur enters the waiting pose as the bait sinks")
		check(fishing.equipment_rig.rod_grip.position.is_equal_approx(waiting_grip), "the rod grip stays steady as the bait sinks")
	check(fishing.equipment_rig.terminal_session_id == terminal_session_before + 1, "one launch per cast")
	if bait_id in EquipmentRegistry.REGIONAL_BAIT_IDS:
		check(fishing.equipment_rig.is_plug_active() and fishing.equipment_rig.active_bait_id == bait_id, species_id + " renders the regional lure on the terminal")
	if fishing.visual.cast_release_frame >= 0:
		check(fishing.cast_origin_position.is_equal_approx(projected_cast_origin), "preview origin matches authored cast release")
		for frame_index: int in range(0, fishing.visual.sprite.sprite_frames.get_frame_count(&"wait"), 12):
			fishing.visual.sprite.set_frame_and_progress(frame_index, 0.0)
			var grip := fishing.equipment_rig.get_grip_position_for_state(ArthurAct2Visual.State.WAIT, frame_index)
			if left:
				grip.x = -grip.x
			check(fishing.equipment_rig.rod_grip.global_position.is_equal_approx(fishing.visual.to_global(grip)), "rod follows fishing hand in both directions")
	for other: FishAI in encounter.get_active_fish():
		other.set_meta("bite_retry_after_msec", 2147483647)
	if fishing.animate_empty_retrieval:
		fishing._process_wait_with_reel(DT, true)
		check(fishing.current_phase == ArthurFishingFoundation.Phase.WAIT, "empty retrieval does not start a fish fight")
		check(fishing.visual.sprite.animation == &"fight" and fishing.visual.sprite.is_playing(), "empty retrieval plays Fishing loop")
		check(fishing.equipment_rig.active_state == ArthurAct2Visual.State.FIGHT, "empty retrieval rod follows Fishing hands")
		fishing.visual.sprite.frame = 8
		fishing._process_wait_with_reel(DT, true)
		check(fishing.visual.sprite.frame == 8, "held retrieval does not reset animation each tick")
		fishing._process_wait_with_reel(DT, false)
		check(fishing.visual.sprite.animation == &"wait" and fishing.equipment_rig.active_state == ArthurAct2Visual.State.WAIT, "release restores wait pose and rod")
		fishing._process_wait_with_reel(DT, true)
		fishing._process_wait_with_reel(DT, true, 1.0)
		check(fishing.visual.sprite.animation == &"wait", "sinking override stops retrieval animation")
	fish.set_meta("bite_retry_after_msec", 0)
	fish.state = FishAI.State.SWIM
	var hook := encounter.get_bite_hook_contact_global_position()
	fish.global_position = hook + Vector2(-100 if left else 100, 0)
	fish.set_facing_left(not left)
	var mouth_offset := fish.get_mouth_anchor_global_position() - fish.global_position
	fish.global_position.x = hook.x - mouth_offset.x + (-20.0 if left else 20.0)
	var safe_y: Vector2 = encounter._get_safe_root_y_range_at_x(fish, fish.global_position.x)
	fish.global_position.y = (safe_y.x + safe_y.y) * 0.5
	# Controlled encounter location, not injected bite/success/stamina.
	fishing.lure_position.y += fish.get_mouth_anchor_global_position().y - hook.y
	fishing.lure_velocity = Vector2.ZERO
	fishing.lure_anchor.global_position = fishing.lure_position
	fishing.equipment_rig.update_terminal(fishing.lure_position, 0.0, false, 0.0)
	var immediate_reel_test := species_id in ["traira", "carapicu"]
	var reel_during_bite := false
	for i in range(1800):
		if fishing.current_phase != ArthurFishingFoundation.Phase.WAIT:
			break
		if immediate_reel_test and fish.is_biting():
			Input.action_press("recolher")
			reel_during_bite = true
		fishing._process_wait_with_reel(DT, reel_during_bite, 0.0)
		Input.action_release("recolher")
		fish._physics_process(DT)
		encounter._physics_process(DT)
	if immediate_reel_test:
		if not check(reel_during_bite and fishing.current_phase == ArthurFishingFoundation.Phase.FIGHT, species_id + " immediate reel commits bite and hooks fish"):
			print(encounter.last_bite_diagnostic)
			return
	else:
		if not check(fishing.current_phase == ArthurFishingFoundation.Phase.HOOK, species_id + " natural approach and bite"):
			print(encounter.last_bite_diagnostic)
			return
	_check_bite_contact(fish, fishing.equipment_rig.get_bait_contact_global_position(), fishing.get_line_terminal_attachment_global_position(), species_id)
	if EquipmentRegistry.is_artificial_bait(bait_id):
		var mouth_x := fishing.equipment_rig.get_bait_contact_global_position().x
		var tow_offset := fishing.get_line_terminal_attachment_global_position().x - mouth_x
		check(tow_offset * (-1.0 if fish.sprite.flip_h else 1.0) > 8.0, species_id + " plug tow eye stays outside the mouth")
	if not immediate_reel_test:
		if fishing.animate_hook_on_success:
			check(fishing.visual.get_current_state() == ArthurAct2Visual.State.WAIT, "bite waits for player before hook animation")
		Input.action_press("fisgar")
		fishing._process_hook(DT)
		Input.action_release("fisgar")
	if not check(fishing.current_phase == ArthurFishingFoundation.Phase.FIGHT, species_id + " hook input"):
		print(encounter.last_bite_diagnostic)
		return
	if fishing.animate_hook_on_success:
		check(fishing.visual.get_current_state() == ArthurAct2Visual.State.HOOK and fishing._hook_presentation_remaining > 0.0, "successful input shows hook while fight starts immediately")
	for i in range(7200):
		if i == 40 and fishing.current_phase == ArthurFishingFoundation.Phase.FIGHT:
			check(fishing.visual.get_current_state() == ArthurAct2Visual.State.FIGHT, "hook transitions to fishing presentation")
		if fishing.current_phase != ArthurFishingFoundation.Phase.FIGHT:
			break
		var reel := encounter.resistance_state == FishingFightRules.ResistanceState.OPPORTUNITY or encounter.fish_stamina <= 0.01
		if encounter.line_tension > game.get_line_strength() * 0.6:
			reel = false
		if reel:
			Input.action_press("recolher")
		else:
			Input.action_release("recolher")
		fishing._process_fight(DT)
		if i == 40 and fishing.current_phase == ArthurFishingFoundation.Phase.FIGHT:
			_check_bite_contact(fish, fishing.equipment_rig.get_bait_contact_global_position(), fishing.get_line_terminal_attachment_global_position(), species_id + " fight")
	Input.action_release("recolher")
	if not check(fishing.current_phase == ArthurFishingFoundation.Phase.LANDING_VISUAL, species_id + " shared fight and capture eligibility"):
		return
	for i in range(120):
		if fishing.current_phase != ArthurFishingFoundation.Phase.LANDING_VISUAL:
			break
		fishing._process_landing_visual(DT)
	check(fishing.current_phase == ArthurFishingFoundation.Phase.CATCH, species_id + " landing")
	check(encounter.capture_card.visible, species_id + " capture card follows committed catch")
	check(encounter.capture_card._details.text == "%.2f kg · %.1f cm" % [fish.individual_weight, fish.individual_length_cm], species_id + " capture displays the spawned specimen measurements")
	if not game.fish_inventory.is_empty():
		check(is_equal_approx(float(game.fish_inventory.back().weight), fish.individual_weight), species_id + " inventory stores the measured weight")
	check(encounter.capture_card.effect.animation == &"capture", species_id + " AutoSprite capture effect")
	check(
		fishing.equipment_rig.rod_grip.visible != fishing.visual.catch_hides_rod,
		species_id + " catch equipment matches celebration pose"
	)
	fishing._process_catch(1.1)
	await get_tree().process_frame
	await get_tree().process_frame
	_stop_tree_processing(scene)
	encounter._process_population_lifecycle(1.0)
	check(int(game.caught_fish.get(species_id, {}).get("count", 0)) > 0, species_id + " committed")
	print("ACT3_CYCLE_OK: ", species_id, " left=", left)

func _test_npc(npc: CristianFishingNPC) -> void:
	npc.set_process(false)
	npc.eligible = false
	check(not npc.begin_cast(true), "NPC blocked during critical gameplay")
	npc.eligible = true
	var walk_home := npc.position.x
	npc.opportunity_remaining = 30.0
	npc._walk_delay_remaining = 0.0
	npc._process(0.1)
	check(npc.state == CristianFishingNPC.State.WALKING, "Cristian starts a short walk between casts")
	npc._process(npc._walk_extent / npc.walk_speed)
	check(npc.position.x < walk_home, "Cristian walks toward the tree")
	npc._process(npc._walk_extent / npc.walk_speed + 0.01)
	check(npc.state == CristianFishingNPC.State.WAITING and is_equal_approx(npc.position.x, walk_home), "Cristian returns to his fishing spot")
	npc.cooldown_remaining = 0.0
	npc._casts_until_snag = 2
	npc.opportunity_remaining = 0.0
	npc._process(0.1)
	check(npc.state == CristianFishingNPC.State.CASTING and not npc._will_snag, "NPC starts autonomous water cast")
	check(
		npc._cast_target.x >= npc.water_target_x.x
		and npc._cast_target.x <= npc.water_target_x.y
		and npc._cast_target.y >= npc.water_target_y.x
		and npc._cast_target.y <= npc.water_target_y.y,
		"NPC chooses a random target inside authored water range"
	)
	npc._process(0.95)
	check(npc.state == CristianFishingNPC.State.FISHING, "NPC lure waits in water")
	check(npc._water_wait_duration >= 20.0 and npc._water_wait_duration <= 35.0, "NPC fishing wait uses the longer interval")
	npc._process(15.0)
	check(npc.state == CristianFishingNPC.State.FISHING, "NPC continues fishing after 15 seconds")
	npc._process(npc._water_wait_duration - 15.0 + 0.1)
	check(npc.state == CristianFishingNPC.State.RECOVERING, "NPC retrieves water cast")
	npc._process(1.5)
	check(npc.state == CristianFishingNPC.State.WAITING, "NPC completes autonomous water cast")
	npc.opportunity_remaining = 0.0
	npc._process(0.1)
	check(npc.state == CristianFishingNPC.State.CASTING and npc._will_snag, "random cast interval selects the tree")
	var branch_anchor := npc.get_node(npc.branch_anchor_path) as Node2D
	var tree := branch_anchor.get_parent() as Sprite2D
	var branch_pixel := tree.to_local(branch_anchor.global_position) + Vector2(tree.texture.get_size()) * 0.5
	check(tree.texture.get_image().get_pixelv(Vector2i(branch_pixel)).a > 0.5, "snag anchor lies on the visible tree")
	check(npc.to_global(npc._cast_target).distance_to(branch_anchor.global_position) < 0.01, "snag target follows the tree anchor")
	npc._process(0.95)
	check(npc.state == CristianFishingNPC.State.SNAGGED, "NPC bait reaches branch")
	check(npc.get_node("SnagLabel").visible, "NPC gag readable during quiet gameplay")
	npc.eligible = false
	npc._process(0.1)
	check(not npc.get_node("SnagLabel").visible, "NPC gag emphasis suppressed during fight or off camera")
	check(npc.elapsed > 0.0, "NPC recovery continues during critical gameplay")
	npc.suspended = true
	var before := npc.elapsed
	npc._process(20.0)
	check(npc.elapsed == before, "NPC paused")
	check(not npc.get_node("SnagLabel").visible, "NPC gag hidden during modal pause")
	npc.suspended = false
	npc._process(4.0)
	npc._process(1.5)
	check(npc.state == CristianFishingNPC.State.WAITING, "NPC recovers")
	check(not npc.begin_cast(true), "NPC cannot restart while gameplay remains critical")
	npc.eligible = true
	npc.begin_cast(true)
	npc._process(1.0)
	check(npc.snag_count == 1, "NPC cooldown prevents repeated gag")

func _test_population_entrance(encounter: ShoreFishingEncounter) -> void:
	for fish: FishAI in encounter.get_active_fish():
		if fish.state != FishAI.State.ENTERING:
			continue
		var before := fish.global_position
		var camera := encounter.fishing.get_parent().get_node("CameraRig/Camera2D") as Camera2D
		var half_body := fish._get_maximum_visual_half_width()
		check(before.x + half_body < camera.limit_left or before.x - half_body > camera.limit_right, "new fish starts entirely beyond camera travel limits")
		encounter._contain_fish(fish)
		check(fish.global_position == before, "shore entrance preserves offscreen spawn position")
		check(encounter._is_population_fish_protected(fish), "shore entrance cannot be removed as irrelevant before arrival")
		var safe := fish.entrance_safe_root_bounds
		check(fish.entrance_fully_visible_center_x >= safe.x and fish.entrance_fully_visible_center_x <= safe.y, "entrance transition occurs within legal swimming bounds")

func _test_shore_hand_grip(fishing: ArthurFishingFoundation, state: ArthurAct2Visual.State) -> void:
	var visual := fishing.visual
	var sprite := visual.sprite
	var rig := fishing.equipment_rig
	var animation := ArthurAct2Visual.STATE_NAMES[state]
	var frame_count := sprite.sprite_frames.get_frame_count(animation)
	check(rig._get_frame_grips_for_state(state).size() == frame_count, "every %s frame has a hand anchor" % animation)
	if state == ArthurAct2Visual.State.CAST:
		check(rig.cast_angle_offsets_by_frame.size() == frame_count, "every cast frame has an authored rod angle")
	var artwork_by_sheet := {}
	for left: bool in [false, true]:
		fishing.controller.set_facing_left(left)
		visual.play_state(state)
		rig.apply_rod_state(state, fishing.aim_angle)
		for frame_index in range(frame_count):
			sprite.set_frame_and_progress(frame_index, 0.0)
			var frame := sprite.sprite_frames.get_frame_texture(animation, frame_index) as AtlasTexture
			if not artwork_by_sheet.has(frame.atlas):
				artwork_by_sheet[frame.atlas] = frame.atlas.get_image()
			var artwork: Image = artwork_by_sheet[frame.atlas]
			var grip_in_sprite := sprite.to_local(rig.rod_grip.global_position)
			if left:
				grip_in_sprite.x = -grip_in_sprite.x
			var pixel := Vector2i((frame.region.get_center() + grip_in_sprite - sprite.offset).round())
			check(
				Rect2i(frame.region).has_point(pixel) and artwork.get_pixelv(pixel).a > 0.9,
				"%s grip overlaps the character art at frame %d, left=%s" % [animation, frame_index, left]
			)
			if state == ArthurAct2Visual.State.CAST:
				check(
					rig.get_rod_tip().global_position.is_equal_approx(rig.get_projected_cast_tip_global_position(frame_index, fishing.aim_angle)),
					"cast rod tip follows the frame pose at frame %d, left=%s" % [frame_index, left]
				)
	fishing.controller.set_facing_left(false)
	visual.play_state(ArthurAct2Visual.State.IDLE)
	rig.apply_rod_state(ArthurAct2Visual.State.IDLE)

func _test_act2() -> void:
	game.reset_new_game()
	game.complete_act("act_1")
	game.select_map_destination("itacimirim")
	var scene: Node = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await get_tree().process_frame
	var act2_visual := scene.get_node("Arthur/ArthurVisual") as ArthurAct2Visual
	_test_multiframe_action_contract(scene.get_node("Arthur") as ArthurGroundController, 1)
	_test_shore_hand_grip(scene.fishing, ArthurAct2Visual.State.CAST)
	_test_natural_bait_visual(scene.get_node("Arthur") as ArthurGroundController)
	_test_population_entrance(scene.encounter)
	check(not scene.underwater.visible, "ACT II hides underwater and fish before casting")
	var camera_rig := scene.get_node("Arthur/CameraRig") as ItacimirimCameraController
	var half_height := get_viewport().get_visible_rect().size.y / camera_rig.camera.zoom.y * 0.5
	check(
		camera_rig.camera.global_position.y + half_height <= 1080.01,
		"ACT II navigation camera stays within surface artwork"
	)
	scene.fishing.request_aim()
	check(scene.underwater.visible and camera_rig.has_started_fishing, "ACT II first aim unlocks partial underwater view")
	scene.fishing.cancel_fishing()
	check(scene.underwater.visible, "ACT II navigation retains partial underwater view after interaction")
	var act2_idle := act2_visual.sprite.sprite_frames.get_frame_texture(&"idle", 0)
	var act2_idle_source := (act2_idle as AtlasTexture).atlas if act2_idle is AtlasTexture else act2_idle
	check(
		act2_idle_source.resource_path.begins_with(
			"res://assets/acts/act_2/characters/arthur/frames/"
		),
		"ACT II keeps approved Arthur visual"
	)
	_stop_tree_processing(scene)
	_test_shore_lure_descent(scene.fishing, scene.encounter, "minhoca")
	_test_shore_lure_descent(scene.fishing, scene.encounter, EquipmentRegistry.BAIT_COASTAL_PLUG_ID)
	for species_id: String in ["carapicu", "corre_costa", "pampo_galhudo", "bagre_bandeira"]:
		for swimmer: FishAI in scene.encounter.get_active_fish(species_id):
			if swimmer.state == FishAI.State.ENTERING:
				var entrance_position := swimmer.global_position
				scene.encounter._contain_fish(swimmer)
				check(swimmer.global_position == entrance_position, "ACT II containment never teleports an entering fish")
				swimmer._process_entrance(DT)
				check(swimmer.global_position.distance_to(entrance_position) <= swimmer.speed * DT + 0.01, "ACT II entrance advances at swimming speed")
			var safe_x: Vector2 = scene.encounter._get_safe_root_x_range(swimmer)
			var previous_target := swimmer.swim_target
			var reached_left := false
			var reached_right := false
			for attempt in range(160):
				swimmer._pick_new_target()
				reached_left = reached_left or swimmer.swim_target.x <= safe_x.x + 20.0
				reached_right = reached_right or swimmer.swim_target.x >= safe_x.y - 20.0
				check(swimmer.swim_target.x >= safe_x.x - 0.01 and swimmer.swim_target.x <= safe_x.y + 0.01, "ACT II swim target respects body margins")
			check(reached_left and reached_right, "ACT II swim destinations reach both fishing-area extremities: " + species_id)
			swimmer.swim_target = previous_target
		await _catch_species(scene, species_id, species_id == "corre_costa")
	check(game.pending_mare_mansa_cutscene, "ACT II narrative still triggered")
	scene.queue_free()
	await get_tree().process_frame

func _test_resume() -> void:
	check(game.pending_pituacu_celebration and "act_3" in game.completed_act_ids, "pending recovered in new process")
	check(game.player_age == 12 and game.current_map_id == "pituacu", "age and map restored")
	var count: int = game.fish_inventory.size()
	var scene: PituacuEnvironment = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await get_tree().process_frame
	check(scene.celebration_active, "resume presentation")
	scene.finish_celebration()
	check(not game.pending_pituacu_celebration, "skip clears pending")
	check(game.fish_inventory.size() == count, "resume does not duplicate fish")
	scene.queue_free()
	await get_tree().process_frame

func _finish() -> void:
	# Let queued audio-server work retire after the last scene is freed.
	await get_tree().create_timer(0.25).timeout
	print("ACT3_INTEGRATION_OK" if failures == 0 else "ACT3_INTEGRATION_FAILED: %d" % failures)
	get_tree().quit(0 if failures == 0 else 1)

