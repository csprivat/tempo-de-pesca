class_name FishPopulationLifecycle
extends RefCounted

## Shared active-population lifecycle. Maps supply fish identity, relevance,
## protection, and spawn geometry; this class owns coverage, weighted extras,
## delayed replenishment, and retirement decisions.

var pending_spawns: Array[Dictionary] = []

func prune(fish_in_scene: Array[FishAI]) -> Array[FishAI]:
	var active: Array[FishAI] = []
	for fish: FishAI in fish_in_scene:
		if is_instance_valid(fish) and not fish.is_queued_for_deletion():
			active.append(fish)
	return active

func retire_irrelevant(
	fish_in_scene: Array[FishAI],
	is_relevant: Callable,
	is_protected: Callable
) -> Array[FishAI]:
	var retained: Array[FishAI] = []
	for fish: FishAI in fish_in_scene:
		if not is_instance_valid(fish) or fish.is_queued_for_deletion():
			continue
		if not bool(is_relevant.call(fish)) and not bool(is_protected.call(fish)):
			fish.queue_free()
			continue
		retained.append(fish)
	return retained

func reconcile(
	fish_in_scene: Array[FishAI],
	target_population: int,
	required_species: Array[String],
	extra_species_weights: Dictionary,
	get_species_id: Callable,
	spawn_stagger: float
) -> void:
	if target_population <= 0:
		return
	var active_count: int = fish_in_scene.size() + pending_spawns.size()
	if active_count >= target_population:
		return
	var present_species: Dictionary = {}
	for fish: FishAI in fish_in_scene:
		if is_instance_valid(fish) and not fish.is_queued_for_deletion():
			present_species[String(get_species_id.call(fish))] = true
	for pending: Dictionary in pending_spawns:
		present_species[String(pending["species_id"])] = true
	var request_index: int = pending_spawns.size()
	for species_id: String in required_species:
		if active_count >= target_population:
			break
		if not present_species.has(species_id):
			_schedule(species_id, {}, request_index, spawn_stagger)
			present_species[species_id] = true
			active_count += 1
			request_index += 1
	while active_count < target_population:
		var species_id := _choose_weighted_species(extra_species_weights, required_species)
		if species_id.is_empty():
			break
		_schedule(species_id, {}, request_index, spawn_stagger)
		active_count += 1
		request_index += 1

func reconcile_channels(
	active_count: int,
	target_population: int,
	channels: Array[Dictionary],
	spawn_stagger: float
) -> void:
	var available_slots := maxi(
		target_population - active_count - pending_spawns.size(),
		0
	)
	var made_request := true
	while available_slots > 0 and made_request:
		made_request = false
		for channel: Dictionary in channels:
			if available_slots <= 0:
				break
			var request_id := String(channel.get("request_id", ""))
			var present_count := int(channel.get("present_count", 0))
			var desired_count := int(channel.get("desired_count", 0))
			var pending_count := count_pending(request_id)
			if present_count + pending_count >= desired_count:
				continue
			var payload: Dictionary = channel.get("payload", {}).duplicate(true)
			payload["request_id"] = request_id
			_schedule(
				String(channel.get("species_id", "")),
				payload,
				pending_spawns.size(),
				spawn_stagger
			)
			available_slots -= 1
			made_request = true

func advance_pending(delta: float, spawn_fish: Callable) -> void:
	var index := 0
	while index < pending_spawns.size():
		var request: Dictionary = pending_spawns[index]
		request["delay"] = maxf(float(request["delay"]) - maxf(delta, 0.0), 0.0)
		if float(request["delay"]) > 0.0:
			index += 1
			continue
		pending_spawns.remove_at(index)
		spawn_fish.call(
			String(request["species_id"]),
			int(request["sequence"]),
			Dictionary(request.get("payload", {})).duplicate(true)
		)

func clear_pending() -> void:
	pending_spawns.clear()

func count_pending(request_id: String) -> int:
	var count := 0
	for request: Dictionary in pending_spawns:
		var payload: Dictionary = request.get("payload", {})
		if String(payload.get("request_id", "")) == request_id:
			count += 1
	return count

func needs_replenishment(
	present_count: int,
	desired_count: int,
	request_id: String
) -> bool:
	return present_count + count_pending(request_id) < desired_count

func trim_pending(request_id: String, maximum_count: int) -> bool:
	var current_count := count_pending(request_id)
	var removed := false
	var index := pending_spawns.size() - 1
	while index >= 0 and current_count > maximum_count:
		var payload: Dictionary = pending_spawns[index].get("payload", {})
		if String(payload.get("request_id", "")) == request_id:
			pending_spawns.remove_at(index)
			current_count -= 1
			removed = true
		index -= 1
	return removed

func _schedule(
	species_id: String,
	payload: Dictionary,
	sequence: int,
	spawn_stagger: float
) -> void:
	pending_spawns.append({
		"species_id": species_id,
		"sequence": sequence,
		"delay": float(sequence) * maxf(spawn_stagger, 0.0),
		"payload": payload.duplicate(true),
	})

func _choose_weighted_species(weights: Dictionary, fallback_species: Array[String]) -> String:
	var total_weight := 0.0
	for species_id: String in weights:
		total_weight += maxf(float(weights[species_id]), 0.0)
	if total_weight <= 0.0:
		return fallback_species[0] if not fallback_species.is_empty() else ""
	var roll := randf() * total_weight
	for species_id: String in weights:
		roll -= maxf(float(weights[species_id]), 0.0)
		if roll <= 0.0:
			return species_id
	return String(weights.keys().back())
