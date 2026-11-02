class_name CristianFishingNPC
extends Node2D

## Ambient animation, not a second fishing simulation. No catch or fish ownership.
enum State { WAITING, CASTING, FISHING, SNAGGED, RECOVERING, WALKING }
const STATE_ANIMATIONS: Array[StringName] = [
	&"waiting", &"casting", &"fishing", &"snagged", &"recovering", &"walking",
]
const STATE_GROUND_OFFSETS := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
const CELEBRATION_GROUND_OFFSET: float = -8.0
const SHEET_SCALE := Vector2(0.6, 0.6)
const LEGACY_CELEBRATION_SCALE := Vector2(0.17, 0.17)
const ROD_SCALE: float = 0.09
const LURE_TEXTURE: Texture2D = preload("res://assets/acts/act_2/equipment/fishing/midwater_plug_right_v1.png")
const LURE_SCALE: float = 0.2
const LURE_LINE_PIVOT := Vector2(224.0, 64.0)
const ROD_REAR_OFFSET := Vector2(178.0 * ROD_SCALE, 0.0)
const ROD_TIP_OFFSET := Vector2(-1440.0 * ROD_SCALE, 5.0 * ROD_SCALE)
const WAIT_HAND_SOURCE := Vector2(313, 217)
const WAIT_ROD_ANGLE: float = 42.0
# Each key is (animation frame, hand x, hand y, rod angle). Source positions
# are measured on the 512 px cells before the sprite is mirrored in the scene.
const FISHING_POSE_KEYS := [
	Vector4(0, 313, 217, 42), Vector4(9, 313, 220, 42),
	Vector4(12, 313, 214, 42), Vector4(15, 313, 202, 42),
	Vector4(18, 313, 200, 42), Vector4(21, 313, 210, 42),
	Vector4(24, 313, 217, 42),
]
const CAST_POSE_KEYS := [
	Vector4(0, 313, 160, 50), Vector4(2, 348, 184, 50),
	Vector4(6, 200, 208, 115), Vector4(10, 175, 180, 145),
	Vector4(12, 270, 147, 115), Vector4(14, 385, 100, 65),
	Vector4(16, 410, 145, 45), Vector4(18, 397, 187, 30),
	Vector4(22, 385, 200, 25), Vector4(26, 385, 200, 25),
]
const SNAG_POSE_KEYS := [
	Vector4(0, 313, 217, 42), Vector4(4, 313, 217, 42),
	Vector4(6, 328, 174, 48), Vector4(10, 328, 184, 48),
	Vector4(15, 318, 195, 46), Vector4(19, 313, 210, 44),
	Vector4(24, 313, 217, 42),
]
const RECOVERY_POSE_STATES: Array[State] = [
	State.CASTING, State.CASTING, State.FISHING,
]
@export var first_delay := Vector2(8.0, 16.0)
@export var opportunity_delay := Vector2(12.0, 24.0)
@export var water_wait_duration := Vector2(20.0, 35.0)
@export var water_target_x := Vector2(-300.0, -140.0)
@export var water_target_y := Vector2(190.0, 235.0)
@export var snag_cast_interval := Vector2i(5, 9)
@export var snag_cooldown: float = 120.0
@export var walk_delay := Vector2(2.0, 4.0)
@export var walk_distance := Vector2(40.0, 60.0)
@export var walk_speed: float = 80.0
@export var branch_anchor_path := NodePath("../SurfaceArt/PlayableBankTree/PauBrasil/SnagAnchor")
var state: State = State.WAITING
var eligible: bool = false
var suspended: bool = false
var opportunity_remaining: float = 0.0
var cooldown_remaining: float = 0.0
var elapsed: float = 0.0
var snag_count: int = 0
var celebrating: bool = false
var _will_snag: bool = false
var _lure := Vector2.ZERO
var _cast_target := Vector2.ZERO
var _cast_release_tip := Vector2.ZERO
var _water_wait_duration: float = 0.0
var _casts_until_snag: int = 0
var _recovery_start := Vector2.ZERO
var _walk_delay_remaining: float = 0.0
var _walk_home_x: float = 0.0
var _walk_extent: float = 0.0
var _walked_this_cycle: bool = false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	$Visual.frame_changed.connect(_on_visual_frame_changed)
	_rng.randomize()
	opportunity_remaining = _rng.randf_range(first_delay.x, first_delay.y)
	_walk_home_x = position.x
	_walk_delay_remaining = _rng.randf_range(walk_delay.x, walk_delay.y)
	_casts_until_snag = _roll_casts_until_snag()
	_lure = _get_rod_tip_for_presentation()
	_apply_visual_state()
	queue_redraw()

func _process(delta: float) -> void:
	_update_snag_label()
	if suspended or celebrating:
		return
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	if state == State.WAITING:
		if not eligible:
			return
		opportunity_remaining -= delta
		if not _walked_this_cycle:
			_walk_delay_remaining -= delta
			if _walk_delay_remaining <= 0.0:
				_begin_short_walk()
				return
		if opportunity_remaining <= 0.0:
			_begin_automatic_cast()
		return
	elapsed += delta
	match state:
		State.WALKING:
			var one_way: float = _walk_extent / walk_speed
			var distance: float = minf(elapsed, 2.0 * one_way - elapsed) * walk_speed
			position.x = _walk_home_x - maxf(0.0, distance)
			$Visual.flip_h = elapsed <= one_way
			if elapsed >= 2.0 * one_way:
				position.x = _walk_home_x
				$Visual.flip_h = true
				_set_state(State.WAITING)
		State.CASTING:
			var t := clampf(elapsed / 0.9, 0.0, 1.0)
			var cast_start: Vector2 = _cast_release_tip
			_lure = cast_start.bezier_interpolate(
				cast_start + Vector2(-35, -55),
				_cast_target + Vector2(0, -95),
				_cast_target,
				t
			)
			if t >= 1.0:
				elapsed = 0.0
				if _will_snag:
					_set_state(State.SNAGGED)
					snag_count += 1
					cooldown_remaining = snag_cooldown
					_casts_until_snag = _roll_casts_until_snag()
				else:
					_set_state(State.FISHING)
		State.FISHING:
			_lure = _cast_target + Vector2(0, sin(elapsed * 3.2) * 3.0)
			if elapsed >= _water_wait_duration:
				_recovery_start = _lure
				_set_state(State.RECOVERING)
		State.SNAGGED:
			$Visual.rotation = sin(elapsed * 7.0) * 0.025
			if elapsed >= 3.8:
				_recovery_start = _lure
				_set_state(State.RECOVERING)
		State.RECOVERING:
			_lure = _recovery_start.lerp(
				_get_rod_tip_for_presentation(), clampf(elapsed / 1.3, 0.0, 1.0)
			)
			if elapsed >= 1.3:
				_finish_cycle()
	_update_snag_label()
	queue_redraw()

func begin_cast(snag: bool) -> bool:
	if state != State.WAITING or suspended or not eligible:
		return false
	_will_snag = snag and cooldown_remaining <= 0.0
	_cast_target = to_local((get_node(branch_anchor_path) as Node2D).global_position) if _will_snag else _random_water_target()
	_water_wait_duration = _rng.randf_range(water_wait_duration.x, water_wait_duration.y)
	_set_state(State.CASTING)
	_cast_release_tip = _get_rod_tip_for_presentation()
	_lure = _cast_release_tip
	_update_snag_label()
	return true

func reset_presentation() -> void:
	celebrating = false
	position.x = _walk_home_x
	$Visual.flip_h = true
	_finish_cycle()
	queue_redraw()

func set_celebrating(active: bool) -> void:
	celebrating = active
	$Visual.rotation = 0.0
	if celebrating:
		$Visual.scale = LEGACY_CELEBRATION_SCALE
		$Visual.offset.y = CELEBRATION_GROUND_OFFSET
		$Visual.play(&"celebrating")
	else:
		_apply_visual_state()
	_update_rod_visual()
	_update_snag_label()
	queue_redraw()

func _finish_cycle() -> void:
	position.x = _walk_home_x
	$Visual.flip_h = true
	_set_state(State.WAITING)
	_lure = _get_rod_tip_for_presentation()
	$Visual.rotation = 0.0
	opportunity_remaining = _rng.randf_range(opportunity_delay.x, opportunity_delay.y)
	_walk_delay_remaining = _rng.randf_range(walk_delay.x, walk_delay.y)
	_walked_this_cycle = false
	_update_snag_label()

func _begin_short_walk() -> void:
	_walked_this_cycle = true
	_walk_extent = _rng.randf_range(walk_distance.x, walk_distance.y)
	$Visual.flip_h = true
	_set_state(State.WALKING)

func _begin_automatic_cast() -> void:
	var should_snag := _casts_until_snag <= 1 and cooldown_remaining <= 0.0
	if not begin_cast(should_snag):
		return
	if not should_snag and _casts_until_snag > 1:
		_casts_until_snag -= 1

func _random_water_target() -> Vector2:
	return Vector2(
		_rng.randf_range(water_target_x.x, water_target_x.y),
		_rng.randf_range(water_target_y.x, water_target_y.y)
	)

func _roll_casts_until_snag() -> int:
	return _rng.randi_range(snag_cast_interval.x, snag_cast_interval.y)

func _update_snag_label() -> void:
	$SnagLabel.visible = state == State.SNAGGED and eligible and not suspended and not celebrating

func _set_state(next_state: State) -> void:
	state = next_state
	elapsed = 0.0
	_apply_visual_state()

func _apply_visual_state() -> void:
	if celebrating:
		return
	$Visual.scale = SHEET_SCALE
	$Visual.offset.y = STATE_GROUND_OFFSETS[state]
	$Visual.play(STATE_ANIMATIONS[state])
	if state == State.RECOVERING:
		_apply_recovery_frame_alignment()
	_update_rod_visual()
	queue_redraw()

func _on_visual_frame_changed() -> void:
	if state == State.RECOVERING:
		_apply_recovery_frame_alignment()
	_update_rod_visual()
	queue_redraw()

func _get_recovery_pose_state() -> State:
	var frame_index := clampi($Visual.frame, 0, RECOVERY_POSE_STATES.size() - 1)
	return RECOVERY_POSE_STATES[frame_index]

func _apply_recovery_frame_alignment() -> void:
	$Visual.offset.y = STATE_GROUND_OFFSETS[_get_recovery_pose_state()]

func _pose_at(frame_index: int, pose_keys: Array) -> Vector4:
	for index in range(1, pose_keys.size()):
		var next_pose: Vector4 = pose_keys[index]
		if frame_index <= int(next_pose.x):
			var previous_pose: Vector4 = pose_keys[index - 1]
			var amount: float = float(frame_index - int(previous_pose.x)) / (next_pose.x - previous_pose.x)
			return previous_pose.lerp(next_pose, amount)
	return pose_keys[-1]

func _cast_pose_at(frame_index: int) -> Vector4:
	return _pose_at(frame_index, CAST_POSE_KEYS)

func _rod_pose_for_presentation() -> Vector4:
	if state == State.CASTING:
		return _cast_pose_at($Visual.frame)
	if state == State.FISHING:
		return _pose_at($Visual.frame, FISHING_POSE_KEYS)
	if state == State.SNAGGED:
		return _pose_at($Visual.frame, SNAG_POSE_KEYS)
	if state == State.RECOVERING:
		match $Visual.frame:
			0:
				return _cast_pose_at(26)
			1:
				return _cast_pose_at(10)
	return Vector4(0, WAIT_HAND_SOURCE.x, WAIT_HAND_SOURCE.y, WAIT_ROD_ANGLE)

func _get_rod_grip_for_presentation() -> Vector2:
	var pose := _rod_pose_for_presentation()
	return $Visual.position + Vector2(
		(256.0 - pose.y) * SHEET_SCALE.x,
		(pose.z - 256.0) * SHEET_SCALE.y
	)

func _get_rod_angle_for_presentation() -> float:
	return deg_to_rad(_rod_pose_for_presentation().w)

func _get_rod_butt_for_presentation() -> Vector2:
	return _get_rod_grip_for_presentation() + ROD_REAR_OFFSET.rotated(_get_rod_angle_for_presentation())

func _get_rod_tip_for_presentation() -> Vector2:
	return _get_rod_grip_for_presentation() + ROD_TIP_OFFSET.rotated(_get_rod_angle_for_presentation())

func _update_rod_visual() -> void:
	var rod: Node2D = $RodGrip
	rod.visible = not celebrating and state in [State.CASTING, State.FISHING, State.SNAGGED, State.RECOVERING]
	if rod.visible:
		rod.position = _get_rod_grip_for_presentation()
		rod.rotation = _get_rod_angle_for_presentation()

func _get_line_points(start: Vector2, end: Vector2) -> PackedVector2Array:
	var span := end - start
	var distance := span.length()
	if distance < 2.0:
		return PackedVector2Array([start, end])
	var perpendicular := Vector2(-span.y, span.x) / distance
	var bow := clampf(distance * 0.12, 6.0, 36.0)
	var sag := clampf(distance * 0.08, 4.0, 26.0)
	match state:
		State.CASTING:
			bow *= 1.0 + 0.3 * sin(PI * clampf(elapsed / 0.9, 0.0, 1.0))
		State.FISHING:
			bow += sin(elapsed * 1.8) * 4.0
		State.SNAGGED:
			bow = minf(bow, 8.0)
			sag = minf(sag, 8.0)
		State.RECOVERING:
			bow *= clampf(1.0 - elapsed / 1.3, 0.25, 1.0)
	var control_1 := start + span * 0.25 + perpendicular * bow + Vector2(0.0, sag * 0.4)
	var control_2 := start + span * 0.75 + perpendicular * bow + Vector2(0.0, sag)
	var points := PackedVector2Array()
	for index in range(25):
		var t := float(index) / 24.0
		points.append(start.bezier_interpolate(control_1, control_2, end, t))
	return points

func _draw_fishing_line(start: Vector2, end: Vector2) -> void:
	if start.distance_to(end) < 2.0:
		return
	draw_polyline(_get_line_points(start, end), Color(0.94, 0.87, 0.68, 0.82), 1.5, true)

func _draw_artificial_lure() -> void:
	var size := Vector2(LURE_TEXTURE.get_size()) * LURE_SCALE
	var origin := _lure - LURE_LINE_PIVOT * LURE_SCALE
	draw_texture_rect(LURE_TEXTURE, Rect2(origin, size), false)

func _draw() -> void:
	if celebrating or state == State.WAITING or state == State.WALKING:
		return
	if state == State.SNAGGED:
		_draw_fishing_line(_get_rod_tip_for_presentation(), _lure)
		_draw_artificial_lure()
		return
	var tip := _get_rod_tip_for_presentation()
	_draw_fishing_line(tip, _lure)
	_draw_artificial_lure()
