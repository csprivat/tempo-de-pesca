class_name ArthurFishingFoundation
extends Node

## Deliberately small Phase 3 adapter. It preserves the established input
## convention and composes FishingLineSimulation instead of copying the ACT I
## fight, fish population, UI, save, or boat-specific state machine.

enum Phase { NAVIGATE, AIM, CAST, WAIT, HOOK, FIGHT, LANDING_VISUAL, CATCH }

signal phase_changed(phase: int)

const UNDERWATER_GAMEPLAY_TOP: float = 900.0
const FOREGROUND_OCCLUSION_BOTTOM_Y: float = 1080.0
const REQUIRED_TERMINAL_SCREEN_CLEARANCE: float = 24.0
const SETTLED_LURE_DEPTH: float = 1120.0
const WATER_ENTRY_DURATION: float = 0.42
const LATERAL_ENTRY_RETENTION: float = 0.05
const FLEXIBLE_LINE := preload("res://scripts/FlexibleFishingLineSimulation.gd")
const TERMINAL_VIEWPORT_PADDING: float = 8.0
const MIN_HORIZONTAL_CAST_GAP: float = 28.0
const TERMINAL_HORIZONTAL_INSET: float = (
	ArthurAct2EquipmentRig.MAX_TERMINAL_HORIZONTAL_EXTENT
	+ TERMINAL_VIEWPORT_PADDING
)
const MIN_SETTLED_CAST_DISTANCE: float = (
	MIN_HORIZONTAL_CAST_GAP + TERMINAL_HORIZONTAL_INSET
)

@export var water_surface_y: float = 860.0
@export var reel_out_of_water: bool = false
@export var world_min_x: float = 120.0
@export var world_max_x: float = 1800.0
@export var enable_phase5b_equipment: bool = false
@export var use_flexible_line: bool = false
@export var animate_hook_on_success: bool = false
@export var animate_empty_retrieval: bool = false
@export var retrieval_tutorial_label_path: NodePath
@export var encounter_controller_path: NodePath
@export var lure_water_domain_path: NodePath

@onready var controller: ArthurGroundController = get_parent()
@onready var visual: ArthurAct2Visual = controller.get_node("ArthurVisual")
@onready var aim_preview: TrajectoryPreview = $AimPreview
@onready var lure_anchor: Marker2D = $LureAnchor
@onready var fishing_line: Line2D = $FishingLine
@onready var water_entry_splash := get_node_or_null("WaterEntrySplash") as CPUParticles2D
@onready var equipment_rig: ArthurAct2EquipmentRig = (
	get_node_or_null("EquipmentRig") as ArthurAct2EquipmentRig
)
@onready var game_state: Node = get_node("/root/GameState")
@onready var save_manager: Node = get_node("/root/SaveManager")
@onready var encounter_controller: Node = (
	get_node_or_null(encounter_controller_path)
	if not encounter_controller_path.is_empty()
	else null
)
@onready var lure_water_domain: Polygon2D = (
	get_node_or_null(lure_water_domain_path) as Polygon2D
	if not lure_water_domain_path.is_empty()
	else null
)

var current_phase: Phase = Phase.NAVIGATE
var aim_angle: float = -PI / 4.0
var cast_power: float = 0.0
var is_charging: bool = false
var lure_position: Vector2 = Vector2.ZERO
var lure_velocity: Vector2 = Vector2.ZERO
var cast_model := FishingCastModel.new()
var line_simulation := FishingLineSimulation.new()
var retrieval_tutorial_label: Label
var _control_tip_key := ""
var cast_settled: bool = false
var encounter_latched: bool = false
var retrieval_started: bool = false
var retrieval_moving: bool = false
var terminal_out_of_water: bool = false
var reset_in_progress: bool = false
var cast_origin_position: Vector2 = Vector2.ZERO
var cast_facing_sign: float = 1.0
var active_cast_terminal_session_id: int = -1
var _cast_pending: bool = false
var _cast_windup_remaining: float = 0.0
var _water_entry_elapsed: float = WATER_ENTRY_DURATION
var _water_entry_start: Vector2
var _water_entry_end: Vector2
var _water_entry_splash_played := false
var _hook_presentation_remaining: float = 0.0
var _control_tips_seen: Dictionary = {}
var _control_tip_tween: Tween
var _cast_audio: FishingCastAudio
var _bite_audio: FishingBiteAudio
var _retrieve_audio: FishingRetrieveAudio
var _loss_audio: FishingLossAudio

func _ready() -> void:
	if use_flexible_line:
		line_simulation = FLEXIBLE_LINE.new()
	_loss_audio = FishingLossAudio.new()
	_loss_audio.name = "FishingLossAudio"
	add_child(_loss_audio)
	if not retrieval_tutorial_label_path.is_empty():
		retrieval_tutorial_label = get_node_or_null(retrieval_tutorial_label_path) as Label
		if retrieval_tutorial_label != null:
			UISkin.instruction(retrieval_tutorial_label)
	if enable_phase5b_equipment:
		assert(equipment_rig != null, "Phase 5B equipment rig is missing")
		equipment_rig.bind_visual(visual)
		equipment_rig.configure_rod_level(game_state.rod_level)
		equipment_rig.set_facing_left(controller.facing_left)
		controller.facing_changed.connect(equipment_rig.set_facing_left)
		fishing_line.width = 1.25
		fishing_line.antialiased = true
	_enter_phase(Phase.NAVIGATE)
	_cast_audio = FishingCastAudio.new()
	_cast_audio.name = "FishingCastAudio"
	add_child(_cast_audio)
	_bite_audio = FishingBiteAudio.new()
	_bite_audio.name = "FishingBiteAudio"
	add_child(_bite_audio)
	_retrieve_audio = FishingRetrieveAudio.new()
	_retrieve_audio.name = "FishingRetrieveAudio"
	add_child(_retrieve_audio)

func request_aim() -> void:
	if current_phase == Phase.NAVIGATE:
		_enter_phase(Phase.AIM)

func cancel_fishing() -> void:
	if current_phase != Phase.NAVIGATE:
		_enter_phase(Phase.NAVIGATE)

func get_line_origin() -> Marker2D:
	return _get_effective_rod_tip()

func get_capture_reference_global_position() -> Vector2:
	return (controller.get_node("RodAttachment") as Marker2D).global_position

func get_cast_origin() -> Marker2D:
	return _get_effective_rod_tip()

func _physics_process(delta: float) -> void:
	if retrieval_tutorial_label != null and retrieval_tutorial_label.visible:
		retrieval_tutorial_label.text = SharedRuntimeUI.control_tip(_control_tip_key)
	match current_phase:
		Phase.AIM:
			_process_aim(delta)
		Phase.CAST:
			_process_cast(delta)
		Phase.WAIT:
			_process_wait(delta)
		Phase.HOOK:
			_process_hook(delta)
		Phase.FIGHT:
			_process_fight(delta)
		Phase.LANDING_VISUAL:
			_process_landing_visual(delta)
		Phase.CATCH:
			_process_catch(delta)
	_update_retrieve_audio()

func _update_retrieve_audio() -> void:
	var has_reel := equipment_rig != null and equipment_rig.has_active_reel()
	var reeling := false
	if current_phase == Phase.WAIT:
		reeling = retrieval_moving and Input.is_action_pressed(&"recolher")
	elif current_phase == Phase.FIGHT and encounter_controller != null:
		reeling = encounter_controller.get_hooked_fish() != null and Input.is_action_pressed(&"recolher")
	_retrieve_audio.set_retrieving(has_reel and reeling)

func _enter_phase(phase: Phase) -> void:
	if phase not in [Phase.WAIT, Phase.FIGHT] and _retrieve_audio != null:
		_retrieve_audio.set_retrieving(false)
	if phase != Phase.HOOK and _bite_audio != null:
		_bite_audio.end_bite()
	var previous_phase := current_phase
	_hook_presentation_remaining = 0.0
	reset_in_progress = true
	if phase != Phase.WAIT:
		retrieval_started = false
		retrieval_moving = false
		terminal_out_of_water = false
		_hide_wait_controls()
	current_phase = phase
	match phase:
		Phase.NAVIGATE:
			_cast_pending = false
			_cast_windup_remaining = 0.0
			cast_model.reset()
			if encounter_controller != null:
				encounter_controller.abort_encounter(previous_phase != Phase.CATCH)
			aim_preview.visible = false
			aim_preview.clear_preview()
			fishing_line.visible = false
			line_simulation.reset()
			visual.play_state(ArthurAct2Visual.State.IDLE)
			cast_settled = false
			encounter_latched = false
			if equipment_rig != null:
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.IDLE)
				equipment_rig.clear_terminal()
			active_cast_terminal_session_id = -1
			_hide_wait_controls()
		Phase.AIM:
			if encounter_controller != null:
				encounter_controller.capture_card.dismiss()
			_show_control_tip("instruction_aim", &"aim")
			aim_angle = -PI / 4.0
			cast_power = 0.0
			is_charging = false
			aim_preview.visible = true
			fishing_line.visible = false
			visual.play_state(ArthurAct2Visual.State.AIM)
			cast_settled = false
			encounter_latched = false
			if equipment_rig != null:
				equipment_rig.configure_rod_level(game_state.rod_level)
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.AIM, aim_angle)
				equipment_rig.clear_terminal()
		Phase.CAST:
			aim_preview.visible = false
			fishing_line.visible = not _cast_pending
			visual.play_state(ArthurAct2Visual.State.CAST)
			if equipment_rig != null:
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.CAST, aim_angle)
		Phase.WAIT:
			fishing_line.visible = true
			visual.play_state(ArthurAct2Visual.State.WAIT)
			cast_settled = true
			if equipment_rig != null:
				if equipment_rig.is_hooked_to_fish():
					equipment_rig.leave_hooked_mode()
					equipment_rig.update_terminal(
						lure_position, 0.0, false, 0.0
					)
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.WAIT)
			if use_flexible_line:
				_update_line(0.0, &"WAIT")
			_show_wait_controls()
		Phase.HOOK:
			fishing_line.visible = true
			var bite_visual_state := ArthurAct2Visual.State.WAIT if animate_hook_on_success else ArthurAct2Visual.State.HOOK
			visual.play_state(bite_visual_state)
			if animate_hook_on_success:
				# The bite ends the waiting loop; the strike still begins on success.
				visual.sprite.pause()
			if equipment_rig != null:
				equipment_rig.apply_rod_state(bite_visual_state)
			encounter_controller.begin_hook()
			_bite_audio.begin_bite(encounter_controller.get_hooked_fish())
			FishingHaptics.play_bite()
			if equipment_rig != null:
				equipment_rig.enter_hooked_mode(
					encounter_controller.get_hooked_fish()
				)
				equipment_rig.synchronize_hooked_terminal()
				_update_line(0.0, &"HOOK")
		Phase.FIGHT:
			fishing_line.visible = true
			var fight_visual_state := ArthurAct2Visual.State.FIGHT
			if animate_hook_on_success and previous_phase == Phase.HOOK:
				fight_visual_state = ArthurAct2Visual.State.HOOK
				var frames := visual.sprite.sprite_frames
				_hook_presentation_remaining = float(frames.get_frame_count(&"hook")) / frames.get_animation_speed(&"hook")
			visual.play_state(fight_visual_state)
			if equipment_rig != null:
				equipment_rig.apply_rod_state(fight_visual_state)
			encounter_controller.begin_fight()
			if not _control_tips_seen.has(&"fight"):
				_control_tips_seen[&"fight"] = true
				encounter_controller.fight_hud.show_intro(4.0)
			if equipment_rig != null and not equipment_rig.is_hooked_to_fish():
				equipment_rig.enter_hooked_mode(
					encounter_controller.get_hooked_fish()
				)
			if equipment_rig != null:
				equipment_rig.synchronize_hooked_terminal()
				_update_line(0.0, &"FIGHT")
		Phase.LANDING_VISUAL:
			fishing_line.visible = true
			visual.play_state(ArthurAct2Visual.State.FIGHT)
			if equipment_rig != null:
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.FIGHT)
			encounter_controller.begin_landing_visual()
			if equipment_rig != null:
				equipment_rig.synchronize_hooked_terminal()
				_update_line(0.0, &"FIGHT")
		Phase.CATCH:
			fishing_line.visible = false
			visual.play_state(ArthurAct2Visual.State.CATCH)
			if equipment_rig != null:
				equipment_rig.leave_hooked_mode()
				# Victory raises both hands; legacy catch poses still hold the rod.
				equipment_rig.apply_rod_state(
					ArthurAct2Visual.State.CATCH if visual.catch_hides_rod
					else ArthurAct2Visual.State.WAIT
				)
			encounter_controller.begin_catch()
	phase_changed.emit(current_phase)
	reset_in_progress = false

func _process_aim(delta: float) -> void:
	aim_angle = FishingCastModel.advance_aim(aim_angle,
		Input.is_action_pressed("mover_esquerda"), Input.is_action_pressed("mover_direita"), delta)
	if equipment_rig != null:
		equipment_rig.apply_rod_state(ArthurAct2Visual.State.AIM, aim_angle)
	if Input.is_action_pressed(&"arremessar"):
		is_charging = true
		cast_power = FishingCastModel.advance_charge(cast_power, game_state.get_rod_power(), delta)
	_draw_aim_preview()
	if is_charging and Input.is_action_just_released(&"arremessar"):
		_start_cast()

func _start_cast() -> void:
	if not game_state.has_bait(game_state.current_bait):
		is_charging = false
		return
	is_charging = false
	if visual.cast_release_frame >= 0:
		_cast_pending = true
		_cast_windup_remaining = float(visual.cast_release_frame) / visual.sprite.sprite_frames.get_animation_speed(&"cast")
		_enter_phase(Phase.CAST)
		return
	_launch_cast()
	_enter_phase(Phase.CAST)

func _launch_cast() -> void:
	_water_entry_elapsed = WATER_ENTRY_DURATION
	_water_entry_splash_played = false
	if equipment_rig != null:
		equipment_rig.configure_rod_level(game_state.rod_level)
		equipment_rig.apply_rod_state(ArthurAct2Visual.State.CAST, aim_angle)
	cast_origin_position = _get_effective_rod_tip().global_position
	cast_facing_sign = -1.0 if controller.facing_left else 1.0
	cast_model.begin_cast(
		cast_origin_position,
		aim_angle,
		cast_power,
		game_state.get_rod_power(),
		cast_facing_sign < 0.0
	)
	lure_position = cast_model.position
	lure_velocity = cast_model.velocity
	lure_anchor.global_position = lure_position
	if equipment_rig != null:
		equipment_rig.configure_terminal(game_state.current_bait, lure_position)
		active_cast_terminal_session_id = equipment_rig.terminal_session_id
	line_simulation.reset()
	var rod := EquipmentRegistry.get_rod_entry(game_state.equipped_rod_id)
	_cast_audio.play_launch(rod.get("classification", "") == "rod_with_reel")

func _process_cast(delta: float) -> void:
	if _cast_pending:
		_cast_windup_remaining -= delta
		if _cast_windup_remaining > 0.0:
			return
		delta = -_cast_windup_remaining
		_cast_pending = false
		visual.sprite.set_frame_and_progress(visual.cast_release_frame, 0.0)
		_launch_cast()
		fishing_line.visible = true
	var result := cast_model.step_cast(
		delta,
		_apply_ato_2_cast_world_constraint,
		_apply_ato_2_water_contact
	)
	# Preserve the established presentation order: render the airborne contact
	# sample once, then apply the environment-specific settled endpoint.
	lure_position = result.air_position
	lure_velocity = result.air_velocity
	lure_anchor.global_position = lure_position
	if equipment_rig != null:
		equipment_rig.update_terminal(
			lure_position, delta, true, signf(lure_velocity.x)
		)
	_update_line(delta, &"CAST")
	if result.contact:
		if water_entry_splash == null:
			_cast_audio.play_water_entry()
		lure_position = result.position
		lure_velocity = result.velocity
		if use_flexible_line:
			_start_water_entry(result.previous_position, result.air_position, result.air_velocity.x)
		else:
			_try_water_entry_splash(result.previous_position, result.air_position)
			# The settled position can enter the fishable area after the airborne sample.
			_try_water_entry_splash(result.air_position, lure_position)
		lure_anchor.global_position = lure_position
		if equipment_rig != null:
			equipment_rig.update_terminal(
				lure_position, 0.0, false,
				-1.0 if lure_position.x > controller.global_position.x else 1.0
			)
		_update_line(0.0, &"WAIT")
		_enter_phase(Phase.WAIT)

func _start_water_entry(previous_position: Vector2, air_position: Vector2, air_velocity_x: float) -> void:
	_water_entry_end = lure_position
	var crossing := inverse_lerp(previous_position.y, air_position.y, water_surface_y)
	_water_entry_start = previous_position.lerp(air_position, clampf(crossing, 0.0, 1.0))
	_water_entry_start.y = water_surface_y
	_water_entry_elapsed = 0.0
	lure_position = _water_entry_start
	lure_velocity.x = air_velocity_x * LATERAL_ENTRY_RETENTION

func _advance_water_entry(delta: float, depth_input: float) -> void:
	var previous_position := lure_position
	_water_entry_elapsed = minf(_water_entry_elapsed + delta * (1.0 + depth_input), WATER_ENTRY_DURATION)
	var progress := _water_entry_elapsed / WATER_ENTRY_DURATION
	lure_position.x = lerpf(_water_entry_start.x, _water_entry_end.x, smoothstep(0.0, 1.0, progress))
	lure_position.y = lerpf(_water_entry_start.y, _water_entry_end.y, 1.0 - pow(1.0 - progress, 1.35))
	_try_water_entry_splash(previous_position, lure_position)
	lure_anchor.global_position = lure_position
	_update_terminal_presentation(delta, false, -cast_facing_sign)
	_update_line(delta, &"WAIT")

func _try_water_entry_splash(previous_position: Vector2, next_position: Vector2) -> void:
	if water_entry_splash == null or lure_water_domain == null or _water_entry_splash_played:
		return
	var from := lure_water_domain.to_local(previous_position)
	var to := lure_water_domain.to_local(next_position)
	var boundary := lure_water_domain.polygon
	if not Geometry2D.is_point_in_polygon(to, boundary):
		return
	for index in range(boundary.size()):
		var crossing: Variant = Geometry2D.segment_intersects_segment(
			from, to, boundary[index], boundary[(index + 1) % boundary.size()]
		)
		if crossing != null:
			_water_entry_splash_played = true
			water_entry_splash.global_position = lure_water_domain.to_global(crossing)
			water_entry_splash.restart()
			_cast_audio.play_water_entry()
			return

func _process_wait(delta: float) -> void:
	_process_wait_with_reel(delta, Input.is_action_pressed(&"recolher"),
		Input.get_action_strength(&"afundar_isca"))

func _process_hook(delta: float) -> void:
	var result: StringName = encounter_controller.process_hook(delta)
	equipment_rig.synchronize_hooked_terminal()
	_update_line(delta, &"HOOK")
	if result == &"fight":
		_enter_phase(Phase.FIGHT)
	elif result == &"miss":
		_loss_audio.play_loss()
		encounter_latched = false
		_enter_phase(Phase.NAVIGATE)

func _process_fight(delta: float) -> void:
	var had_fish: bool = is_instance_valid(encounter_controller.get_hooked_fish())
	if _hook_presentation_remaining > 0.0:
		_hook_presentation_remaining = maxf(0.0, _hook_presentation_remaining - delta)
		if is_zero_approx(_hook_presentation_remaining):
			visual.play_state(ArthurAct2Visual.State.FIGHT)
			if equipment_rig != null:
				equipment_rig.apply_rod_state(ArthurAct2Visual.State.FIGHT)
	var result: StringName = encounter_controller.process_fight(delta)
	equipment_rig.synchronize_hooked_terminal()
	_update_line(delta, &"FIGHT")
	if (
		result == &"fighting"
		and encounter_controller.claim_exhausted_catch_after_line_sync()
	):
		_enter_phase(Phase.LANDING_VISUAL)
	elif result in [&"line_broken", &"escaped"]:
		if had_fish:
			_loss_audio.play_loss()
		if result == &"line_broken":
			FishingHaptics.play_line_break()
		_enter_phase(Phase.NAVIGATE)

func _process_landing_visual(delta: float) -> void:
	var completed: bool = encounter_controller.process_landing_visual(delta)
	equipment_rig.synchronize_hooked_terminal()
	_update_line(delta, &"FIGHT")
	if completed:
		_enter_phase(Phase.CATCH)

func _process_catch(delta: float) -> void:
	if encounter_controller.process_catch(delta):
		_enter_phase(Phase.NAVIGATE)

func _process_wait_with_reel(
	delta: float,
	reel_held: bool,
	depth_input: float = 0.0
) -> void:
	if _water_entry_elapsed < WATER_ENTRY_DURATION:
		if not reel_held:
			_advance_water_entry(delta, depth_input)
			return
		_water_entry_elapsed = WATER_ENTRY_DURATION
	# Commit an existing bite before an immediate retrieval can move the bait.
	if encounter_controller != null and is_instance_valid(encounter_controller.selected_fish) and encounter_controller.selected_fish.is_biting():
		if _process_wait_bite(0.0):
			return
	if terminal_out_of_water:
		_process_out_of_water_retrieval(delta, reel_held)
		return
	if not _can_retrieve_terminal():
		retrieval_moving = false
		_update_wait_retrieval_visual(false)
		_update_terminal_presentation(delta, false)
		_update_line(delta, &"WAIT")
		_process_wait_bite(delta)
		return
	var travel_direction := -cast_facing_sign
	var valid_rect := get_valid_terminal_endpoint_rect()
	var step := FishingWaitBaitMotionModel.advance(
		lure_position, lure_velocity, delta, reel_held, depth_input,
		game_state.current_bait, cast_origin_position.x, _get_effective_rod_tip().global_position,
		Rect2(Vector2(valid_rect.position.x, water_surface_y),
			Vector2(valid_rect.size.x, valid_rect.end.y - water_surface_y)),
		retrieval_moving, retrieval_started, 0.0, true, not use_flexible_line
	)
	var previous_position := lure_position
	lure_position = step.position
	_try_water_entry_splash(previous_position, lure_position)
	lure_velocity = step.velocity
	retrieval_moving = step.retrieval_active
	retrieval_started = step.retrieval_started
	reel_held = step.reel_held
	_update_wait_retrieval_visual(retrieval_moving and reel_held)
	var surface_reached: bool = step.surface_reached
	lure_anchor.global_position = lure_position
	_update_terminal_presentation(delta, reel_held, travel_direction)
	_update_line(delta, &"WAIT")
	if reel_held and surface_reached:
		if reel_out_of_water:
			terminal_out_of_water = true
			if encounter_controller != null:
				encounter_controller.release_selected_fish()
			return
		cancel_fishing()
		lure_position = _get_effective_rod_tip().global_position
		lure_anchor.global_position = lure_position
		return
	_process_wait_bite(delta)

func _process_out_of_water_retrieval(delta: float, reel_held: bool) -> void:
	retrieval_moving = reel_held
	_update_wait_retrieval_visual(reel_held)
	if reel_held:
		var step := FishingRetrieveModel.advance_toward(
			lure_position, _get_effective_rod_tip().global_position, delta
		)
		lure_position = step.position
		if step.complete:
			cancel_fishing()
			return
	lure_velocity = Vector2.ZERO
	lure_anchor.global_position = lure_position
	_update_terminal_presentation(delta, reel_held, -cast_facing_sign)
	_update_line(delta, &"WAIT")

func _update_wait_retrieval_visual(retrieving: bool) -> void:
	if not animate_empty_retrieval or current_phase != Phase.WAIT:
		return
	var state := ArthurAct2Visual.State.FIGHT if retrieving else ArthurAct2Visual.State.WAIT
	# Only switch at the input transition, otherwise the loop restarts every tick.
	if visual.get_current_state() == state:
		return
	visual.play_state(state)
	if equipment_rig != null:
		equipment_rig.apply_rod_state(state)

func _process_wait_bite(delta: float) -> bool:
	if (
		encounter_controller != null
		and encounter_controller.process_wait(delta, game_state.current_bait)
	):
		encounter_latched = true
		retrieval_moving = false
		_enter_phase(Phase.HOOK)
		if FishingHookRules.hook_just_pressed():
			_process_hook(0.0)
		return true
	return false

func _draw_aim_preview() -> void:
	var preview_origin := _get_effective_rod_tip().global_position
	if equipment_rig != null and visual.cast_release_frame >= 0:
		preview_origin = equipment_rig.get_projected_cast_tip_global_position(visual.cast_release_frame, aim_angle)
	aim_preview.set_preview_points(cast_model.get_preview_points(
		preview_origin,
		aim_angle,
		cast_power,
		game_state.get_rod_power(),
		controller.facing_left,
		_apply_ato_2_cast_world_constraint,
		_apply_ato_2_preview_water_contact
	))

func _update_line(delta: float, phase_name: StringName) -> void:
	var tension_ratio := 0.0
	var is_retrieving := retrieval_moving
	if phase_name == &"FIGHT" and encounter_controller != null:
		tension_ratio = clampf(
			encounter_controller.line_tension / maxf(game_state.get_line_strength(), 0.001), 0.0, 1.0
		)
		is_retrieving = Input.is_action_pressed(&"recolher")
	var points := line_simulation.generate_points(
		delta, _get_effective_rod_tip().global_position,
		get_line_terminal_attachment_global_position(), phase_name,
		lure_velocity, tension_ratio, is_retrieving, 0.0
	)
	fishing_line.clear_points()
	for point in points:
		fishing_line.add_point(fishing_line.to_local(point))
	fishing_line.set_meta(
		"production_writer", &"ArthurFishingFoundation._update_line"
	)
	fishing_line.set_meta(
		"production_write_physics_frame", Engine.get_physics_frames()
	)

func _apply_ato_2_cast_world_constraint(
	position: Vector2, velocity: Vector2
) -> Dictionary:
	if not enable_phase5b_equipment:
		position.x = clampf(position.x, world_min_x, world_max_x)
	return {"position": position, "velocity": velocity}

func _apply_ato_2_water_contact(
	_previous_position: Vector2,
	next_position: Vector2,
	velocity: Vector2,
	cast_origin: Vector2,
	cast_direction_sign: float
) -> Dictionary:
	if next_position.y < water_surface_y:
		return {"contact": false}
	var endpoint := next_position
	if enable_phase5b_equipment:
		endpoint = _resolve_settled_endpoint(
			next_position.x, cast_origin, cast_direction_sign
		)
	else:
		endpoint.y = water_surface_y
	return {
		"contact": true,
		"position": endpoint,
		"velocity": (
			velocity
			* FishingWaitBaitMotionModel.WATER_ENTRY_VELOCITY_RETENTION
		),
	}

func _apply_ato_2_preview_water_contact(
	previous_position: Vector2,
	next_position: Vector2,
	velocity: Vector2,
	cast_origin: Vector2,
	cast_direction_sign: float
) -> Dictionary:
	var result := _apply_ato_2_water_contact(
		previous_position,
		next_position,
		velocity,
		cast_origin,
		cast_direction_sign
	)
	# Preserve the legacy foundation preview's unsnapped final dot. The active
	# Itacimirim equipment path uses the same settled endpoint as runtime.
	if bool(result.get("contact", false)) and not enable_phase5b_equipment:
		result["position"] = next_position
	return result

func get_settled_fishing_viewport_rect() -> Rect2:
	var camera_rig := controller.get_node_or_null("CameraRig") as ItacimirimCameraController
	assert(camera_rig != null, "Settled fishing viewport requires the Itacimirim camera rig")
	var viewport_pixels := Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", 1920)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", 1080))
	)
	var visible_size := viewport_pixels / camera_rig.fishing_zoom
	var half_size := visible_size * 0.5
	var camera_center := controller.global_position + camera_rig.fishing_offset
	camera_center.x = clampf(
		camera_center.x,
		float(camera_rig.camera.limit_left) + half_size.x,
		float(camera_rig.camera.limit_right) - half_size.x
	)
	camera_center.y = clampf(
		camera_center.y,
		float(camera_rig.camera.limit_top) + half_size.y,
		float(camera_rig.get_fishing_limit_bottom()) - half_size.y
	)
	return Rect2(camera_center - half_size, visible_size)

func get_occlusion_safe_endpoint_top() -> float:
	var camera_rig := controller.get_node_or_null("CameraRig") as ItacimirimCameraController
	assert(camera_rig != null, "Occlusion safety requires the Itacimirim camera rig")
	assert(camera_rig.fishing_zoom.y > 0.0, "Fishing zoom must be positive")
	return (
		FOREGROUND_OCCLUSION_BOTTOM_Y
		+ ArthurAct2EquipmentRig.MAX_TERMINAL_ABOVE_ENDPOINT
		+ REQUIRED_TERMINAL_SCREEN_CLEARANCE / camera_rig.fishing_zoom.y
	)

func get_valid_terminal_endpoint_rect() -> Rect2:
	var viewport_rect := get_settled_fishing_viewport_rect()
	var camera_rig := controller.get_node("CameraRig") as ItacimirimCameraController
	var vertical_world_clearance := (
		REQUIRED_TERMINAL_SCREEN_CLEARANCE / camera_rig.fishing_zoom.y
	)
	var left := viewport_rect.position.x + TERMINAL_HORIZONTAL_INSET
	var right := viewport_rect.end.x - TERMINAL_HORIZONTAL_INSET
	var top := maxf(
		get_occlusion_safe_endpoint_top(),
		maxf(UNDERWATER_GAMEPLAY_TOP, viewport_rect.position.y)
	)
	var terminal_below_endpoint := ArthurAct2EquipmentRig.MAX_TERMINAL_BELOW_ENDPOINT
	if EquipmentRegistry.is_artificial_bait(game_state.current_bait):
		terminal_below_endpoint = (
			ArthurAct2EquipmentRig.MAX_PLUG_TERMINAL_BELOW_ENDPOINT
			+ ArthurAct2EquipmentRig.PLUG_PAUSED_BOB
		)
	var bottom := minf(
		_get_lure_environment_bottom_y() - terminal_below_endpoint,
		viewport_rect.end.y - terminal_below_endpoint - vertical_world_clearance
	)
	assert(right > left and bottom > top, "No valid underwater terminal rectangle")
	return Rect2(Vector2(left, top), Vector2(right - left, bottom - top))


func _get_lure_environment_bottom_y() -> float:
	assert(lure_water_domain != null, "ACT II lure water domain is missing")
	assert(not lure_water_domain.polygon.is_empty(), "ACT II lure water domain is empty")
	var bottom := -INF
	for local_point: Vector2 in lure_water_domain.polygon:
		bottom = maxf(bottom, lure_water_domain.to_global(local_point).y)
	return bottom

func _resolve_settled_endpoint(
	raw_endpoint_x: float,
	origin: Vector2,
	facing_sign: float
) -> Vector2:
	assert(not is_zero_approx(facing_sign), "Cast facing sign cannot be zero")
	var normalized_sign := -1.0 if facing_sign < 0.0 else 1.0
	var raw_signed_distance := (raw_endpoint_x - origin.x) * normalized_sign
	assert(raw_signed_distance > 0.0, "Cast trajectory crossed its signed origin")
	var valid_rect := get_valid_terminal_endpoint_rect()
	var maximum_distance := (
		valid_rect.end.x - origin.x
		if normalized_sign > 0.0
		else origin.x - valid_rect.position.x
	)
	assert(
		maximum_distance >= MIN_SETTLED_CAST_DISTANCE,
		"Settled viewport cannot contain the minimum signed cast"
	)
	var settled_distance := clampf(
		raw_signed_distance,
		MIN_SETTLED_CAST_DISTANCE,
		maximum_distance
	)
	var endpoint := Vector2(
		origin.x + normalized_sign * settled_distance,
		clampf(SETTLED_LURE_DEPTH, valid_rect.position.y, valid_rect.end.y)
	)
	assert(
		signf(endpoint.x - origin.x) == normalized_sign,
		"Settled endpoint violated its facing sign"
	)
	assert(
		endpoint.x >= valid_rect.position.x
		and endpoint.x <= valid_rect.end.x
		and endpoint.y >= valid_rect.position.y
		and endpoint.y <= valid_rect.end.y,
		"Settled endpoint escaped the valid underwater rectangle"
	)
	return endpoint

func _get_effective_rod_tip() -> Marker2D:
	assert(equipment_rig != null, "ACT II fishing requires the attached equipment RodTip")
	return equipment_rig.get_rod_tip()

func get_line_terminal_attachment_global_position() -> Vector2:
	if enable_phase5b_equipment and equipment_rig != null and equipment_rig.terminal_rig.visible:
		return equipment_rig.get_line_terminal_attachment_global_position()
	return lure_anchor.global_position

func _can_retrieve_terminal() -> bool:
	if (
		current_phase != Phase.WAIT
		or not cast_settled
		or encounter_latched
		or reset_in_progress
	):
		return false
	if not enable_phase5b_equipment:
		return true
	return (
		equipment_rig != null
		and equipment_rig.terminal_rig.visible
		and equipment_rig.terminal_session_id
			== active_cast_terminal_session_id
	)

func _update_terminal_presentation(
	delta: float,
	is_retrieving: bool,
	travel_direction: float = 0.0
) -> void:
	if equipment_rig == null:
		return
	if is_zero_approx(travel_direction):
		travel_direction = (
			-cast_facing_sign
			if equipment_rig.is_plug_active()
			else signf(controller.global_position.x - lure_position.x)
		)
	equipment_rig.update_terminal(
		lure_position, delta, is_retrieving, travel_direction
	)

func _show_wait_controls() -> void:
	_show_control_tip("instruction_wait", &"wait")

func _show_control_tip(key: String, phase_id: StringName) -> void:
	if retrieval_tutorial_label == null:
		return
	if _control_tips_seen.has(phase_id):
		return
	_control_tips_seen[phase_id] = true
	if _control_tip_tween != null and _control_tip_tween.is_valid():
		_control_tip_tween.kill()
	_control_tip_key = key
	retrieval_tutorial_label.text = SharedRuntimeUI.control_tip(key)
	retrieval_tutorial_label.visible = true
	_control_tip_tween = create_tween()
	_control_tip_tween.tween_interval(4.0)
	_control_tip_tween.tween_callback(_hide_wait_controls)


func _hide_wait_controls() -> void:
	if _control_tip_tween != null and _control_tip_tween.is_valid():
		_control_tip_tween.kill()
	if retrieval_tutorial_label != null:
		retrieval_tutorial_label.visible = false
