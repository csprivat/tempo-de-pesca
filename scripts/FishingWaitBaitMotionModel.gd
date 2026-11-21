class_name FishingWaitBaitMotionModel
extends RefCounted

## Shared free-terminal motion during WAIT. Maps provide currents and legal
## geometry; this model owns the bait profiles, water-entry retention and the
## acceleration/drag law used before retrieval overrides the free motion.

const WATER_ENTRY_VELOCITY_RETENTION: float = 0.32
const CONTROL_ACCELERATION: float = 300.0
const MAX_MANUAL_SINK_SPEED_BONUS: float = 140.0
const MIN_FREE_DEPTH_BELOW_SURFACE: float = 40.0
const HORIZONTAL_RESTORE_ACCELERATION: float = 0.12
const BOTTOM_LURE_BRAKING_DISTANCE_PX: float = 100.0
const BOTTOM_LURE_DESCENT_DAMPING: float = 0.22
const BOTTOM_LURE_MIN_SINK_SPEED: float = 12.0
const BAIT_PHYSICS_PROFILES := {
	"minhoca": {"gravity": 52.0, "drag": 4.1, "max_sink_speed": 62.0, "current_scale": 1.0},
	"massa": {"gravity": 82.0, "drag": 4.7, "max_sink_speed": 88.0, "current_scale": 0.7},
	"artificial": {"gravity": 118.0, "drag": 5.4, "max_sink_speed": 116.0, "current_scale": 0.4},
	EquipmentRegistry.BAIT_COASTAL_PLUG_ID: {
		"gravity": 28.0, "drag": 5.4, "max_sink_speed": 32.0, "current_scale": 0.4,
	},
	EquipmentRegistry.BAIT_BOTTOM_LURE_ID: {
		"gravity": 280.0, "drag": 4.8, "max_sink_speed": 130.0, "current_scale": 0.3,
		"retrieve_speed_scale": 0.72,
	},
}

## Whole WAIT step, including the release transition after retrieval. Geometry
## and the already approved vertical-only depth control are explicit adapter
## inputs. Releasing retrieval cancels its upward velocity, then free sinking
## resumes on the next step.
static func advance(
	position: Vector2, velocity: Vector2, delta: float,
	reel_held: bool, depth_input: float, bait_id: String,
	origin_x: float, rod_position: Vector2, water_bounds: Rect2,
	retrieval_active: bool, retrieval_started: bool,
	current_acceleration: float = 0.0, vertical_depth_control: bool = false,
	restore_toward_origin: bool = true
) -> Dictionary:
	if vertical_depth_control and depth_input > 0.0:
		reel_held = false
	var profile := get_bait_profile(bait_id)
	var horizontal_acceleration := current_acceleration
	if restore_toward_origin:
		horizontal_acceleration += get_horizontal_restore_acceleration(origin_x, position.x)
	velocity = advance_free_velocity(
		velocity, delta, depth_input, profile, horizontal_acceleration
	)
	if bait_id == EquipmentRegistry.BAIT_BOTTOM_LURE_ID and not reel_held and depth_input <= 0.0:
		var braking_distance := water_bounds.end.y - position.y - BOTTOM_LURE_BRAKING_DISTANCE_PX
		var sink_limit := maxf(braking_distance * BOTTOM_LURE_DESCENT_DAMPING, BOTTOM_LURE_MIN_SINK_SPEED)
		velocity.y = minf(velocity.y, sink_limit)
	if vertical_depth_control and depth_input > 0.0:
		velocity.x = 0.0
	var previous_position := position
	position += velocity * delta
	if reel_held:
		retrieval_active = true
		retrieval_started = true
		var step := FishingRetrieveModel.advance_toward_surface(
			previous_position, rod_position, water_bounds.position.y, delta,
			FishingRetrieveModel.DEFAULT_RETRIEVE_SPEED * float(profile.get("retrieve_speed_scale", 1.0))
		)
		position = step.position
		velocity = (position - previous_position) / maxf(delta, 0.000001)
	elif retrieval_active:
		retrieval_active = false
		retrieval_started = false
		position = previous_position
		velocity = Vector2.ZERO
	if not reel_held:
		position.x = clampf(position.x, water_bounds.position.x, water_bounds.end.x)
	var surface := water_bounds.position.y
	var minimum_free_depth := surface + MIN_FREE_DEPTH_BELOW_SURFACE
	if position.y < surface:
		position.y = surface
		velocity.y = maxf(velocity.y, 0.0)
	elif not reel_held and previous_position.y >= minimum_free_depth and position.y < minimum_free_depth:
		position.y = minimum_free_depth
		velocity.y = maxf(velocity.y, 0.0)
	elif position.y > water_bounds.end.y:
		position.y = water_bounds.end.y
		velocity.y = minf(velocity.y, 0.0)
	return {"position": position, "velocity": velocity,
		"retrieval_active": retrieval_active, "retrieval_started": retrieval_started,
		"reel_held": reel_held, "surface_reached": reel_held and position.y <= surface}


static func get_bait_profile(bait_id: String) -> Dictionary:
	var fallback_profile: Dictionary = BAIT_PHYSICS_PROFILES["massa"]
	return BAIT_PHYSICS_PROFILES.get(bait_id, fallback_profile)


static func get_horizontal_restore_acceleration(
	origin_x: float,
	current_x: float
) -> float:
	return (origin_x - current_x) * HORIZONTAL_RESTORE_ACCELERATION


static func advance_free_velocity(
	current_velocity: Vector2,
	delta: float,
	depth_input: float,
	profile: Dictionary,
	horizontal_acceleration: float = 0.0
) -> Vector2:
	var control_strength := maxf(depth_input, 0.0)
	var gravity := float(profile.get("gravity", 82.0))
	var drag := float(profile.get("drag", 4.7))
	var maximum_sink_speed := float(profile.get("max_sink_speed", 88.0))
	var drag_factor := exp(-drag * delta)
	return Vector2(
		(current_velocity.x + horizontal_acceleration * delta) * drag_factor,
		clampf(
			(
				current_velocity.y
				+ (gravity + control_strength * CONTROL_ACCELERATION) * delta
			) * drag_factor,
			-MAX_MANUAL_SINK_SPEED_BONUS,
			maximum_sink_speed
				+ control_strength * MAX_MANUAL_SINK_SPEED_BONUS
		)
	)
