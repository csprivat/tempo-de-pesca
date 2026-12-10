extends Node2D

enum Phase { NAVIGATE, AIM, CAST, WAIT, HOOK, FIGHT, CATCH }
enum FightResistanceState { OPPORTUNITY, RESISTING }

var current_phase: Phase = Phase.NAVIGATE
var aim_angle: float = -PI / 4
var cast_power: float = 0.0
var is_charging: bool = false
var hook_position: Vector2 = Vector2.ZERO
var hook_depth: float = 0.0
var line_active: bool = false
var lure_previous_position: Vector2 = Vector2.ZERO
var lure_velocity: Vector2 = Vector2.ZERO
var lure_initial_velocity: Vector2 = Vector2.ZERO
var lure_airborne: bool = false
var cast_elapsed: float = 0.0
var underwater_elapsed: float = 0.0
var cast_origin_x: float = 0.0
var cast_power_ratio: float = 0.0
var fishing_cast_model := FishingCastModel.new()
var fishing_line_simulation: FishingLineSimulation = FishingLineSimulation.new()
var fish_population_lifecycle := FishPopulationLifecycle.new()
var bite_candidate_selector := FishBiteCandidateSelector.new()
var cast_line_ticks: int = 0
var previous_rod_tip_global: Vector2 = Vector2.ZERO
var terminal_presentation_time: float = 0.0

var _hooked_fish: FishAI = null
var hook_window_timer: float = 0.0
var line_tension: float = 0.0
var fish_stamina: float = 0.0
var fish_fight_strength: float = 1.0
var fish_max_stamina: float = 0.0
var fish_is_exhausted: bool = false
var fight_initial_capture_distance: float = 0.0
var wait_timer: float = 0.0
var wait_retrieval_active: bool = false
var wait_retrieval_started: bool = false
var fish_in_scene: Array[FishAI] = []
var fish_encounters: Array[Dictionary] = []
var fish_encounters_by_id: Dictionary = {}
var fish_encounters_initialized: bool = false
var fish_population_anchor_x: float = 0.0
var fish_population_anchor_valid: bool = false
var fish_population_reconciliation_requested: bool = true
var population_configuration_error_reported: bool = false
var fight_hook_anchor: Vector2 = Vector2.ZERO
var fight_fish_hook_offset: Vector2 = Vector2.ZERO
var fight_visual_elapsed: float = 0.0
var fight_presentation_active: bool = false
var fight_resistance_state: FightResistanceState = FightResistanceState.OPPORTUNITY
var fight_resistance_elapsed: float = 0.0
var fight_behavior: Dictionary = {}
const ACT_1_TENSION_MULTIPLIERS: Dictionary = {
	"tilapia": 0.50,
	"carpa": 0.62,
	"tambaqui": 0.28,
	"tucunare": 0.82,
}
const ACT_1_JUMP_TENSION_FACTOR: float = 0.45
var fight_continuous_no_reel_time: float = 0.0
var fight_state_visual_multiplier: float = FIGHT_OPPORTUNITY_VISUAL_MULTIPLIER
var fight_motion_velocity: Vector2 = Vector2.ZERO
var _message_tween: Tween = null
var _camera_tween: Tween = null
var _camera_fishing_view := false
var _instruction_tween: Tween = null
var _instruction_generation: int = 0
var _last_instruction_phase: Phase = Phase.CATCH
var _last_instruction_text: String = ""
var _instruction_phases_seen: Dictionary = {}
var is_act_completion_open: bool = false
var runtime_ui_modal_locked: bool = false
var show_act_completion_after_catch: bool = false
var cast_facing_left: bool = false
var pull_rig_rest_position: Vector2
var pull_rig_rest_rotation: float = 0.0
var _cast_requested_from_gameplay_input: bool = false
var _cast_audio: FishingCastAudio
var _bite_audio: FishingBiteAudio

const ROD_TIP_IDLE := Vector2(80.0, -69.0)
const ROD_TIP_AIM := Vector2(-119.0, -81.0)
const ROD_TIP_RELEASE := Vector2(127.0, -50.0)
const ROD_TIP_FOLLOWTHROUGH := Vector2(128.0, -10.0)
const ROD_TIP_WAIT := Vector2(128.0, -11.0)
const ROD_TIP_HOOK_BITE := Vector2(126.0, 5.0)
const ROD_TIP_HOOK_REACT := Vector2(112.0, -38.0)

const WORLD_WIDTH: float = 3840.0
const WORLD_HEIGHT: float = 1080.0
const BOAT_EDGE_MARGIN: float = 120.0
const CAMERA_NAVIGATION_Y: float = 540.0
const CAMERA_FISHING_Y: float = 720.0
const CAMERA_TRANSITION_DURATION: float = 0.65
const CAMERA_NAVIGATION_ZOOM := Vector2(1.0, 1.0)
const CAMERA_FISHING_ZOOM := Vector2(1.8, 1.8)
const INSTRUCTION_DISPLAY_DURATION: float = 3.0
const INSTRUCTION_FADE_DURATION: float = 0.35
const WATER_SURFACE_Y: float = 540.0
const MIN_HOOK_Y: float = WATER_SURFACE_Y + FishingWaitBaitMotionModel.MIN_FREE_DEPTH_BELOW_SURFACE
const MAX_HOOK_Y: float = 900.0
const FISH_SCENE = preload("res://scenes/Fish.tscn")
const WORLD_BOUNDARY_RESTITUTION: float = 0.12
const WATER_ENTRY_VELOCITY_RETENTION: float = FishingWaitBaitMotionModel.WATER_ENTRY_VELOCITY_RETENTION
const WATER_CURRENT_BASE: float = 5.0
const WATER_CURRENT_VARIATION: float = 7.0
const WATER_CURRENT_FREQUENCY: float = 0.65
const CAST_LINE_HIDE_TICKS: int = 2
const CAST_LINE_SAFE_DISTANCE: float = 24.0
const LINE_CURRENT_SCALE: float = 0.35
const FIGHT_PULL_BACKWARD_DISTANCE: float = 5.0
const FIGHT_PULL_LEAN_RADIANS: float = deg_to_rad(4.0)
const FIGHT_PULL_RESPONSE_TIME: float = 0.16
const FIGHT_OPPORTUNITY_VISUAL_MULTIPLIER: float = FishingFightMotionModel.OPPORTUNITY_VISUAL_MULTIPLIER
const FIGHT_STAMINA_EXHAUSTION_EPSILON: float = FishingFightRules.STAMINA_EXHAUSTION_EPSILON
const FISH_ENTRANCE_STAGGER_SECONDS: float = 0.30
const TERMINAL_PLUG_WOBBLE_RADIANS: float = deg_to_rad(4.0)
const TERMINAL_PLUG_PAUSED_BOB: float = 1.5
const ENCOUNTER_TRAVEL_MIN_HALF_WIDTH: float = 600.0
const ENCOUNTER_TRAVEL_HOME_WIDTH_FACTOR: float = 2.4
const ENCOUNTER_TRAVEL_WORLD_EDGE_INSET: float = 180.0
const ENCOUNTER_TRAVEL_SPEED_RANGE: Vector2 = Vector2(10.0, 16.0)
const ENCOUNTER_TRAVEL_TARGET_REACHED_DISTANCE: float = 12.0
const ENCOUNTER_TRAVEL_MIN_LEG_DISTANCE: float = 260.0
@export_category("Boat Idle Presentation")
@export var boat_idle_visual_scale: float = 0.18
@export var boat_idle_visual_offset := Vector2.ZERO
@export var boat_idle_rod_tips := PackedVector2Array()

@export_category("Local Fish Population")
@export var population_world_min_x: float = 120.0
@export var population_world_max_x: float = 3720.0
@export var population_spawn_min_y: float = 620.0
@export var population_spawn_max_y: float = 900.0
@export var population_preferred_local_min: int = 4
@export var population_preferred_local_max: int = 7
@export var population_hard_local_max: int = 8
@export var population_reconciliation_fraction: float = 0.35
@export var population_retention_factor: float = 0.75
@export var population_entrance_padding: float = 16.0
@export var population_entrance_stagger: float = FISH_ENTRANCE_STAGGER_SECONDS
@export var population_allowed_species_ids: Array[String] = []
@export var population_encounter_configs: Array[Dictionary] = []

@onready var boat: CharacterBody2D = $Boat
@onready var pull_rig: Node2D = $Boat/PullRig
@onready var boat_visual: AnimatedSprite2D = $Boat/PullRig/BoatVisual
@onready var rod_tip: Marker2D = $Boat/PullRig/RodTip
@onready var camera: Camera2D = $Boat/Camera2D
@onready var aim_line: TrajectoryPreview = $AimLine
@onready var power_bar: ProgressBar = $UI/PowerBar
@onready var hook_sprite: Sprite2D = $Hook
@onready var natural_bait_visual: Node2D = $Hook/NaturalBaitVisual
@onready var artificial_bait_visual: Node2D = $Hook/ArtificialBaitVisual
@onready var worm_bait_sprite: Sprite2D = $Hook/NaturalBaitVisual/WormBait
@onready var dough_bait_sprite: Sprite2D = $Hook/NaturalBaitVisual/DoughBait
@onready var natural_bite_contact: Marker2D = $Hook/NaturalBaitVisual/UniversalHook/BiteContact
@onready var fishing_line: Line2D = $FishingLine
@onready var water_entry_splash: CPUParticles2D = $WaterEntrySplash
@onready var fight_hud: FishingFightHUD = $UI/FishingFightHUD
@onready var hook_prompt: Label = $UI/HookPrompt
@onready var message_label: Label = $UI/MessageLabel
@onready var instruction_label: Label = $UI/InstructionLabel
@onready var bait_label: Label = $UI/HUD/BaitLabel
@onready var runtime_ui: SharedRuntimeUI = $SharedRuntimeUI
@onready var fish_container: Node2D = $FishContainer
@onready var act_completion_panel: Control = $ModalUI/ActCompletionPanel
@onready var act_completion_title: Label = $ModalUI/ActCompletionPanel/Panel/Margin/VBox/TitleLabel
@onready var act_completion_text: Label = $ModalUI/ActCompletionPanel/Panel/Margin/VBox/TextLabel
@onready var keep_fishing_button: Button = $ModalUI/ActCompletionPanel/Panel/Margin/VBox/KeepFishingButton
@onready var return_to_menu_button: Button = $ModalUI/ActCompletionPanel/Panel/Margin/VBox/ReturnToMenuButton

var capture_card: CaptureCard
var _jump_audio: FishingJumpAudio
var _loss_audio: FishingLossAudio
var _completion_effect: AnimatedSprite2D

func _ready() -> void:
	UnderwaterDepthGrade.apply(
		to_global(Vector2(0.0, WATER_SURFACE_Y)).y,
		Color(0.33, 0.51, 0.38),
		[fishing_line, $Hook/NaturalBaitVisual/Leader],
		[
			$Hook/NaturalBaitVisual/Sinker, $Hook/NaturalBaitVisual/UniversalHook,
			worm_bait_sprite, dough_bait_sprite, $Hook/ArtificialBaitVisual/Plug,
		],
		[$OrnamentalShoal, $OrnamentalShoalRight],
		fish_container,
		0.30
	)
	_loss_audio = FishingLossAudio.new()
	_loss_audio.name = "FishingLossAudio"
	add_child(_loss_audio)
	capture_card = CaptureCard.new()
	$UI.add_child(capture_card)
	act_completion_panel.theme = UISkin.menu_theme()
	UISkin.scrim(act_completion_panel, UISkin.MENU_SCRIM)
	UISkin.menu_title(act_completion_title, 44)
	UISkin.menu_icon(keep_fishing_button, UISkin.MENU_PLAY_ICON)
	UISkin.secondary(return_to_menu_button)
	UISkin.menu_icon(return_to_menu_button, UISkin.MENU_BACK_ICON)
	_completion_effect = UISkin.reward_effect(act_completion_panel.get_node("Panel"), Vector2(400, -64))
	UISkin.instruction(instruction_label)
	UISkin.place(power_bar, Rect2(40, 210, 352, 16))
	power_bar.theme = UISkin.THEME
	power_bar.show_percentage = false
	$UI/HUD/BaitLabel.hide()
	for label: Label in [hook_prompt, message_label]:
		label.theme = UISkin.THEME
		label.add_theme_stylebox_override("normal", UISkin.box(0.48))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pull_rig_rest_position = pull_rig.position
	pull_rig_rest_rotation = pull_rig.rotation
	keep_fishing_button.pressed.connect(_continue_fishing_after_act_completion)
	return_to_menu_button.pressed.connect(_return_to_menu_after_act_completion)
	boat_visual.animation_finished.connect(_on_boat_visual_animation_finished)
	boat_visual.frame_changed.connect(_on_boat_visual_frame_changed)
	instruction_label.visible = false
	instruction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	act_completion_title.text = tr("act_1_complete_title")
	act_completion_text.text = tr("act_1_complete_text")
	keep_fishing_button.text = tr("keep_fishing")
	return_to_menu_button.text = tr("return_to_menu")
	act_completion_panel.visible = false
	_configure_terminal_visual(GameState.current_bait)
	fish_encounters_initialized = _initialize_fish_encounters()
	_enter_phase(Phase.NAVIGATE)
	previous_rod_tip_global = rod_tip.global_position
	var soundscape := DiqueSoundscape.new()
	soundscape.name = "DiqueSoundscape"
	add_child(soundscape)
	_cast_audio = FishingCastAudio.new()
	_cast_audio.name = "FishingCastAudio"
	add_child(_cast_audio)
	_bite_audio = FishingBiteAudio.new()
	_bite_audio.name = "FishingBiteAudio"
	add_child(_bite_audio)
	_jump_audio = FishingJumpAudio.new()
	_jump_audio.name = "FishingJumpAudio"
	add_child(_jump_audio)

func _exit_tree() -> void:
	_clear_fish()

func _unhandled_input(event: InputEvent) -> void:
	if current_phase == Phase.NAVIGATE and event.is_action_pressed(&"arremessar"):
		_cast_requested_from_gameplay_input = true

func _enter_phase(phase: Phase) -> void:
	if phase != Phase.FIGHT and _jump_audio != null:
		_jump_audio.stop()
	if phase != Phase.HOOK and _bite_audio != null:
		_bite_audio.end_bite()
	if phase != Phase.WAIT:
		wait_retrieval_active = false
		wait_retrieval_started = false
	if phase != Phase.FIGHT:
		_reset_fight_pull_pose()
		_reset_fight_presentation()
	current_phase = phase
	if phase != Phase.FIGHT:
		fight_hud.hide_and_reset()
	match phase:
		Phase.NAVIGATE: _setup_navigate()
		Phase.AIM:
			capture_card.dismiss()
			_setup_aim()
		Phase.CAST: _setup_cast()
		Phase.WAIT: _setup_wait()
		Phase.HOOK: _setup_hook()
		Phase.FIGHT: _setup_fight()
		Phase.CATCH: _setup_catch()
	_set_boat_animation_for_phase(phase)
	if phase == Phase.CAST:
		hook_sprite.global_position = rod_tip.global_position
	if fishing_line.visible and phase != Phase.CAST:
		_update_fishing_line()
	_set_camera_framing(phase != Phase.NAVIGATE)
	_update_instruction(phase)

func _set_camera_framing(is_fishing: bool) -> void:
	var target_global_y = CAMERA_FISHING_Y if is_fishing else CAMERA_NAVIGATION_Y
	var target_local_y = target_global_y - boat.position.y
	var target_zoom = CAMERA_FISHING_ZOOM if is_fishing else CAMERA_NAVIGATION_ZOOM
	if _camera_tween and _camera_tween.is_valid():
		if _camera_fishing_view == is_fishing:
			return
		_camera_tween.kill()
	_camera_fishing_view = is_fishing
	if is_equal_approx(camera.position.y, target_local_y) and camera.zoom.is_equal_approx(target_zoom):
		return
	_camera_tween = create_tween()
	_camera_tween.set_parallel(true)
	_camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_property(camera, "position:y", target_local_y, CAMERA_TRANSITION_DURATION)
	_camera_tween.tween_property(camera, "zoom", target_zoom, CAMERA_TRANSITION_DURATION)

func _update_instruction(phase: Phase) -> void:
	if phase == Phase.CATCH or runtime_ui_modal_locked or is_act_completion_open:
		_hide_instruction()
		return
	if _instruction_phases_seen.has(phase):
		_hide_instruction()
		return
	_instruction_phases_seen[phase] = true
	if phase == Phase.FIGHT:
		_hide_instruction()
		fight_hud.show_intro(INSTRUCTION_DISPLAY_DURATION)
		return
	var instruction_text: String = ""
	match phase:
		Phase.NAVIGATE: instruction_text = tr("instruction_navigate")
		Phase.AIM: instruction_text = SharedRuntimeUI.control_tip("instruction_aim")
		Phase.CAST: instruction_text = tr("instruction_cast")
		Phase.WAIT: instruction_text = SharedRuntimeUI.control_tip("instruction_wait")
		Phase.HOOK: instruction_text = SharedRuntimeUI.control_tip("instruction_hook")
	if phase == _last_instruction_phase and instruction_text == _last_instruction_text:
		return
	_last_instruction_phase = phase
	_last_instruction_text = instruction_text
	_show_instruction(instruction_text)

func _show_instruction(instruction_text: String) -> void:
	_instruction_generation += 1
	if _instruction_tween and _instruction_tween.is_valid():
		_instruction_tween.kill()
	instruction_label.text = instruction_text
	instruction_label.visible = true
	instruction_label.modulate.a = 1.0
	var generation: int = _instruction_generation
	_instruction_tween = create_tween()
	_instruction_tween.tween_interval(INSTRUCTION_DISPLAY_DURATION)
	_instruction_tween.tween_property(
		instruction_label,
		"modulate:a",
		0.0,
		INSTRUCTION_FADE_DURATION
	)
	_instruction_tween.tween_callback(_finish_instruction_fade.bind(generation))

func _finish_instruction_fade(generation: int) -> void:
	if generation != _instruction_generation:
		return
	instruction_label.visible = false

func _hide_instruction() -> void:
	fight_hud.cancel_intro()
	_instruction_generation += 1
	if _instruction_tween and _instruction_tween.is_valid():
		_instruction_tween.kill()
	_instruction_tween = null
	instruction_label.visible = false
	instruction_label.modulate.a = 1.0

func _setup_navigate() -> void:
	bite_candidate_selector.release()
	boat.set_process(true)
	boat.set_physics_process(true)
	aim_line.visible = false
	power_bar.visible = false
	hook_sprite.visible = false
	fishing_line.visible = false
	hook_prompt.visible = false
	aim_line.clear_preview()
	_reset_fishing_line_simulation()
	_preserve_uninvolved_fish()
	_prune_fish_population()
	fish_population_reconciliation_requested = true

func _setup_aim() -> void:
	cast_facing_left = boat_visual.flip_h
	_update_rod_tip()
	boat.velocity = Vector2.ZERO
	boat.set_process(false)
	boat.set_physics_process(false)
	aim_line.visible = true
	fishing_line.visible = false
	hook_sprite.visible = false
	aim_angle = -PI / 4
	cast_power = 0.0
	is_charging = false
	power_bar.value = 0.0

func _setup_cast() -> void:
	aim_line.visible = false
	hook_sprite.visible = true
	fishing_line.visible = false
	cast_line_ticks = 0
	line_active = false
	fishing_line_simulation.reset()
	fishing_line.clear_points()

func _setup_wait() -> void:
	bite_candidate_selector.release()
	wait_timer = 0.0
	wait_retrieval_active = false
	wait_retrieval_started = false
	hook_sprite.visible = true
	fishing_line.visible = true
	_update_fishing_line()
	_preserve_uninvolved_fish()
	_prune_fish_population()
	fish_population_reconciliation_requested = true

func _setup_hook() -> void:
	hook_window_timer = 0.0
	_sync_hooked_tackle()
	hook_prompt.visible = true
	hook_prompt.text = SharedRuntimeUI.control_tip("instruction_hook")
	fishing_line.visible = true
	_bite_audio.begin_bite(_hooked_fish)
	FishingHaptics.play_bite()

func _setup_fight() -> void:
	fight_behavior = FishingFightRules.new_behavior()
	if _hooked_fish and _hooked_fish.species_data.get("id", "") == "tucunare":
		fight_behavior["tension_low_rate"] = 0.25
		fight_behavior["tension_high_rate"] = 0.10
		fight_behavior["tension_threshold"] = 0.70
	hook_prompt.visible = false
	if not _hooked_fish:
		_enter_phase(Phase.NAVIGATE)
		return
	line_tension = 0.0
	var profile := _hooked_fish.get_fight_profile()
	fish_fight_strength = float(profile.strength)
	fish_max_stamina = float(profile.maximum_stamina)
	fish_stamina = fish_max_stamina
	FishingFightRules.configure_burst_recovery(fight_behavior, fish_fight_strength, fish_max_stamina)
	fish_is_exhausted = false
	fight_resistance_state = FightResistanceState.OPPORTUNITY
	fight_resistance_elapsed = 0.0
	fight_continuous_no_reel_time = 0.0
	fight_state_visual_multiplier = FIGHT_OPPORTUNITY_VISUAL_MULTIPLIER
	fight_motion_velocity = Vector2.ZERO
	_sync_hooked_tackle()
	fight_fish_hook_offset = _hooked_fish.global_position - fight_hook_anchor
	fight_initial_capture_distance = maxf(
		_get_hooked_fish_rod_distance() - FishingFightRules.CAPTURE_DISTANCE,
		FIGHT_STAMINA_EXHAUSTION_EPSILON
	)
	fight_visual_elapsed = 0.0
	fight_presentation_active = true
	fishing_line.visible = true
	fight_hud.configure_fight(
		float(GameState.get_line_strength()),
		fish_max_stamina,
		line_tension,
		fish_stamina
	)
	fight_hud.show_fight()
	_refresh_fight_meters()

func _setup_catch() -> void:
	if not _hooked_fish:
		_enter_phase(Phase.NAVIGATE)
		return
	var species = _hooked_fish.species_data
	fishing_line.visible = false
	hook_sprite.visible = false
	_reset_fishing_line_simulation()
	var weight: float = _hooked_fish.get_individual_weight()
	var species_id = species.get("id", "")
	var transaction := FishingCatchTransaction.commit(
		GameState, SaveManager, species_id, weight, _apply_catch_progression
	)
	if not transaction.committed:
		push_error("[FishingSpot] Captura recusada pelo inventário")
		_release_fish()
		_enter_phase(Phase.NAVIGATE)
		return
	capture_card.present(species_id, weight, _hooked_fish.individual_length_cm, transaction.first_species)
	fish_in_scene.erase(_hooked_fish)
	_hooked_fish.queue_free()
	_hooked_fish = null
	_preserve_uninvolved_fish()
	_prune_fish_population()
	fish_population_reconciliation_requested = true
	await get_tree().create_timer(3.0).timeout
	_enter_phase(Phase.NAVIGATE)

func _on_boat_visual_animation_finished() -> void:
	if boat_visual.animation == &"cast":
		boat_visual.play(&"idle")
		_update_rod_tip()

func _on_boat_visual_frame_changed() -> void:
	_update_rod_tip()
	# The rod tip moves with the pose; refresh the visible line in the same
	# frame so HOOK/FIGHT cannot retain the WAIT origin.
	if fishing_line.visible:
		_update_fishing_line()

func _set_boat_animation(animation_name: StringName) -> void:
	if boat_visual.animation != animation_name:
		boat_visual.play(animation_name)
	else:
		boat_visual.frame = 0
		boat_visual.play()
	_update_rod_tip()

func _set_boat_animation_for_phase(phase: Phase) -> void:
	match phase:
		Phase.NAVIGATE, Phase.CATCH:
			_set_boat_animation(&"idle")
		Phase.WAIT:
			_set_boat_animation(&"wait")
		Phase.HOOK:
			_set_boat_animation(&"hook")
		Phase.FIGHT:
			if boat_visual.animation != &"hook":
				_set_boat_animation(&"hook")
		Phase.AIM:
			_set_boat_animation(&"aim")
		Phase.CAST:
			_set_boat_animation(&"cast")

func _update_rod_tip() -> void:
	# Native idle cells have a different resolution than the legacy action poses.
	# Normalize presentation only; the boat controller/collision never changes.
	boat_visual.scale = Vector2.ONE * (boat_idle_visual_scale if boat_visual.animation == &"idle" else 0.18)
	boat_visual.offset = boat_idle_visual_offset if boat_visual.animation == &"idle" else Vector2.ZERO
	var tip = ROD_TIP_IDLE
	if boat_visual.animation == &"idle" and boat_visual.frame < boat_idle_rod_tips.size():
		tip = boat_idle_rod_tips[boat_visual.frame]
	match boat_visual.animation:
		&"aim": tip = ROD_TIP_AIM
		&"cast":
			tip = ROD_TIP_RELEASE if boat_visual.frame == 0 else ROD_TIP_FOLLOWTHROUGH
		&"wait": tip = ROD_TIP_WAIT
		&"hook": tip = ROD_TIP_HOOK_BITE if boat_visual.frame == 0 else ROD_TIP_HOOK_REACT
	var direction = -1.0 if boat_visual.flip_h else 1.0
	rod_tip.position = Vector2(tip.x * direction, tip.y)
	previous_rod_tip_global = rod_tip.global_position
	if show_act_completion_after_catch:
		show_act_completion_after_catch = false
		_show_act_completion()

func _physics_process(delta: float) -> void:
	if runtime_ui_modal_locked or is_act_completion_open:
		boat.velocity = Vector2.ZERO
		return
	match current_phase:
		Phase.NAVIGATE: _process_navigate(delta)
		Phase.AIM: _process_aim(delta)
		Phase.CAST: _process_cast(delta)
		Phase.WAIT: _process_wait(delta)
		Phase.HOOK: _process_hook(delta)
		Phase.FIGHT: _process_fight(delta)
	_update_terminal_presentation(delta)
	if current_phase == Phase.HOOK:
		_sync_hooked_tackle()
	_update_fight_pull_pose(delta)
	if current_phase == Phase.FIGHT:
		_update_fight_presentation(delta)
	if current_phase == Phase.CAST:
		_update_cast_fishing_line()
	elif fishing_line.visible and current_phase in [Phase.WAIT, Phase.HOOK, Phase.FIGHT]:
		_update_fishing_line(delta)
	if current_phase in [Phase.NAVIGATE, Phase.WAIT, Phase.FIGHT]:
		_update_local_fish_population(delta)

func _process_navigate(_delta: float) -> void:
	var input_x = Input.get_axis("mover_esquerda", "mover_direita")
	if not is_zero_approx(input_x):
		boat_visual.flip_h = input_x < 0.0
		cast_facing_left = boat_visual.flip_h
		_update_rod_tip()
	boat.velocity = Vector2(input_x * 200.0, 0.0)
	boat.move_and_slide()
	boat.global_position.x = clamp(boat.global_position.x, BOAT_EDGE_MARGIN, WORLD_WIDTH - BOAT_EDGE_MARGIN)
	if _cast_requested_from_gameplay_input:
		_cast_requested_from_gameplay_input = false
		_enter_phase(Phase.AIM)

func _process_aim(delta: float) -> void:
	aim_angle = FishingCastModel.advance_aim(aim_angle,
		Input.is_action_pressed("mover_esquerda"), Input.is_action_pressed("mover_direita"), delta)
	if Input.is_action_pressed("arremessar"):
		is_charging = true
		cast_power = FishingCastModel.advance_charge(cast_power, GameState.get_rod_power(), delta)
		power_bar.visible = true
		power_bar.value = cast_power
		power_bar.max_value = GameState.get_rod_power()
	_draw_aim_line()
	if is_charging and Input.is_action_just_released("arremessar"):
		_do_cast()

func _draw_aim_line() -> void:
	aim_line.set_preview_points(fishing_cast_model.get_preview_points(
		rod_tip.global_position,
		aim_angle,
		cast_power,
		GameState.get_rod_power(),
		cast_facing_left,
		_apply_ato_1_cast_world_constraint,
		_apply_ato_1_water_contact
	))

func _do_cast() -> void:
	if not GameState.has_bait(GameState.current_bait):
		is_charging = false
		cast_power = 0.0
		power_bar.visible = false
		_show_message(tr("no_bait"), 2.0)
		return
	is_charging = false
	power_bar.visible = false
	aim_line.visible = false
	aim_line.clear_preview()
	cast_power_ratio = fishing_cast_model.normalized_power(
		cast_power, GameState.get_rod_power()
	)
	cast_elapsed = 0.0
	underwater_elapsed = 0.0
	lure_airborne = true
	_configure_terminal_visual(GameState.current_bait)
	fishing_cast_model.begin_cast(
		rod_tip.global_position,
		aim_angle,
		cast_power,
		GameState.get_rod_power(),
		cast_facing_left
	)
	lure_previous_position = fishing_cast_model.previous_position
	lure_initial_velocity = fishing_cast_model.initial_velocity
	lure_velocity = fishing_cast_model.velocity
	hook_position = fishing_cast_model.position
	hook_sprite.global_position = hook_position
	cast_origin_x = hook_position.x
	fishing_line_simulation.reset()
	line_active = false
	_enter_phase(Phase.CAST)
	_cast_audio.play_launch()

func _process_cast(delta: float) -> void:
	var result := fishing_cast_model.step_cast(
		delta,
		_apply_ato_1_cast_world_constraint,
		_apply_ato_1_water_contact
	)
	cast_elapsed = fishing_cast_model.elapsed
	lure_previous_position = result.previous_position
	hook_position = result.position
	lure_velocity = result.velocity
	if result.contact:
		_cast_audio.play_water_entry()
		water_entry_splash.global_position = hook_position
		water_entry_splash.restart()
		lure_airborne = false
		underwater_elapsed = 0.0
		hook_sprite.global_position = hook_position
		_enter_phase(Phase.WAIT)
		return
	hook_sprite.global_position = hook_position

func _apply_ato_1_cast_world_constraint(
	position: Vector2, velocity: Vector2
) -> Dictionary:
	if position.x < BOAT_EDGE_MARGIN:
		position.x = BOAT_EDGE_MARGIN
		if velocity.x < 0.0:
			velocity.x *= -WORLD_BOUNDARY_RESTITUTION
	elif position.x > WORLD_WIDTH - BOAT_EDGE_MARGIN:
		position.x = WORLD_WIDTH - BOAT_EDGE_MARGIN
		if velocity.x > 0.0:
			velocity.x *= -WORLD_BOUNDARY_RESTITUTION
	return {"position": position, "velocity": velocity}

func _apply_ato_1_water_contact(
	previous_position: Vector2,
	next_position: Vector2,
	velocity: Vector2,
	_origin: Vector2,
	_facing_sign: float
) -> Dictionary:
	if previous_position.y >= WATER_SURFACE_Y or next_position.y < WATER_SURFACE_Y:
		return {"contact": false}
	var crossing_position := _get_surface_crossing(
		previous_position, next_position
	)
	return {
		"contact": true,
		"position": crossing_position,
		"velocity": velocity * WATER_ENTRY_VELOCITY_RETENTION,
	}

func _get_surface_crossing(
	previous_position: Vector2, next_position: Vector2
) -> Vector2:
	var vertical_distance := next_position.y - previous_position.y
	if absf(vertical_distance) <= 0.0001:
		return Vector2(next_position.x, WATER_SURFACE_Y)
	var crossing_ratio := clampf(
		(WATER_SURFACE_Y - previous_position.y) / vertical_distance,
		0.0,
		1.0
	)
	var crossing_position := previous_position.lerp(
		next_position, crossing_ratio
	)
	crossing_position.y = WATER_SURFACE_Y
	return crossing_position

func _process_wait(delta: float) -> void:
	wait_timer += delta
	underwater_elapsed += delta
	if _commit_waiting_bite():
		return
	var retrieval_held: bool = Input.is_action_pressed("recolher")
	var depth_input: float = Input.get_action_strength("afundar_isca")
	lure_previous_position = hook_position
	var step := FishingWaitBaitMotionModel.advance(
		hook_position, lure_velocity, delta, retrieval_held, depth_input,
		GameState.current_bait, cast_origin_x, rod_tip.global_position,
		Rect2(Vector2(BOAT_EDGE_MARGIN, WATER_SURFACE_Y),
			Vector2(WORLD_WIDTH - 2.0 * BOAT_EDGE_MARGIN, MAX_HOOK_Y - WATER_SURFACE_Y)),
		wait_retrieval_active, wait_retrieval_started,
		_get_underwater_current_acceleration(_get_current_bait_physics_profile())
	)
	hook_position = step.position
	lure_velocity = step.velocity
	wait_retrieval_active = step.retrieval_active
	wait_retrieval_started = step.retrieval_started
	hook_sprite.global_position = hook_position
	var bite_candidate := bite_candidate_selector.reserve_best(
		fish_in_scene,
		GameState.current_bait,
		_is_ato_1_bite_candidate_allowed,
		_score_ato_1_bite_candidate
	)
	if bite_candidate != null:
		if bite_candidate.is_swimming():
			bite_candidate.become_interested()
		bite_candidate.set_interest_contact(get_bait_contact_global_position())
	if _commit_waiting_bite():
		return
	if retrieval_held and hook_position.y <= WATER_SURFACE_Y:
		_complete_wait_retrieval()

func _commit_waiting_bite() -> bool:
	if current_phase != Phase.WAIT:
		return false
	if _hooked_fish and is_instance_valid(_hooked_fish):
		_enter_phase(Phase.HOOK)
		if FishingHookRules.hook_just_pressed():
			_process_hook(0.0)
		return true
	_hooked_fish = bite_candidate_selector.get_reserved_candidate()
	if _hooked_fish != null and _hooked_fish.is_biting():
		_hooked_fish.get_hooked()
		bite_candidate_selector.release(_hooked_fish)
		_enter_phase(Phase.HOOK)
		if FishingHookRules.hook_just_pressed():
			_process_hook(0.0)
		return true
	_hooked_fish = null
	return false

func _is_ato_1_bite_candidate_allowed(fish: FishAI) -> bool:
	return _score_ato_1_bite_candidate(fish) < 120.0

func _score_ato_1_bite_candidate(fish: FishAI) -> float:
	return fish.global_position.distance_to(get_bait_contact_global_position())

func get_bait_contact_global_position() -> Vector2:
	if artificial_bait_visual.visible:
		return artificial_bait_visual.to_global(ArthurAct2EquipmentRig.PLUG_BITE_OFFSET)
	return natural_bite_contact.global_position

func _get_tackle_line_attachment() -> Vector2:
	if artificial_bait_visual.visible:
		return artificial_bait_visual.global_position
	return hook_sprite.global_position

func _sync_hooked_tackle() -> void:
	if not is_instance_valid(_hooked_fish):
		return
	if artificial_bait_visual.visible:
		artificial_bait_visual.scale.x = -1.0 if _hooked_fish.sprite.flip_h else 1.0
	fight_hook_anchor = _hooked_fish.get_mouth_anchor_global_position()
	hook_position = hook_sprite.global_position + fight_hook_anchor - get_bait_contact_global_position()
	hook_sprite.global_position = hook_position

func _complete_wait_retrieval() -> void:
	if current_phase != Phase.WAIT:
		return
	if _hooked_fish and is_instance_valid(_hooked_fish):
		wait_retrieval_active = false
		wait_retrieval_started = false
		return
	if hook_position.y > WATER_SURFACE_Y:
		return
	_hooked_fish = null
	bite_candidate_selector.release()
	wait_retrieval_active = false
	wait_retrieval_started = false
	wait_timer = 0.0
	hook_window_timer = 0.0
	hook_position.y = WATER_SURFACE_Y
	hook_sprite.global_position = hook_position
	_enter_phase(Phase.NAVIGATE)
	hook_position = rod_tip.global_position
	hook_sprite.global_position = hook_position

func _process_hook(delta: float) -> void:
	hook_window_timer += delta
	var result := FishingHookRules.resolve(
		hook_window_timer, float(_hooked_fish.species_data.get("bite_window_ms", 0)),
		float(GameState.get_hook_window_ms()), FishingHookRules.hook_just_pressed()
	)
	if result == &"fight":
		hook_prompt.visible = false
		_enter_phase(Phase.FIGHT)
	elif result == &"miss":
		_loss_audio.play_loss()
		hook_prompt.visible = false
		_release_fish()
		_enter_phase(Phase.NAVIGATE)

func _process_fight(delta: float) -> void:
	if not _hooked_fish or not is_instance_valid(_hooked_fish):
		_enter_phase(Phase.NAVIGATE)
		return
	var is_reeling: bool = Input.is_action_pressed("recolher")
	var fish_strength: float = fish_fight_strength
	var line_strength: float = float(GameState.get_line_strength())
	var tension_at_frame_start := line_tension
	var fight_step := FishingFightRules.advance(
		delta,
		is_reeling,
		fish_strength,
		line_strength,
		int(fight_resistance_state),
		fight_resistance_elapsed,
		line_tension,
		fish_stamina,
		fish_max_stamina,
		fight_continuous_no_reel_time,
		fight_behavior,
		_get_act_1_tension_multiplier(),
		_get_act_1_maximum_tension_gain(line_strength)
	)
	fight_resistance_state = (
		FightResistanceState.OPPORTUNITY
		if int(fight_step["resistance_state"]) == FishingFightRules.ResistanceState.OPPORTUNITY
		else FightResistanceState.RESISTING
	)
	fight_resistance_elapsed = float(fight_step["resistance_elapsed"])
	line_tension = float(fight_step["line_tension"])
	fish_stamina = float(fight_step["fish_stamina"])
	fight_continuous_no_reel_time = float(fight_step["continuous_no_reel_time"])
	fish_is_exhausted = fish_is_exhausted or bool(fight_step["exhausted"])
	_hooked_fish.set_fight_intensity(float(fight_behavior.get("intensity", 1.0)), fish_is_exhausted)
	if bool(fight_step["line_broken"]):
		_handle_line_break()
		return
	if _is_hooked_fish_capture_ready():
		_refresh_fight_meters()
		_enter_phase(Phase.CATCH)
		return
	if bool(fight_step["escaped"]):
		_loss_audio.play_loss()
		_show_message("O peixe escapou!", 2.0)
		_release_fish()
		_enter_phase(Phase.NAVIGATE)
		return
	_update_hooked_fish_fight_motion(
		delta,
		is_reeling,
		fish_strength,
		fish_max_stamina,
		line_strength
	)
	var jump_pressure := _hooked_fish.advance_fight_jump(
		delta, WATER_SURFACE_Y,
		fight_resistance_state == FightResistanceState.RESISTING and not fish_is_exhausted,
		fight_behavior
	)
	if jump_pressure and is_reeling and not fish_is_exhausted:
		line_tension = minf(line_strength, line_tension + fish_strength * ACT_1_JUMP_TENSION_FACTOR * delta)
		line_tension = minf(line_tension, FishingFightRules.maximum_tension_after(tension_at_frame_start, delta, line_strength, fight_behavior))
		if line_tension >= line_strength:
			_handle_line_break()
			return
	_sync_hooked_tackle()
	if _is_hooked_fish_capture_ready():
		_refresh_fight_meters()
		_enter_phase(Phase.CATCH)
		return
	_refresh_fight_meters()

func _handle_line_break() -> void:
	_loss_audio.play_loss()
	FishingHaptics.play_line_break()
	_refresh_fight_meters()
	_show_message(tr("line_broke"), 2.0)
	_release_fish()
	_enter_phase(Phase.NAVIGATE)

func _is_hooked_fish_capture_ready() -> bool:
	return FishingFightRules.is_capture_ready(
		fish_is_exhausted,
		_get_hooked_fish_rod_distance()
	)

func _get_act_1_tension_multiplier() -> float:
	if not _hooked_fish:
		return 1.0
	return float(ACT_1_TENSION_MULTIPLIERS.get(_hooked_fish.species_data.get("id", ""), 1.0))

func _get_act_1_maximum_tension_gain(line_strength: float) -> float:
	if _hooked_fish and _hooked_fish.species_data.get("id", "") == "tambaqui":
		return line_strength * 0.27
	return INF

func _refresh_fight_meters() -> void:
	var displayed_remaining := fish_stamina
	if fish_is_exhausted and _hooked_fish and _hooked_fish.species_data.get("id", "") == "tucunare":
		displayed_remaining = FishingFightRules.capture_bar_remaining(
			fish_stamina, fish_max_stamina, fight_initial_capture_distance,
			_get_hooked_fish_rod_distance(), fish_is_exhausted
		)
	fight_hud.update_resistance(line_tension, displayed_remaining, fish_is_exhausted)

func _get_hooked_fish_rod_distance() -> float:
	if not _hooked_fish or not is_instance_valid(_hooked_fish):
		return INF
	return rod_tip.global_position.distance_to(_hooked_fish.global_position)

func _update_hooked_fish_fight_motion(
	delta: float, is_reeling: bool, fish_strength: float,
	initial_stamina: float, line_strength: float
) -> void:
	if not is_instance_valid(_hooked_fish):
		return
	var step := FishingFightMotionModel.advance(
		delta, is_reeling, fish_strength, initial_stamina, line_strength,
		rod_tip.global_position, _hooked_fish.global_position,
		fish_stamina, line_tension, fish_is_exhausted,
		int(fight_resistance_state), fight_visual_elapsed,
		fight_state_visual_multiplier, fight_motion_velocity, cast_facing_left,
		_get_fight_boundary_bias, _limit_fight_displacement_to_bounds, fight_behavior
	)
	_hooked_fish.global_position = step.position
	fight_motion_velocity = step.velocity
	var actual_velocity: Vector2 = step.actual_velocity
	if _hooked_fish.sprite and absf(actual_velocity.x) > 0.5:
		_hooked_fish.set_facing_left(actual_velocity.x < 0.0)
	_sync_hooked_tackle()
	lure_velocity = actual_velocity

func _get_fight_boundary_bias(fish_position: Vector2) -> Vector2:
	return FishingFightMotionModel.boundary_bias(fish_position, Rect2(
		Vector2(population_world_min_x, WATER_SURFACE_Y),
		Vector2(population_world_max_x - population_world_min_x, MAX_HOOK_Y - WATER_SURFACE_Y)
	))

func _limit_fight_displacement_to_bounds(
		fish_position: Vector2,
		displacement: Vector2
) -> Vector2:
	return Vector2(
		clampf(
			displacement.x,
			population_world_min_x - fish_position.x,
			population_world_max_x - fish_position.x
		),
		clampf(
			displacement.y,
			WATER_SURFACE_Y - fish_position.y,
			MAX_HOOK_Y - fish_position.y
		)
	)





func _update_fight_pull_pose(delta: float) -> void:
	var target_position := pull_rig_rest_position
	var target_rotation := pull_rig_rest_rotation
	if current_phase == Phase.FIGHT and Input.is_action_pressed("recolher"):
		var direction = -1.0 if boat_visual.flip_h else 1.0
		target_position += Vector2(-direction * FIGHT_PULL_BACKWARD_DISTANCE, 0.0)
		target_rotation -= direction * FIGHT_PULL_LEAN_RADIANS
	var blend := 1.0 - exp(-delta / FIGHT_PULL_RESPONSE_TIME)
	pull_rig.position = pull_rig.position.lerp(target_position, blend)
	pull_rig.rotation = lerp_angle(pull_rig.rotation, target_rotation, blend)
	_update_rod_tip()

func _reset_fight_pull_pose() -> void:
	if not is_instance_valid(pull_rig):
		return
	pull_rig.position = pull_rig_rest_position
	pull_rig.rotation = pull_rig_rest_rotation
	_update_rod_tip()
	if fishing_line.visible:
		_update_fishing_line()

func _update_fight_presentation(delta: float) -> void:
	if not fight_presentation_active or not _hooked_fish or not is_instance_valid(_hooked_fish):
		return
	fight_visual_elapsed += delta
	fight_state_visual_multiplier = FishingFightMotionModel.advance_visual_multiplier(
		fight_state_visual_multiplier, int(fight_resistance_state), delta
	)
	_sync_hooked_tackle()

func _reset_fight_presentation() -> void:
	fight_presentation_active = false
	fight_visual_elapsed = 0.0
	fight_resistance_state = FightResistanceState.OPPORTUNITY
	fight_resistance_elapsed = 0.0
	fight_continuous_no_reel_time = 0.0
	fight_state_visual_multiplier = FIGHT_OPPORTUNITY_VISUAL_MULTIPLIER
	fight_motion_velocity = Vector2.ZERO
	fight_hook_anchor = Vector2.ZERO
	fight_fish_hook_offset = Vector2.ZERO
	fight_initial_capture_distance = 0.0

func _process(_delta: float) -> void:
	if hook_prompt.visible:
		hook_prompt.text = SharedRuntimeUI.control_tip("instruction_hook")
	if instruction_label.visible:
		match current_phase:
			Phase.AIM: instruction_label.text = SharedRuntimeUI.control_tip("instruction_aim")
			Phase.WAIT: instruction_label.text = SharedRuntimeUI.control_tip("instruction_wait")
			Phase.HOOK: instruction_label.text = SharedRuntimeUI.control_tip("instruction_hook")
	if message_label.visible:
		var t = message_label.modulate.a
		if t <= 0.0:
			message_label.visible = false
	_update_hud()

func _update_hud() -> void:
	var bait_name = tr("bait_" + GameState.current_bait)
	bait_label.text = bait_name

func _initialize_fish_encounters() -> bool:
	fish_encounters.clear()
	fish_encounters_by_id.clear()
	var configured_centers: Array[Vector2] = []
	for encounter_config: Dictionary in population_encounter_configs:
		var encounter_id: String = String(encounter_config.get("encounter_id", ""))
		var species_id: String = String(encounter_config.get("species_id", ""))
		var home_center: Vector2 = encounter_config.get("home_center", Vector2.ZERO)
		var home_half_width: float = float(encounter_config.get("home_half_width", 0.0))
		var min_y: float = float(encounter_config.get("min_y", 0.0))
		var max_y: float = float(encounter_config.get("max_y", 0.0))
		var group_min: int = int(encounter_config.get("group_min", 0))
		var group_max: int = int(encounter_config.get("group_max", 0))
		var formation_spread: Vector2 = encounter_config.get("formation_spread", Vector2.ZERO)
		var member_roam: Vector2 = encounter_config.get("member_roam", Vector2.ZERO)
		if encounter_id.is_empty() or fish_encounters_by_id.has(encounter_id):
			return _fail_encounter_configuration("duplicate or empty encounter ID '%s'" % encounter_id)
		if species_id.is_empty() or not _is_allowed_species_id(species_id) or FishData.get_species(species_id).is_empty():
			return _fail_encounter_configuration("encounter '%s' has unresolved species '%s'" % [encounter_id, species_id])
		if home_half_width <= 0.0 or home_center.x - home_half_width < population_world_min_x or home_center.x + home_half_width > population_world_max_x:
			return _fail_encounter_configuration("encounter '%s' has an invalid horizontal home region" % encounter_id)
		if min_y < population_spawn_min_y or max_y > population_spawn_max_y or min_y > max_y:
			return _fail_encounter_configuration("encounter '%s' has an invalid vertical band" % encounter_id)
		if group_min <= 0 or group_max < group_min:
			return _fail_encounter_configuration("encounter '%s' has an invalid group-size range" % encounter_id)
		if formation_spread.x < 0.0 or formation_spread.y < 0.0 or member_roam.x < 0.0 or member_roam.y < 0.0:
			return _fail_encounter_configuration("encounter '%s' has invalid formation parameters" % encounter_id)
		for configured_center: Vector2 in configured_centers:
			if is_equal_approx(configured_center.x, home_center.x):
				return _fail_encounter_configuration("encounter '%s' stacks its center on another encounter" % encounter_id)
		configured_centers.append(home_center)
		var members: Array[FishAI] = []
		var runtime_encounter: Dictionary = encounter_config.duplicate(true)
		runtime_encounter["desired_group_size"] = randi_range(group_min, group_max)
		runtime_encounter["members"] = members
		runtime_encounter["pending_member_count"] = 0
		runtime_encounter["replenishment_requested"] = true
		_configure_encounter_travel(runtime_encounter)
		fish_encounters.append(runtime_encounter)
		fish_encounters_by_id[encounter_id] = runtime_encounter
	return not fish_encounters.is_empty()

func _fail_encounter_configuration(reason: String) -> bool:
	push_error("[FishingSpot] Invalid fish encounter configuration: %s" % reason)
	population_configuration_error_reported = true
	fish_encounters.clear()
	fish_encounters_by_id.clear()
	return false

func _configure_encounter_travel(encounter: Dictionary) -> void:
	var home_center: Vector2 = encounter["home_center"]
	var home_half_width: float = float(encounter["home_half_width"])
	var travel_half_width: float = maxf(
		ENCOUNTER_TRAVEL_MIN_HALF_WIDTH,
		home_half_width * ENCOUNTER_TRAVEL_HOME_WIDTH_FACTOR
	)
	var safe_world_min_x: float = population_world_min_x + ENCOUNTER_TRAVEL_WORLD_EDGE_INSET
	var safe_world_max_x: float = population_world_max_x - ENCOUNTER_TRAVEL_WORLD_EDGE_INSET
	var travel_min_x: float = maxf(safe_world_min_x, home_center.x - travel_half_width)
	var travel_max_x: float = minf(safe_world_max_x, home_center.x + travel_half_width)
	if travel_min_x >= travel_max_x:
		travel_min_x = population_world_min_x
		travel_max_x = population_world_max_x
	encounter["travel_min_x"] = travel_min_x
	encounter["travel_max_x"] = travel_max_x
	encounter["travel_center"] = home_center
	encounter["travel_center_speed"] = randf_range(
		ENCOUNTER_TRAVEL_SPEED_RANGE.x,
		ENCOUNTER_TRAVEL_SPEED_RANGE.y
	)
	encounter["travel_direction"] = 0.0
	_choose_next_encounter_travel_target(encounter)

func _reset_encounter_travel_to_anchor(encounter: Dictionary) -> void:
	encounter["travel_center"] = encounter["home_center"]
	encounter["travel_direction"] = 0.0
	_choose_next_encounter_travel_target(encounter)

func _choose_next_encounter_travel_target(encounter: Dictionary) -> void:
	var travel_center: Vector2 = encounter["travel_center"]
	var travel_min_x: float = float(encounter["travel_min_x"])
	var travel_max_x: float = float(encounter["travel_max_x"])
	var travel_span: float = maxf(travel_max_x - travel_min_x, 0.001)
	var previous_direction: float = float(encounter.get("travel_direction", 0.0))
	var direction: float = -signf(previous_direction)
	var normalized_position: float = (travel_center.x - travel_min_x) / travel_span
	if normalized_position <= 0.25:
		direction = 1.0
	elif normalized_position >= 0.75:
		direction = -1.0
	elif is_zero_approx(direction):
		direction = -1.0 if randf() < 0.5 else 1.0
	var target_x: float = travel_center.x
	if direction > 0.0 and travel_center.x + ENCOUNTER_TRAVEL_MIN_LEG_DISTANCE < travel_max_x:
		target_x = randf_range(travel_center.x + ENCOUNTER_TRAVEL_MIN_LEG_DISTANCE, travel_max_x)
	elif travel_center.x - ENCOUNTER_TRAVEL_MIN_LEG_DISTANCE > travel_min_x:
		direction = -1.0
		target_x = randf_range(travel_min_x, travel_center.x - ENCOUNTER_TRAVEL_MIN_LEG_DISTANCE)
	else:
		direction = 1.0
		target_x = travel_max_x
	encounter["travel_direction"] = direction
	encounter["travel_target_x"] = clampf(target_x, travel_min_x, travel_max_x)

func _advance_live_encounter_travel(delta: float) -> void:
	for encounter: Dictionary in fish_encounters:
		var members: Array[FishAI] = encounter["members"]
		if members.is_empty():
			continue
		var travel_center: Vector2 = encounter["travel_center"]
		var target_x: float = float(encounter["travel_target_x"])
		if absf(target_x - travel_center.x) <= ENCOUNTER_TRAVEL_TARGET_REACHED_DISTANCE:
			_choose_next_encounter_travel_target(encounter)
			target_x = float(encounter["travel_target_x"])
		var center_speed: float = float(encounter["travel_center_speed"])
		travel_center.x = move_toward(travel_center.x, target_x, center_speed * delta)
		travel_center.x = clampf(
			travel_center.x,
			float(encounter["travel_min_x"]),
			float(encounter["travel_max_x"])
		)
		encounter["travel_center"] = travel_center
		for fish: FishAI in members:
			if is_instance_valid(fish) and not fish.is_queued_for_deletion():
				fish.update_encounter_center(travel_center)

func _spawn_fish(local_bounds: Vector2, visible_bounds: Vector2, reserved_encounter_id: String, reserved_species_id: String) -> bool:
	if local_bounds.x > local_bounds.y:
		push_error("[FishingSpot] Invalid local fish population interval")
		return false
	var encounter: Dictionary = _get_encounter_by_id(reserved_encounter_id)
	if encounter.is_empty() or String(encounter.get("species_id", "")) != reserved_species_id:
		push_error("[FishingSpot] Encounter '%s' does not accept reserved species '%s'" % [reserved_encounter_id, reserved_species_id])
		return false
	var species: Dictionary = FishData.get_species(reserved_species_id)
	if species.is_empty() or not _is_allowed_species_id(reserved_species_id):
		push_error("[FishingSpot] Reserved species '%s' does not resolve to an allowed fish.json record" % reserved_species_id)
		return false
	var fish: FishAI = FISH_SCENE.instantiate() as FishAI
	if not fish.set_species(species):
		fish.queue_free()
		return false
	fish.smooth_free_swim = true
	var movement_profile: Dictionary = _create_encounter_member_movement_profile(encounter, fish)
	var logical_destination: Vector2 = movement_profile["logical_destination"]
	var swim_min_x: float = float(movement_profile["swim_min_x"])
	var swim_max_x: float = float(movement_profile["swim_max_x"])
	var swim_min_y: float = float(movement_profile["swim_min_y"])
	var swim_max_y: float = float(movement_profile["swim_max_y"])
	fish.configure_encounter(
		reserved_encounter_id,
		movement_profile["encounter_center"],
		movement_profile["home_offset"],
		movement_profile["roam_radius"],
		float(encounter.get("speed_variation", 0.0))
	)
	var distance_to_left: float = absf(logical_destination.x - visible_bounds.x)
	var distance_to_right: float = absf(logical_destination.x - visible_bounds.y)
	var entrance_from_left: bool = distance_to_left < distance_to_right
	if is_equal_approx(distance_to_left, distance_to_right):
		entrance_from_left = fish_in_scene.size() % 2 == 0
	fish.configure_entrance(
		logical_destination,
		swim_min_x,
		swim_max_x,
		swim_min_y,
		swim_max_y,
		visible_bounds.x,
		visible_bounds.y,
		entrance_from_left,
		0.0,
		population_entrance_padding
	)
	fish_container.add_child(fish)
	fish.fight_jump_water_exit.connect(_on_fish_jump_water_exit.bind(fish))
	fish_in_scene.append(fish)
	var members: Array[FishAI] = encounter["members"]
	members.append(fish)
	encounter["replenishment_requested"] = false
	var effective_desired_size: int = _get_effective_encounter_desired_size(encounter)
	var allowed_pending_count: int = maxi(effective_desired_size - members.size(), 0)
	_trim_pending_reservations_for_encounter(reserved_encounter_id, allowed_pending_count)
	return true

func _on_fish_jump_water_exit(fish: FishAI) -> void:
	if current_phase == Phase.FIGHT and fish == _hooked_fish and _jump_audio != null:
		_jump_audio.play_splash()

func _create_encounter_member_movement_profile(encounter: Dictionary, fish: FishAI) -> Dictionary:
	var encounter_center: Vector2 = encounter.get("travel_center", encounter["home_center"])
	var home_half_width: float = float(encounter["home_half_width"])
	var min_y: float = float(encounter["min_y"])
	var max_y: float = float(encounter["max_y"])
	var formation_spread: Vector2 = encounter["formation_spread"]
	var roam_radius: Vector2 = encounter["member_roam"]
	var members: Array[FishAI] = encounter["members"]
	var home_offset: Vector2 = Vector2.ZERO
	if fish.is_trophy_specimen():
		var maximum_separation: float = maxf(home_half_width - (roam_radius.x * 0.45), 0.0)
		var trophy_separation: float = minf(float(encounter.get("trophy_separation", maximum_separation)), maximum_separation)
		var separation_direction: float = -1.0 if randf() < 0.5 else 1.0
		home_offset = Vector2(
			separation_direction * trophy_separation,
			randf_range(-formation_spread.y, formation_spread.y)
		)
		roam_radius *= 0.45
	else:
		var formation_phase: float = randf_range(0.0, TAU) + (float(members.size()) * 2.399963)
		var radial_factor: float = randf_range(0.45, 1.0)
		home_offset = Vector2(
			cos(formation_phase) * formation_spread.x * radial_factor,
			sin(formation_phase) * formation_spread.y * radial_factor
		)
	var personal_home: Vector2 = encounter_center + home_offset
	personal_home.x = clampf(personal_home.x, population_world_min_x, population_world_max_x)
	personal_home.y = clampf(personal_home.y, min_y, max_y)
	home_offset = personal_home - encounter_center
	var personal_min_x: float = maxf(population_world_min_x, personal_home.x - roam_radius.x)
	var personal_max_x: float = minf(population_world_max_x, personal_home.x + roam_radius.x)
	var personal_min_y: float = maxf(min_y, personal_home.y - roam_radius.y)
	var personal_max_y: float = minf(max_y, personal_home.y + roam_radius.y)
	return {
		"encounter_center": encounter_center,
		"home_offset": home_offset,
		"logical_destination": Vector2(
			randf_range(personal_min_x, personal_max_x),
			randf_range(personal_min_y, personal_max_y)
		),
		"roam_radius": roam_radius,
		"swim_min_x": population_world_min_x,
		"swim_max_x": population_world_max_x,
		"swim_min_y": min_y,
		"swim_max_y": max_y
	}

func _clear_fish() -> void:
	bite_candidate_selector.release()
	for fish: FishAI in fish_in_scene:
		if is_instance_valid(fish):
			fish.queue_free()
	fish_in_scene.clear()
	_hooked_fish = null
	fish_population_anchor_valid = false
	fish_population_reconciliation_requested = true
	fish_population_lifecycle.clear_pending()
	fish_encounters.clear()
	fish_encounters_by_id.clear()
	fish_encounters_initialized = false

func _release_fish() -> void:
	bite_candidate_selector.release()
	var released_fish: FishAI = _hooked_fish
	_hooked_fish = null
	if released_fish and is_instance_valid(released_fish):
		fish_in_scene.erase(released_fish)
		var visible_bounds: Vector2 = _get_visible_horizontal_bounds()
		released_fish.dismiss(visible_bounds.x, visible_bounds.y, population_entrance_padding)
	_preserve_uninvolved_fish()
	_prune_fish_population()
	fish_population_reconciliation_requested = true
	_reset_fishing_line_simulation()

func _preserve_uninvolved_fish() -> void:
	for fish: FishAI in fish_in_scene:
		if is_instance_valid(fish) and not fish.is_queued_for_deletion():
			fish.preserve_after_encounter()

func _prune_fish_population() -> void:
	fish_in_scene = fish_population_lifecycle.prune(fish_in_scene)
	_synchronize_encounter_memberships()

func _synchronize_encounter_memberships() -> void:
	for encounter: Dictionary in fish_encounters:
		var empty_members: Array[FishAI] = []
		encounter["members"] = empty_members
	for fish: FishAI in fish_in_scene:
		if not is_instance_valid(fish) or fish.is_queued_for_deletion() or not fish.is_encounter_member():
			continue
		var encounter: Dictionary = _get_encounter_by_id(fish.encounter_id)
		if encounter.is_empty():
			continue
		var members: Array[FishAI] = encounter["members"]
		members.append(fish)
	_update_encounter_replenishment_states()

func _update_local_fish_population(delta: float) -> void:
	_prune_fish_population()
	_advance_live_encounter_travel(delta)
	var visible_bounds: Vector2 = _get_visible_horizontal_bounds()
	var local_bounds: Vector2 = _get_local_population_bounds(visible_bounds)
	if not _is_valid_population_configuration(local_bounds):
		return
	_retire_distant_fish(local_bounds, visible_bounds)
	_process_pending_fish_spawns(delta)
	visible_bounds = _get_visible_horizontal_bounds()
	local_bounds = _get_local_population_bounds(visible_bounds)
	if local_bounds.x > local_bounds.y:
		return
	var visible_width: float = maxf(visible_bounds.y - visible_bounds.x, 0.001)
	var current_anchor_x: float = (visible_bounds.x + visible_bounds.y) * 0.5
	var movement_threshold: float = visible_width * maxf(population_reconciliation_fraction, 0.0)
	var anchor_moved: bool = not fish_population_anchor_valid
	if fish_population_anchor_valid:
		anchor_moved = absf(current_anchor_x - fish_population_anchor_x) >= movement_threshold
	var local_population_count: int = _count_local_population_fish(local_bounds)
	var empty_region_requires_batch: bool = (
		local_population_count == 0
		and fish_population_lifecycle.pending_spawns.is_empty()
	)
	if fish_population_reconciliation_requested or anchor_moved or empty_region_requires_batch:
		_reconcile_encounter_population(local_bounds, current_anchor_x, anchor_moved)

func _reconcile_encounter_population(local_bounds: Vector2, current_anchor_x: float, anchor_moved: bool) -> void:
	if anchor_moved:
		fish_population_lifecycle.clear_pending()
	_refresh_encounter_pending_counts()
	var relevant_encounters: Array[Dictionary] = _get_camera_relevant_encounters(local_bounds)
	relevant_encounters.shuffle()
	var local_population_count: int = _count_local_population_fish(local_bounds)
	var local_spawn_limit: int = _get_encounter_local_spawn_limit(relevant_encounters)
	var channels: Array[Dictionary] = []
	for encounter: Dictionary in relevant_encounters:
		var members: Array[FishAI] = encounter["members"]
		var encounter_id := String(encounter.get("encounter_id", ""))
		if members.is_empty() and fish_population_lifecycle.count_pending(encounter_id) == 0:
			_reset_encounter_travel_to_anchor(encounter)
		channels.append({
			"request_id": encounter_id,
			"species_id": String(encounter.get("species_id", "")),
			"present_count": members.size(),
			"desired_count": _get_effective_encounter_desired_size(encounter),
			"payload": {"encounter_id": encounter_id},
		})
	fish_population_lifecycle.reconcile_channels(
		local_population_count,
		local_spawn_limit,
		channels,
		maxf(population_entrance_stagger, FISH_ENTRANCE_STAGGER_SECONDS)
	)
	_refresh_encounter_pending_counts()
	fish_population_anchor_x = current_anchor_x
	fish_population_anchor_valid = true
	fish_population_reconciliation_requested = false

func _process_pending_fish_spawns(delta: float) -> void:
	fish_population_lifecycle.advance_pending(delta, _spawn_dique_population_request)

func _spawn_dique_population_request(
	reserved_species_id: String,
	_sequence: int,
	payload: Dictionary
) -> void:
	var reserved_encounter_id := String(payload.get("encounter_id", ""))
	_refresh_encounter_pending_counts()
	var visible_bounds: Vector2 = _get_visible_horizontal_bounds()
	var local_bounds: Vector2 = _get_local_population_bounds(visible_bounds)
	var encounter: Dictionary = _get_encounter_by_id(reserved_encounter_id)
	if (
		local_bounds.x > local_bounds.y
		or encounter.is_empty()
		or not _is_encounter_camera_relevant(encounter, local_bounds)
	):
		fish_population_reconciliation_requested = true
		return
	var members: Array[FishAI] = encounter["members"]
	var encounter_capacity_available: bool = (
		members.size() + int(encounter.get("pending_member_count", 0))
		< _get_effective_encounter_desired_size(encounter)
	)
	var hard_capacity_available: bool = (
		_count_local_population_fish(local_bounds)
		+ _count_pending_members_for_encounters(
			_get_camera_relevant_encounters(local_bounds)
		)
		< population_hard_local_max
	)
	if not encounter_capacity_available or not hard_capacity_available:
		fish_population_reconciliation_requested = true
		return
	if not _spawn_fish(
		local_bounds,
		visible_bounds,
		reserved_encounter_id,
		reserved_species_id
	):
		fish_population_reconciliation_requested = true

func _refresh_encounter_pending_counts() -> void:
	for encounter: Dictionary in fish_encounters:
		var encounter_id := String(encounter.get("encounter_id", ""))
		encounter["pending_member_count"] = (
			fish_population_lifecycle.count_pending(encounter_id)
		)
	_update_encounter_replenishment_states()

func _update_encounter_replenishment_states() -> void:
	for encounter: Dictionary in fish_encounters:
		var members: Array[FishAI] = encounter["members"]
		encounter["replenishment_requested"] = (
			fish_population_lifecycle.needs_replenishment(
				members.size(),
				_get_effective_encounter_desired_size(encounter),
				String(encounter.get("encounter_id", ""))
			)
		)

func _trim_pending_reservations_for_encounter(encounter_id: String, maximum_pending_count: int) -> void:
	var removed_reservation := fish_population_lifecycle.trim_pending(
		encounter_id,
		maximum_pending_count
	)
	_refresh_encounter_pending_counts()
	if removed_reservation:
		fish_population_reconciliation_requested = true

func _retire_distant_fish(local_bounds: Vector2, visible_bounds: Vector2) -> void:
	var visible_width: float = maxf(visible_bounds.y - visible_bounds.x, 0.001)
	var retention_expansion: float = visible_width * maxf(population_retention_factor, 0.0)
	var retention_left_x: float = maxf(population_world_min_x, visible_bounds.x - retention_expansion)
	var retention_right_x: float = minf(population_world_max_x, visible_bounds.y + retention_expansion)
	var count_before := fish_in_scene.size()
	fish_in_scene = fish_population_lifecycle.retire_irrelevant(
		fish_in_scene,
		func(fish: FishAI) -> bool:
			return (
				_is_fish_locally_relevant(fish, local_bounds)
				or not fish.is_completely_outside_horizontal(visible_bounds.x, visible_bounds.y)
				or not fish.is_completely_outside_horizontal(retention_left_x, retention_right_x)
			),
		func(fish: FishAI) -> bool:
			return fish == _hooked_fish or fish.is_population_interaction_protected()
	)
	_synchronize_encounter_memberships()
	if fish_in_scene.size() < count_before:
		fish_population_reconciliation_requested = true

func _count_local_population_fish(local_bounds: Vector2) -> int:
	var local_count: int = 0
	for fish: FishAI in fish_in_scene:
		if not is_instance_valid(fish) or fish.is_queued_for_deletion() or not fish.is_encounter_member():
			continue
		var is_engaged: bool = fish == _hooked_fish or fish.is_population_interaction_protected()
		if is_engaged or _is_fish_locally_relevant(fish, local_bounds):
			local_count += 1
	return local_count

func _is_fish_locally_relevant(fish: FishAI, local_bounds: Vector2) -> bool:
	var activity_bounds: Vector2 = fish.get_population_activity_bounds()
	var position_is_local: bool = fish.global_position.x >= local_bounds.x and fish.global_position.x <= local_bounds.y
	var activity_overlaps_local: bool = activity_bounds.y >= local_bounds.x and activity_bounds.x <= local_bounds.y
	return position_is_local or activity_overlaps_local

func _get_camera_relevant_encounters(local_bounds: Vector2) -> Array[Dictionary]:
	var relevant_encounters: Array[Dictionary] = []
	for encounter: Dictionary in fish_encounters:
		if _is_encounter_camera_relevant(encounter, local_bounds):
			relevant_encounters.append(encounter)
	return relevant_encounters

func _is_encounter_camera_relevant(encounter: Dictionary, local_bounds: Vector2) -> bool:
	var home_center: Vector2 = encounter["home_center"]
	var home_half_width: float = float(encounter["home_half_width"])
	var activation_padding: float = maxf(float(encounter.get("activation_padding", 0.0)), 0.0)
	var activation_left_x: float = home_center.x - home_half_width - activation_padding
	var activation_right_x: float = home_center.x + home_half_width + activation_padding
	return activation_right_x >= local_bounds.x and activation_left_x <= local_bounds.y

func _get_encounter_local_spawn_limit(relevant_encounters: Array[Dictionary]) -> int:
	var configured_minimum_total: int = 0
	for encounter: Dictionary in relevant_encounters:
		configured_minimum_total += int(encounter.get("group_min", 0))
	var readable_limit: int = maxi(population_preferred_local_max, mini(configured_minimum_total, population_hard_local_max))
	return mini(readable_limit, population_hard_local_max)

func _count_pending_members_for_encounters(relevant_encounters: Array[Dictionary]) -> int:
	var pending_count: int = 0
	for encounter: Dictionary in relevant_encounters:
		pending_count += fish_population_lifecycle.count_pending(
			String(encounter.get("encounter_id", ""))
		)
	return pending_count

func _get_effective_encounter_desired_size(encounter: Dictionary) -> int:
	var members: Array[FishAI] = encounter["members"]
	var large_member_count: int = 0
	for fish: FishAI in members:
		if not is_instance_valid(fish) or fish.is_queued_for_deletion():
			continue
		if fish.is_trophy_specimen():
			return 1
		if fish.is_large_specimen():
			large_member_count += 1
	var configured_desired_size: int = int(encounter.get("desired_group_size", 1))
	if not members.is_empty() and large_member_count * 2 >= members.size():
		return int(encounter.get("group_min", configured_desired_size))
	return configured_desired_size

func _get_encounter_by_id(encounter_id: String) -> Dictionary:
	var encounter_value: Variant = fish_encounters_by_id.get(encounter_id, {})
	if encounter_value is Dictionary:
		return encounter_value
	return {}

func _is_allowed_species_id(species_id: String) -> bool:
	return population_allowed_species_ids.is_empty() or species_id in population_allowed_species_ids

func _get_local_population_bounds(visible_bounds: Vector2) -> Vector2:
	return Vector2(
		maxf(visible_bounds.x, population_world_min_x),
		minf(visible_bounds.y, population_world_max_x)
	)

func _is_valid_population_configuration(local_bounds: Vector2) -> bool:
	var configuration_is_valid: bool = (
		fish_encounters_initialized
		and population_world_min_x <= population_world_max_x
		and population_spawn_min_y <= population_spawn_max_y
		and population_preferred_local_min >= 0
		and population_preferred_local_max >= population_preferred_local_min
		and population_hard_local_max >= population_preferred_local_max
		and population_reconciliation_fraction > 0.0
		and population_retention_factor >= 0.0
		and population_entrance_padding >= 0.0
		and population_entrance_stagger >= FISH_ENTRANCE_STAGGER_SECONDS
		and local_bounds.x <= local_bounds.y
	)
	if not configuration_is_valid and not population_configuration_error_reported:
		population_configuration_error_reported = true
		push_error("[FishingSpot] Invalid local fish population configuration")
	return configuration_is_valid

func _get_visible_horizontal_bounds() -> Vector2:
	var viewport_size: Vector2 = camera.get_viewport().get_visible_rect().size
	var camera_screen_center: Vector2 = camera.get_screen_center_position()
	var camera_zoom_x: float = maxf(absf(camera.zoom.x), 0.001)
	var visible_half_width: float = float(viewport_size.x) / (2.0 * camera_zoom_x)
	return Vector2(
		camera_screen_center.x - visible_half_width,
		camera_screen_center.x + visible_half_width
	)

func _show_message(text: String, duration: float = 2.0) -> void:
	if _message_tween and _message_tween.is_valid():
		_message_tween.kill()
	message_label.text = text
	message_label.visible = true
	message_label.modulate.a = 1.0
	_message_tween = create_tween()
	_message_tween.tween_property(message_label, "modulate:a", 0.0, duration).set_delay(duration * 0.5)

func _show_act_completion() -> void:
	capture_card.dismiss()
	UISkin.play_reward(_completion_effect)
	is_act_completion_open = true
	boat.velocity = Vector2.ZERO
	act_completion_panel.visible = true
	keep_fishing_button.grab_focus()
	_set_camera_framing(false)
	_hide_instruction()

func _continue_fishing_after_act_completion() -> void:
	is_act_completion_open = false
	act_completion_panel.visible = false
	_enter_phase(Phase.NAVIGATE)

func _return_to_menu_after_act_completion() -> void:
	if not SaveManager.save_game():
		push_error("[FishingSpot] Falha ao salvar antes de voltar ao menu")
	SceneTransition.change_to("res://scenes/Main.tscn", keep_fishing_button.grab_focus)

func _update_cast_fishing_line() -> void:
	if current_phase != Phase.CAST:
		return
	cast_line_ticks += 1
	var start := rod_tip.global_position
	var end := _get_tackle_line_attachment()
	var direct_length := start.distance_to(end)
	if cast_line_ticks <= CAST_LINE_HIDE_TICKS or direct_length < CAST_LINE_SAFE_DISTANCE:
		fishing_line.visible = false
		fishing_line.clear_points()
		return
	fishing_line.visible = true
	_update_fishing_line()

func _update_fishing_line(delta: float = 0.0) -> void:
	var phase_name := _get_line_phase_name()
	var tension_ratio: float = clamp(line_tension / max(GameState.get_line_strength(), 0.001), 0.0, 1.0)
	var is_retrieving := Input.is_action_pressed("recolher")
	var line_current := 0.0
	if current_phase in [Phase.WAIT, Phase.HOOK, Phase.FIGHT]:
		line_current = _get_underwater_current_acceleration(_get_current_bait_physics_profile()) * LINE_CURRENT_SCALE
	var points := fishing_line_simulation.generate_points(
		delta,
		rod_tip.global_position,
		_get_tackle_line_attachment(),
		phase_name,
		lure_velocity,
		tension_ratio,
		is_retrieving,
		line_current
	)
	line_active = points.size() > 0
	_render_line_points(points)

func _get_line_phase_name() -> StringName:
	match current_phase:
		Phase.CAST:
			return &"CAST"
		Phase.WAIT:
			return &"WAIT"
		Phase.HOOK:
			return &"HOOK"
		Phase.FIGHT:
			return &"FIGHT"
		_:
			return &"WAIT"

func _render_fishing_line() -> void:
	_render_line_points(fishing_line_simulation.get_render_points())

func _render_line_points(global_points: PackedVector2Array) -> void:
	fishing_line.clear_points()
	for global_point in global_points:
		fishing_line.add_point(fishing_line.to_local(global_point))

func _reset_fishing_line_simulation() -> void:
	fishing_cast_model.reset()
	fishing_line_simulation.reset()
	fishing_line.clear_points()
	lure_previous_position = Vector2.ZERO
	lure_velocity = Vector2.ZERO
	lure_initial_velocity = Vector2.ZERO
	lure_airborne = false
	cast_elapsed = 0.0
	underwater_elapsed = 0.0
	line_active = false
	cast_line_ticks = 0
	terminal_presentation_time = 0.0
	artificial_bait_visual.position = Vector2.ZERO
	artificial_bait_visual.rotation = 0.0

func _configure_terminal_visual(bait_id: String) -> void:
	var uses_plug := EquipmentRegistry.is_artificial_bait(bait_id)
	var plug: Sprite2D = $Hook/ArtificialBaitVisual/Plug
	plug.texture = preload(EquipmentRegistry.BOTTOM_LURE_ART) if bait_id == EquipmentRegistry.BAIT_BOTTOM_LURE_ID else ArthurAct2EquipmentRig.PLUG_TEXTURE
	plug.self_modulate = EquipmentRegistry.get_bait_tint(bait_id)
	natural_bait_visual.visible = not uses_plug
	artificial_bait_visual.visible = uses_plug
	worm_bait_sprite.visible = bait_id == "minhoca"
	dough_bait_sprite.visible = bait_id == "massa"
	terminal_presentation_time = 0.0
	artificial_bait_visual.position = Vector2.ZERO
	artificial_bait_visual.rotation = 0.0
	artificial_bait_visual.scale = Vector2.ONE

func _update_terminal_presentation(delta: float) -> void:
	if not hook_sprite.visible or not artificial_bait_visual.visible:
		return
	terminal_presentation_time += maxf(delta, 0.0)
	var travel_direction := lure_velocity.x
	if absf(travel_direction) <= 0.5:
		travel_direction = -1.0 if cast_facing_left else 1.0
	artificial_bait_visual.scale.x = -1.0 if travel_direction < 0.0 else 1.0
	if current_phase in [Phase.CAST, Phase.WAIT] and Input.is_action_pressed("recolher"):
		artificial_bait_visual.position = Vector2.ZERO
		artificial_bait_visual.rotation = (
			sin(terminal_presentation_time * 8.0) * TERMINAL_PLUG_WOBBLE_RADIANS
		)
	else:
		artificial_bait_visual.position = Vector2(
			0.0, sin(terminal_presentation_time * 2.5) * TERMINAL_PLUG_PAUSED_BOB
		)
		artificial_bait_visual.rotation = 0.0

func _get_current_bait_physics_profile() -> Dictionary:
	return FishingWaitBaitMotionModel.get_bait_profile(GameState.current_bait)

func _get_underwater_current_acceleration(profile: Dictionary) -> float:
	var current_scale := float(profile.get("current_scale", 0.7))
	var variation := sin(underwater_elapsed * WATER_CURRENT_FREQUENCY + cast_origin_x * 0.002) * WATER_CURRENT_VARIATION
	return (WATER_CURRENT_BASE + variation) * current_scale

func runtime_ui_can_use_navigation_actions() -> bool:
	return current_phase == Phase.NAVIGATE and not is_act_completion_open

func runtime_ui_has_exclusive_modal() -> bool:
	return is_act_completion_open

func runtime_ui_set_modal_lock(locked: bool) -> void:
	runtime_ui_modal_locked = locked
	if locked:
		boat.velocity = Vector2.ZERO
		_hide_instruction()
	else:
		_set_camera_framing(current_phase != Phase.NAVIGATE)
		_update_instruction(current_phase)

func runtime_ui_permanent_equipment_changed() -> void:
	_update_hud()
	if fishing_line.visible:
		_update_fishing_line()

func _apply_catch_progression() -> void:
	if GameState.has_caught_all_dique_species() and not GameState.act_1_completed:
		GameState.act_1_completed = true
		show_act_completion_after_catch = true
