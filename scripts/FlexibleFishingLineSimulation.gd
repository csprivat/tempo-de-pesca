extends FishingLineSimulation

## Two independent control points let the line trail the lure while keeping both attachments exact.

var near_rod := Vector2.ZERO
var near_lure := Vector2.ZERO
var entry_slack := 0.0
var last_phase: StringName = &""

func reset() -> void:
	super.reset()
	near_rod = Vector2.ZERO
	near_lure = Vector2.ZERO
	entry_slack = 0.0
	last_phase = &""

func generate_points(delta: float, start: Vector2, end: Vector2, phase_name: StringName, lure_velocity: Vector2, tension_ratio: float, is_retrieving: bool, _underwater_current: float) -> PackedVector2Array:
	var span := end - start
	var distance := span.length()
	if distance < MIN_DISTANCE:
		return PackedVector2Array([start, end])
	if last_phase == &"CAST" and phase_name == &"WAIT":
		entry_slack = 36.0
	last_phase = phase_name
	entry_slack *= exp(-3.5 * delta)
	var slack := _get_phase_sag(distance, phase_name, tension_ratio, is_retrieving)
	var tangent := span / distance
	var cross_motion := lure_velocity - tangent * lure_velocity.dot(tangent)
	var trail := -cross_motion.limit_length(440.0)
	var rod_target := Vector2(0, slack * 0.7)
	var lure_target := Vector2(0, slack * 1.2)
	if phase_name == &"CAST":
		slack = minf(distance * 0.16, 104.0)
		rod_target = Vector2(0, slack * 0.85) + trail * 0.045
		lure_target = Vector2(0, slack * 0.65) + trail * 0.16
	elif phase_name == &"WAIT":
		rod_target.y += entry_slack * 0.55
		lure_target.y += entry_slack
		lure_target += trail * (0.022 if is_retrieving else 0.055)
	var response := 1.0 - exp(-(14.0 if is_retrieving else 8.0) * delta)
	near_rod = near_rod.lerp(rod_target, response)
	near_lure = near_lure.lerp(lure_target, response)
	var offset_limit := distance * 0.35
	var p1 := start + span / 3.0 + near_rod.limit_length(offset_limit)
	var p2 := end - span / 3.0 + near_lure.limit_length(offset_limit)
	render_points.resize(RENDER_POINT_COUNT)
	for i in range(RENDER_POINT_COUNT):
		render_points[i] = start.bezier_interpolate(p1, p2, end, float(i) / (RENDER_POINT_COUNT - 1))
	render_points[0] = start
	render_points[-1] = end
	return render_points
