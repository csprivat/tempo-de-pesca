class_name FishBiteCandidateSelector
extends RefCounted

## Owns the single pre-hook fish reservation for one fishing encounter.
## Species bait preferences remain authoritative in fish.json/FishAI.species_data;
## maps provide only their spatial/encounter eligibility and ranking policies.

var _reserved_candidate: FishAI = null


func reserve_best(
	active_fish: Array[FishAI],
	bait_id: String,
	map_allows_candidate: Callable,
	score_candidate: Callable
) -> FishAI:
	var valid_reservation := validate_reservation(active_fish, bait_id)
	if valid_reservation != null:
		return valid_reservation

	var best_candidate: FishAI = null
	var best_score: float = INF
	for fish: FishAI in active_fish:
		if not _is_selectable(fish) or not is_bait_compatible(fish, bait_id):
			continue
		if not bool(map_allows_candidate.call(fish)):
			continue
		var candidate_score := float(score_candidate.call(fish))
		if candidate_score < best_score:
			best_score = candidate_score
			best_candidate = fish
	_reserved_candidate = best_candidate
	return _reserved_candidate


func get_reserved_candidate() -> FishAI:
	if not is_instance_valid(_reserved_candidate):
		_reserved_candidate = null
	return _reserved_candidate


func validate_reservation(active_fish: Array[FishAI], bait_id: String) -> FishAI:
	if not _is_valid_reservation(active_fish, bait_id):
		_reserved_candidate = null
	return _reserved_candidate


func release(expected_candidate: FishAI = null) -> void:
	if expected_candidate != null and _reserved_candidate != expected_candidate:
		return
	_reserved_candidate = null


func is_bait_compatible(fish: FishAI, bait_id: String) -> bool:
	if not is_instance_valid(fish) or bait_id.is_empty():
		return false
	var preferences: Array = fish.species_data.get("bait_preference", [])
	return bait_id in preferences


func _is_valid_reservation(active_fish: Array[FishAI], bait_id: String) -> bool:
	if not is_instance_valid(_reserved_candidate):
		return false
	if _reserved_candidate.is_queued_for_deletion() or _reserved_candidate not in active_fish:
		return false
	if _reserved_candidate.state not in [
		FishAI.State.SWIM,
		FishAI.State.INTERESTED,
		FishAI.State.BITING,
	]:
		return false
	return is_bait_compatible(_reserved_candidate, bait_id)


func _is_selectable(fish: FishAI) -> bool:
	return (
		is_instance_valid(fish)
		and not fish.is_queued_for_deletion()
		and fish.is_swimming()
	)
