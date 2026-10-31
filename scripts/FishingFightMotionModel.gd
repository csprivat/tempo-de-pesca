class_name FishingFightMotionModel
extends RefCounted

## Validated Dique motion, shared by every act. The map supplies only a target
## and geometric constraints. No species, map or scene ownership lives here.
const FIGHT_STRUGGLE_HORIZONTAL_MAX: float = 14.0
const FIGHT_STRUGGLE_VERTICAL_MAX: float = 8.0
const FIGHT_STRUGGLE_PRIMARY_FREQUENCY: float = 1.8
const FIGHT_STRUGGLE_SECONDARY_FREQUENCY: float = 2.45
const FIGHT_STRUGGLE_EASE_IN_DURATION: float = 0.18
const FIGHT_STRENGTH_REFERENCE_MAX: float = 20.0
const FIGHT_OUTWARD_SPEED_MIN: float = 38.0
const FIGHT_OUTWARD_SPEED_MAX: float = 88.0
const FIGHT_INWARD_RETRIEVAL_SPEED: float = 82.0
const FIGHT_OUTWARD_EXHAUSTED_FACTOR: float = 0.55
const FIGHT_OUTWARD_TENSION_FACTOR_RANGE: Vector2 = Vector2(0.90, 1.10)
const FIGHT_MOTION_RESPONSE_SPEED: float = 5.0
const FIGHT_BOUNDARY_STEERING_WEIGHT: float = 2.5
const FIGHT_EXHAUSTED_RESISTING_RETRIEVAL_SPEED: float = 44.0
const FIGHT_EXHAUSTED_MIN_INWARD_SPEED: float = 20.0
const OPPORTUNITY_VISUAL_MULTIPLIER: float = 0.65
const RESISTING_VISUAL_MULTIPLIER: float = 1.35
const VISUAL_RESPONSE_SPEED: float = 3.5

static func advance_visual_multiplier(value: float, state: int, delta: float) -> float:
	var target := OPPORTUNITY_VISUAL_MULTIPLIER
	if state == FishingFightRules.ResistanceState.RESISTING:
		target = RESISTING_VISUAL_MULTIPLIER
	return move_toward(value, target, VISUAL_RESPONSE_SPEED * delta)

static func advance(
	delta: float, is_reeling: bool, fish_strength: float,
	initial_stamina: float, line_strength: float,
	rod_position: Vector2, fish_position: Vector2,
	fish_stamina: float, line_tension: float, fish_is_exhausted: bool,
	fight_resistance_state: int, fight_visual_elapsed: float,
	fight_state_visual_multiplier: float, fight_motion_velocity: Vector2,
	cast_facing_left: bool, boundary_bias_at: Callable, limit_displacement: Callable,
	behavior: Dictionary = {}
) -> Dictionary:
	var rod_to_fish: Vector2 = fish_position - rod_position
	var rod_to_fish_distance: float = maxf(rod_to_fish.length(), 0.001)
	var radial_outward_direction: Vector2 = rod_to_fish / rod_to_fish_distance
	var boundary_bias: Vector2 = boundary_bias_at.call(fish_position)
	var stamina_ratio: float = clampf(fish_stamina / maxf(initial_stamina, 0.001), 0.0, 1.0)
	var tension_ratio: float = clampf(line_tension / maxf(line_strength, 0.001), 0.0, 1.0)
	var strength_ratio: float = clampf(fish_strength / FIGHT_STRENGTH_REFERENCE_MAX, 0.0, 1.0)
	var struggle_ease: float = clampf(
		fight_visual_elapsed / FIGHT_STRUGGLE_EASE_IN_DURATION,
		0.0,
		1.0
	)
	struggle_ease = struggle_ease * struggle_ease * (3.0 - 2.0 * struggle_ease)
	var phase := float(behavior.get("motion_phase", 0.0))
	var primary_time: float = fight_visual_elapsed * TAU * FIGHT_STRUGGLE_PRIMARY_FREQUENCY + phase
	var secondary_time: float = fight_visual_elapsed * TAU * FIGHT_STRUGGLE_SECONDARY_FREQUENCY + phase * 0.73
	var struggle_velocity: Vector2 = Vector2(
		sin(primary_time) * FIGHT_STRUGGLE_HORIZONTAL_MAX,
		sin(secondary_time + 0.65) * FIGHT_STRUGGLE_VERTICAL_MAX
	) * struggle_ease * fight_state_visual_multiplier
	var target_velocity: Vector2 = struggle_velocity * 0.60
	if fish_is_exhausted and is_reeling:
		var exhausted_retrieval_speed: float = FIGHT_INWARD_RETRIEVAL_SPEED
		if fight_resistance_state == FishingFightRules.ResistanceState.RESISTING:
			exhausted_retrieval_speed = FIGHT_EXHAUSTED_RESISTING_RETRIEVAL_SPEED
		target_velocity = -radial_outward_direction * exhausted_retrieval_speed + struggle_velocity * 0.20
	elif fight_resistance_state == FishingFightRules.ResistanceState.RESISTING:
		var horizontal_escape_direction: float = signf(radial_outward_direction.x)
		if is_zero_approx(horizontal_escape_direction):
			horizontal_escape_direction = -1.0 if cast_facing_left else 1.0
		var outward_direction: Vector2 = Vector2(
			horizontal_escape_direction,
			clampf(radial_outward_direction.y, -0.35, 0.35)
		).normalized()
		outward_direction = (
			outward_direction.rotated(float(behavior.get("escape_angle", 0.0))) + boundary_bias * FIGHT_BOUNDARY_STEERING_WEIGHT
		).normalized()
		var outward_speed: float = lerpf(
			FIGHT_OUTWARD_SPEED_MIN,
			FIGHT_OUTWARD_SPEED_MAX,
			strength_ratio
		)
		outward_speed *= lerpf(FIGHT_OUTWARD_EXHAUSTED_FACTOR, 1.0, stamina_ratio)
		outward_speed *= float(behavior.get("intensity", 1.0))
		outward_speed *= lerpf(
			FIGHT_OUTWARD_TENSION_FACTOR_RANGE.x,
			FIGHT_OUTWARD_TENSION_FACTOR_RANGE.y,
			tension_ratio
		)
		target_velocity = outward_direction * outward_speed + struggle_velocity * 0.35
	elif is_reeling:
		var inward_boundary_bias: Vector2 = Vector2(boundary_bias.x, 0.0)
		var inward_direction: Vector2 = (
			-radial_outward_direction
			+ inward_boundary_bias * FIGHT_BOUNDARY_STEERING_WEIGHT
		).normalized()
		target_velocity = inward_direction * FIGHT_INWARD_RETRIEVAL_SPEED + struggle_velocity * 0.30
	else:
		target_velocity += boundary_bias * FIGHT_OUTWARD_SPEED_MIN
	var motion_response: float = 1.0 - exp(-FIGHT_MOTION_RESPONSE_SPEED * delta)
	fight_motion_velocity = fight_motion_velocity.lerp(target_velocity, motion_response)
	if fish_is_exhausted and is_reeling:
		var radial_velocity: float = fight_motion_velocity.dot(radial_outward_direction)
		if radial_velocity > -FIGHT_EXHAUSTED_MIN_INWARD_SPEED:
			fight_motion_velocity += radial_outward_direction * (
				-FIGHT_EXHAUSTED_MIN_INWARD_SPEED - radial_velocity
			)
	var requested_displacement: Vector2 = fight_motion_velocity * delta
	var safe_displacement: Vector2 = limit_displacement.call(
		fish_position,
		requested_displacement
	)
	if fish_is_exhausted and is_reeling:
		var exhausted_rod_relative_position: Vector2 = fish_position - rod_position
		var exhausted_inward_progress: float = exhausted_rod_relative_position.dot(safe_displacement)
		if exhausted_inward_progress < 0.0 and safe_displacement.length_squared() > 0.0:
			var exhausted_closest_approach_fraction: float = clampf(
				-exhausted_inward_progress / safe_displacement.length_squared(),
				0.0,
				1.0
			)
			safe_displacement *= exhausted_closest_approach_fraction
	elif fight_resistance_state == FishingFightRules.ResistanceState.OPPORTUNITY and is_reeling:
		var rod_relative_position: Vector2 = fish_position - rod_position
		var inward_progress: float = rod_relative_position.dot(safe_displacement)
		if inward_progress < 0.0 and safe_displacement.length_squared() > 0.0:
			var closest_approach_fraction: float = clampf(
				-inward_progress / safe_displacement.length_squared(),
				0.0,
				1.0
			)
			safe_displacement *= closest_approach_fraction
	var actual_velocity := safe_displacement / maxf(delta, 0.000001)
	if not safe_displacement.is_equal_approx(requested_displacement):
		fight_motion_velocity = actual_velocity
	return {"position": fish_position + safe_displacement,
		"velocity": fight_motion_velocity, "actual_velocity": actual_velocity}

const FIGHT_BOUNDARY_HORIZONTAL_MARGIN: float = 160.0
const FIGHT_BOUNDARY_VERTICAL_MARGIN: float = 80.0

static func boundary_bias(fish_position: Vector2, bounds: Rect2) -> Vector2:
	var boundary_bias: Vector2 = Vector2.ZERO
	var left_influence: float = clampf(
		(bounds.position.x + FIGHT_BOUNDARY_HORIZONTAL_MARGIN - fish_position.x)
		/ FIGHT_BOUNDARY_HORIZONTAL_MARGIN,
		0.0,
		1.0
	)
	var right_influence: float = clampf(
		(fish_position.x - (bounds.end.x - FIGHT_BOUNDARY_HORIZONTAL_MARGIN))
		/ FIGHT_BOUNDARY_HORIZONTAL_MARGIN,
		0.0,
		1.0
	)
	var surface_influence: float = clampf(
		(bounds.position.y + FIGHT_BOUNDARY_VERTICAL_MARGIN - fish_position.y)
		/ FIGHT_BOUNDARY_VERTICAL_MARGIN,
		0.0,
		1.0
	)
	var bottom_influence: float = clampf(
		(fish_position.y - (bounds.end.y - FIGHT_BOUNDARY_VERTICAL_MARGIN))
		/ FIGHT_BOUNDARY_VERTICAL_MARGIN,
		0.0,
		1.0
	)
	boundary_bias.x = left_influence - right_influence
	boundary_bias.y = surface_influence - bottom_influence
	return boundary_bias

