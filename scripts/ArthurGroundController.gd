class_name ArthurGroundController
extends CharacterBody2D

## Phase 3 ground-only owner for Arthur. Fishing state remains in the narrow
## child adapter; ArthurAct2Visual stays presentation-only.

signal facing_changed(facing_left: bool)
signal movement_lock_changed(locked: bool)

@export var movement_speed: float = 260.0
@export var movement_acceleration: float = 1100.0
@export var movement_deceleration: float = 1500.0
@export var movement_turn_deceleration: float = 1900.0
@export_range(0.0, 1.0, 0.01) var movement_visual_threshold: float = 0.06
@export var gravity: float = 1800.0
@export var left_limit: float = 236.0
@export var right_limit: float = 1684.0
@export var navigation_baseline_y: float = -1.0
@export_enum("sand", "grass") var footstep_surface := "sand"
@export var footstep_contact_frames := PackedInt32Array()

@onready var arthur_visual: ArthurAct2Visual = $ArthurVisual
@onready var fishing: ArthurFishingFoundation = $FishingAdapter

var facing_left: bool = false
var movement_locked: bool = false

func _ready() -> void:
	arthur_visual.set_facing_left(facing_left)
	fishing.phase_changed.connect(_on_fishing_phase_changed)
	_on_fishing_phase_changed(fishing.current_phase)
	var footsteps := GroundFootstepAudio.new()
	footsteps.name = "FootstepAudio"
	footsteps.surface = footstep_surface
	add_child(footsteps)

func _unhandled_input(event: InputEvent) -> void:
	if movement_locked or not event.is_action_pressed(&"arremessar"):
		return
	fishing.request_aim()
	get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	var uses_fixed_baseline := navigation_baseline_y >= 0.0
	if uses_fixed_baseline:
		velocity.y = 0.0
		global_position.y = navigation_baseline_y
	elif not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	if not movement_locked:
		var input_x := Input.get_axis(&"mover_esquerda", &"mover_direita")
		velocity.x = advance_horizontal_velocity(velocity.x, input_x, delta)
		# During a reversal Arthur keeps his current facing until horizontal
		# velocity has crossed zero. This prevents a one-frame moonwalk/snap.
		if (
			not is_zero_approx(input_x)
			and (
				absf(velocity.x) <= movement_speed * movement_visual_threshold
				or signf(velocity.x) == signf(input_x)
			)
		):
			set_facing_left(input_x < 0.0)
		_update_navigation_visual()
	else:
		velocity.x = 0.0

	move_and_slide()
	global_position.x = clampf(global_position.x, left_limit, right_limit)
	if uses_fixed_baseline:
		global_position.y = navigation_baseline_y

func advance_horizontal_velocity(current_velocity: float, input_x: float, delta: float) -> float:
	var normalized_input := clampf(input_x, -1.0, 1.0)
	var target_velocity := normalized_input * movement_speed
	if is_zero_approx(normalized_input):
		return move_toward(current_velocity, 0.0, movement_deceleration * delta)
	if not is_zero_approx(current_velocity) and signf(current_velocity) != signf(target_velocity):
		return move_toward(current_velocity, 0.0, movement_turn_deceleration * delta)
	return move_toward(current_velocity, target_velocity, movement_acceleration * delta)

func set_facing_left(value: bool) -> void:
	if facing_left == value:
		return
	facing_left = value
	arthur_visual.set_facing_left(facing_left)
	facing_changed.emit(facing_left)

func get_ground_contact_marker() -> Marker2D:
	return $GroundContact

func get_camera_anchor() -> Marker2D:
	return $CameraAnchor

func _on_fishing_phase_changed(phase: int) -> void:
	var should_lock := phase != ArthurFishingFoundation.Phase.NAVIGATE
	if movement_locked == should_lock:
		if not should_lock:
			_update_navigation_visual()
		return
	movement_locked = should_lock
	velocity.x = 0.0
	if not movement_locked:
		_update_navigation_visual()
	movement_lock_changed.emit(movement_locked)

func _update_navigation_visual() -> void:
	if fishing.current_phase != ArthurFishingFoundation.Phase.NAVIGATE:
		return
	var speed_ratio := clampf(absf(velocity.x) / maxf(movement_speed, 0.001), 0.0, 1.0)
	var state := (
		ArthurAct2Visual.State.IDLE
		if speed_ratio < movement_visual_threshold
		else ArthurAct2Visual.State.WALK
	)
	if arthur_visual.get_current_state() != state:
		arthur_visual.play_state(state)
	arthur_visual.set_walk_speed_ratio(speed_ratio)
