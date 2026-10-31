class_name FishingCastModel
extends RefCounted

## Shared airborne cast authority. Controllers provide only world constraints
## and water/settlement policy; their gameplay state machines remain local.

const LAUNCH_SPEED_MIN: float = 280.0
const LAUNCH_SPEED_MAX: float = 720.0
const AIR_GRAVITY: float = 900.0
const AIR_DRAG: float = 0.12
const PREVIEW_DOTS: int = 14
const PREVIEW_STEP: float = 1.0 / 60.0
const PREVIEW_MAX_STEPS: int = 180

var position: Vector2 = Vector2.ZERO
var previous_position: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var initial_velocity: Vector2 = Vector2.ZERO
var origin: Vector2 = Vector2.ZERO
var facing_sign: float = 1.0
var elapsed: float = 0.0
var active: bool = false
var complete: bool = false


func normalized_power(power: float, maximum_power: float) -> float:
	return clampf(power / maxf(maximum_power, 0.001), 0.0, 1.0)


func calculate_launch_velocity(
	power: float,
	angle: float,
	facing_left: bool,
	maximum_power: float
) -> Vector2:
	var speed := lerpf(
		LAUNCH_SPEED_MIN,
		LAUNCH_SPEED_MAX,
		normalized_power(power, maximum_power)
	)
	var horizontal_direction := -1.0 if facing_left else 1.0
	return Vector2(cos(angle) * horizontal_direction, sin(angle)) * speed


func begin_cast(
	cast_origin: Vector2,
	angle: float,
	power: float,
	maximum_power: float,
	facing_left: bool
) -> void:
	origin = cast_origin
	facing_sign = -1.0 if facing_left else 1.0
	position = origin
	previous_position = origin
	initial_velocity = calculate_launch_velocity(
		power, angle, facing_left, maximum_power
	)
	velocity = initial_velocity
	elapsed = 0.0
	active = true
	complete = false


func step_cast(
	delta: float,
	world_constraint: Callable,
	water_contact_policy: Callable
) -> Dictionary:
	assert(active, "Cannot step an inactive cast")
	previous_position = position
	var step := _step_values(
		previous_position,
		velocity,
		delta,
		origin,
		facing_sign,
		world_constraint,
		water_contact_policy
	)
	position = step.position
	velocity = step.velocity
	elapsed += delta
	if step.contact:
		active = false
		complete = true
	return {
		"previous_position": previous_position,
		"air_position": step.air_position,
		"air_velocity": step.air_velocity,
		"position": position,
		"velocity": velocity,
		"contact": step.contact,
		"complete": complete,
		"elapsed": elapsed,
	}


func get_preview_points(
	cast_origin: Vector2,
	angle: float,
	power: float,
	maximum_power: float,
	facing_left: bool,
	world_constraint: Callable,
	water_contact_policy: Callable
) -> PackedVector2Array:
	var preview_position := cast_origin
	var preview_velocity := calculate_launch_velocity(
		power, angle, facing_left, maximum_power
	)
	var preview_facing_sign := -1.0 if facing_left else 1.0
	var simulated_points: Array[Vector2] = [preview_position]
	for _step_index in range(PREVIEW_MAX_STEPS):
		var step := _step_values(
			preview_position,
			preview_velocity,
			PREVIEW_STEP,
			cast_origin,
			preview_facing_sign,
			world_constraint,
			water_contact_policy
		)
		preview_position = step.position
		preview_velocity = step.velocity
		simulated_points.append(preview_position)
		if step.contact:
			break
	var sampled := PackedVector2Array()
	for point_index in range(PREVIEW_DOTS):
		var sample_ratio := float(point_index) / float(PREVIEW_DOTS - 1)
		var sample_index := mini(
			roundi(sample_ratio * float(simulated_points.size() - 1)),
			simulated_points.size() - 1
		)
		sampled.append(simulated_points[sample_index])
	return sampled


func reset() -> void:
	position = Vector2.ZERO
	previous_position = Vector2.ZERO
	velocity = Vector2.ZERO
	initial_velocity = Vector2.ZERO
	origin = Vector2.ZERO
	facing_sign = 1.0
	elapsed = 0.0
	active = false
	complete = false


func _step_values(
	step_position: Vector2,
	step_velocity: Vector2,
	delta: float,
	cast_origin: Vector2,
	cast_facing_sign: float,
	world_constraint: Callable,
	water_contact_policy: Callable
) -> Dictionary:
	var integrated_velocity := step_velocity
	integrated_velocity.y += AIR_GRAVITY * delta
	integrated_velocity *= exp(-AIR_DRAG * delta)
	var integrated_position := step_position + integrated_velocity * delta
	var constrained: Dictionary = world_constraint.call(
		integrated_position, integrated_velocity
	)
	integrated_position = constrained.get("position", integrated_position)
	integrated_velocity = constrained.get("velocity", integrated_velocity)
	var air_position := integrated_position
	var air_velocity := integrated_velocity
	var contact: Dictionary = water_contact_policy.call(
		step_position,
		integrated_position,
		integrated_velocity,
		cast_origin,
		cast_facing_sign
	)
	var contacted := bool(contact.get("contact", false))
	if contacted:
		integrated_position = contact.get("position", integrated_position)
		integrated_velocity = contact.get("velocity", integrated_velocity)
	return {
		"air_position": air_position,
		"air_velocity": air_velocity,
		"position": integrated_position,
		"velocity": integrated_velocity,
		"contact": contacted,
	}

static func advance_aim(angle: float, left_pressed: bool, right_pressed: bool, delta: float) -> float:
	if left_pressed:
		angle -= delta
	if right_pressed:
		angle += delta
	return clampf(angle, -PI / 2.0 + 0.1, -0.1)

static func advance_charge(power: float, maximum_power: float, delta: float) -> float:
	return minf(power + 60.0 * delta, maximum_power)
