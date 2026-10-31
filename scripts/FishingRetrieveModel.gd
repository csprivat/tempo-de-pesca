class_name FishingRetrieveModel
extends RefCounted

## Shared frame-rate-independent shortening step for a free fishing terminal.
## Maps retain path constraints, water geometry, input, and state transitions.

const DEFAULT_RETRIEVE_SPEED: float = 140.0
const COMPLETION_EPSILON: float = 0.001


static func advance_toward(
	current_position: Vector2,
	return_position: Vector2,
	delta: float,
	retrieve_speed: float = DEFAULT_RETRIEVE_SPEED
) -> Dictionary:
	var distance_before := current_position.distance_to(return_position)
	var next_position := current_position.move_toward(
		return_position,
		maxf(retrieve_speed, 0.0) * maxf(delta, 0.0)
	)
	var distance_after := next_position.distance_to(return_position)
	return {
		"position": next_position,
		"distance_before": distance_before,
		"distance_after": distance_after,
		"moved_distance": current_position.distance_to(next_position),
		"complete": distance_after <= COMPLETION_EPSILON,
	}


static func advance_toward_surface(
	current_position: Vector2,
	return_position: Vector2,
	water_surface_y: float,
	delta: float,
	retrieve_speed: float = DEFAULT_RETRIEVE_SPEED
) -> Dictionary:
	var result := advance_toward(
		current_position,
		return_position,
		delta,
		retrieve_speed
	)
	var next_position: Vector2 = result["position"]
	var surface_reached := current_position.y <= water_surface_y
	if surface_reached:
		next_position = current_position
	elif next_position.y <= water_surface_y:
		next_position = _get_surface_crossing(
			current_position,
			next_position,
			water_surface_y
		)
		surface_reached = true
	result["position"] = next_position
	result["distance_after"] = next_position.distance_to(return_position)
	result["moved_distance"] = current_position.distance_to(next_position)
	result["surface_reached"] = surface_reached
	return result


static func _get_surface_crossing(
	previous_position: Vector2,
	next_position: Vector2,
	water_surface_y: float
) -> Vector2:
	var vertical_distance := next_position.y - previous_position.y
	if absf(vertical_distance) <= 0.0001:
		return Vector2(next_position.x, water_surface_y)
	var crossing_ratio := clampf(
		(water_surface_y - previous_position.y) / vertical_distance,
		0.0,
		1.0
	)
	var crossing_position := previous_position.lerp(
		next_position,
		crossing_ratio
	)
	crossing_position.y = water_surface_y
	return crossing_position
