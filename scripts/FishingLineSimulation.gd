class_name FishingLineSimulation
extends RefCounted

const RENDER_POINT_COUNT: int = 32
const MIN_DISTANCE: float = 0.001
const SMOOTHING_RESPONSE: float = 12.0
const CAST_MAX_DEVIATION: float = 18.0
const WAIT_MAX_DEVIATION: float = 28.0
const HOOK_MAX_DEVIATION: float = 18.0
const FIGHT_MAX_DEVIATION: float = 14.0
const CAST_SAG_MIN: float = 4.0
const CAST_SAG_MAX: float = 18.0
const WAIT_SAG_MIN: float = 8.0
const WAIT_SAG_MAX: float = 24.0
const HOOK_SAG_MIN: float = 5.0
const HOOK_SAG_MAX: float = 14.0
const FIGHT_SAG_MIN: float = 1.0
const FIGHT_SAG_MAX: float = 14.0
const MAX_DISTANCE_DEVIATION_RATIO: float = 0.08

var current_visual_offset: Vector2 = Vector2.ZERO
var render_points: PackedVector2Array = PackedVector2Array()

func reset() -> void:
	current_visual_offset = Vector2.ZERO
	render_points.clear()

func generate_points(delta: float, start: Vector2, end: Vector2, phase_name: StringName, lure_velocity: Vector2, tension_ratio: float, is_retrieving: bool, underwater_current: float) -> PackedVector2Array:
	if not _is_valid_vector(start) or not _is_valid_vector(end):
		reset()
		return render_points

	var direct_vector := end - start
	var direct_length := direct_vector.length()
	if direct_length <= MIN_DISTANCE:
		current_visual_offset = Vector2.ZERO
		render_points = PackedVector2Array([start, end])
		return render_points

	var target_offset := _get_target_offset(direct_length, phase_name, lure_velocity, tension_ratio, is_retrieving, underwater_current)
	var response: float = 1.0 - exp(-SMOOTHING_RESPONSE * max(delta, 0.0))
	current_visual_offset = current_visual_offset.lerp(target_offset, clamp(response, 0.0, 1.0))
	current_visual_offset = _clamp_offset(current_visual_offset, direct_length, _get_phase_max_deviation(phase_name))

	render_points.clear()
	for point_index in range(RENDER_POINT_COUNT):
		var t := float(point_index) / float(RENDER_POINT_COUNT - 1)
		var point := start.lerp(end, t) + current_visual_offset * (4.0 * t * (1.0 - t))
		render_points.append(point)
	render_points[0] = start
	render_points[render_points.size() - 1] = end
	return render_points

func get_render_points() -> PackedVector2Array:
	return render_points

func _get_target_offset(direct_length: float, phase_name: StringName, _lure_velocity: Vector2, tension_ratio: float, is_retrieving: bool, _underwater_current: float) -> Vector2:
	var max_deviation: float = _get_phase_max_deviation(phase_name)
	var sag: float = _get_phase_sag(direct_length, phase_name, tension_ratio, is_retrieving)
	return _clamp_offset(Vector2(0.0, sag), direct_length, max_deviation)

func _get_phase_sag(direct_length: float, phase_name: StringName, tension_ratio: float, is_retrieving: bool) -> float:
	var sag: float = 0.0
	match phase_name:
		&"CAST":
			sag = clampf(direct_length * 0.02, CAST_SAG_MIN, CAST_SAG_MAX)
		&"WAIT":
			sag = clampf(direct_length * 0.055, WAIT_SAG_MIN, WAIT_SAG_MAX)
		&"HOOK":
			sag = clampf(direct_length * 0.035, HOOK_SAG_MIN, HOOK_SAG_MAX)
		&"FIGHT":
			var relaxed_sag: float = clampf(direct_length * 0.035, 6.0, FIGHT_SAG_MAX)
			var tight_sag: float = clampf(direct_length * 0.012, FIGHT_SAG_MIN, 4.0)
			sag = lerpf(relaxed_sag, tight_sag, clampf(tension_ratio, 0.0, 1.0))
		_:
			sag = clampf(direct_length * 0.04, WAIT_SAG_MIN, WAIT_SAG_MAX)
	if is_retrieving:
		sag *= 0.45
	return sag

func _get_phase_max_deviation(phase_name: StringName) -> float:
	match phase_name:
		&"CAST":
			return CAST_MAX_DEVIATION
		&"WAIT":
			return WAIT_MAX_DEVIATION
		&"HOOK":
			return HOOK_MAX_DEVIATION
		&"FIGHT":
			return FIGHT_MAX_DEVIATION
		_:
			return WAIT_MAX_DEVIATION

func _clamp_offset(offset: Vector2, direct_length: float, phase_max_deviation: float) -> Vector2:
	var distance_limit: float = max(direct_length * MAX_DISTANCE_DEVIATION_RATIO, 1.0)
	var limit: float = min(phase_max_deviation, distance_limit)
	var offset_length: float = offset.length()
	if offset_length > limit:
		return offset.normalized() * limit
	return offset

func _is_valid_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)
