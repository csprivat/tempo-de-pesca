class_name ShoreFishingEncounter
extends Node2D

signal catch_committed(catch_context: Dictionary)
signal fish_exhausted(fish: FishAI)

const FISH_SCENE: PackedScene = preload("res://scenes/Fish.tscn")
@export_file("*.json") var population_config_path: String = "res://assets/data/itacimirim_fish_encounters.json"
const CARAPICU_ID: String = "carapicu"
const CORRE_COSTA_ID: String = "corre_costa"
const PAMPO_GALHUDO_ID: String = "pampo_galhudo"
const BAGRE_BANDEIRA_ID: String = "bagre_bandeira"
const WATER_SURFACE_Y: float = 860.0
const PLAYABLE_WATER_BOTTOM_Y: float = 1220.0
const POPULATION_WATER_BOTTOM_Y: float = 1360.0
const WATER_SAFETY_MARGIN: float = 4.0
const DEPTH_BANDS: Dictionary = {
	"corre_costa": Vector2(0.08, 0.32),
	"carapicu": Vector2(0.18, 0.48),
	"pampo_galhudo": Vector2(0.32, 0.68),
	"bagre_bandeira": Vector2(0.58, 0.92),
}
const SOURCE_ASPECT_RATIO: float = 929.0 / 1693.0
const ENTRANCE_PADDING: float = 18.0
const POPULATION_ENTRANCE_STAGGER: float = 0.12
const CATCH_DISPLAY_DURATION: float = 1.0
const BITE_CONTACT_DISTANCE: float = 15.0
const BITE_FRAME_TOLERANCE: float = 1.25
const STORY_TROPHY_BITE_CONTACT_TOLERANCE: float = (
	BITE_CONTACT_DISTANCE + BITE_FRAME_TOLERANCE + WATER_SAFETY_MARGIN
)
const BITE_RETRY_DELAY_MSEC: int = 1500
const READABLE_ALPHA_THRESHOLD: float = 0.05
const READABLE_CONTOUR_SAMPLE_STEP: int = 8
const WATER_EXIT_CLEAR_EPSILON: float = 1.0
const LANDING_VISUAL_DURATION: float = 0.58
const LANDING_VISUAL_WATER_CLEARANCE: float = 12.0
const LANDING_VISUAL_MAX_HORIZONTAL_TRAVEL: float = 36.0

@export var story_act_id: String = "act_2"
@export var story_species_id: String = "bagre_bandeira"
@export var story_prerequisite_species: Array[String] = ["carapicu", "corre_costa", "pampo_galhudo"]
@export var story_metadata_key: String = "act_2_story_trophy"
# Optional map presentation for existing species; never mutates the registry.
@export var presentation_overrides: Dictionary = {}
@export var playable_water_bottom_y: float = PLAYABLE_WATER_BOTTOM_Y
@export var population_water_bottom_y: float = POPULATION_WATER_BOTTOM_Y
@export var population_horizontal_bounds := Vector2(1000.0, 2840.0)
@export var expand_population_domain: bool = false
## Itacimirim: Arthur's 255.94 px standing pose corresponds to 118 cm.
@export var centimeters_per_world_pixel: float = 118.0 / 255.94
var capture_progression: Callable = Callable()

@export var fishing_path: NodePath
@export var hook_prompt_path: NodePath
@export var fight_hud_path: NodePath
@export var catch_label_path: NodePath

@onready var fishing: Node = get_node(fishing_path)
@onready var hook_prompt: Label = get_node(hook_prompt_path)
@onready var fight_hud: FishingFightHUD = get_node(fight_hud_path)
@onready var catch_label: Label = get_node(catch_label_path)
@onready var fishable_water_domain: Polygon2D = $"../FishableWaterDomain"

var fish_in_scene: Array[FishAI] = []
var population_lifecycle := FishPopulationLifecycle.new()
var bite_candidate_selector := FishBiteCandidateSelector.new()
var selected_fish: FishAI = null
var hook_elapsed: float = 0.0
var line_tension: float = 0.0
var fish_stamina: float = 0.0
var fish_fight_strength: float = 1.0
var fish_max_stamina: float = 0.0
var fight_initial_capture_distance: float = 0.0
var resistance_state: int = FishingFightRules.ResistanceState.OPPORTUNITY
var resistance_elapsed: float = 0.0
var fight_behavior: Dictionary = {}
var continuous_no_reel_time: float = 0.0
var fight_motion_velocity := Vector2.ZERO
var fight_visual_elapsed: float = 0.0
var fight_state_visual_multiplier: float = FishingFightMotionModel.OPPORTUNITY_VISUAL_MULTIPLIER
var catch_elapsed: float = 0.0
var last_catch: Dictionary = {}
var entry_sides_seen: Dictionary = {"left": false, "right": false}
var entry_sides_seen_by_species: Dictionary = {}
var population_configs: Dictionary = {}
var population_species_order: Array[String] = []
var _next_replacement_from_left_by_species: Dictionary = {}
var _has_spawned_species: Dictionary = {}
var _population_update_elapsed: float = 0.0
var _visible_body_rects_source: Dictionary = {}
var _visible_body_columns_source: Dictionary = {}
var _bite_approach_target: Node2D
var last_bite_diagnostic: Dictionary = {}
var _catch_transition_claimed: bool = false
var _exhausted_landing_target := Vector2.ZERO
var _has_exhausted_landing_target: bool = false
var _landing_visual_active: bool = false
var _landing_visual_elapsed: float = 0.0
var _landing_visual_start := Vector2.ZERO
var _landing_visual_target := Vector2.ZERO
# Kept as diagnostics for the focused headless smoke; never logged at runtime.
var exhaustion_transition_count: int = 0
var water_side_target_resolution_count: int = 0
var _landing_original_z_index: int = 0
var _landing_original_z_as_relative: bool = true
var last_capture_eligibility_distance: float = INF
var landing_visual_crossed_water_surface: bool = false
var landing_visual_crossing_elapsed: float = -1.0
var landing_visual_completed_elapsed: float = 0.0
var catch_transaction_count: int = 0
var _pending_catch_context: Dictionary = {}
var _catch_save_succeeded: bool = false

func is_story_trophy_armed() -> bool:
	if story_act_id in GameState.completed_act_ids:
		return false
	for species_id: String in story_prerequisite_species:
		var discovery: Variant = GameState.caught_fish.get(species_id, {})
		if not (discovery is Dictionary and int(discovery.get("count", 0)) > 0):
			return false
	return true

var capture_card: CaptureCard

func _ready() -> void:
	capture_card = CaptureCard.new()
	catch_label.get_parent().add_child(capture_card)
	process_physics_priority = 100
	_bite_approach_target = Node2D.new()
	_bite_approach_target.name = "BiteApproachTarget"
	add_child(_bite_approach_target)
	_load_population_configs()
	call_deferred("_initialize_population")

func _physics_process(delta: float) -> void:
	if (
		selected_fish != null
		and is_instance_valid(selected_fish)
		and selected_fish.state == FishAI.State.INTERESTED
	):
		_update_selected_bite_approach()
	for fish: FishAI in fish_in_scene:
		if _landing_visual_active and fish == selected_fish:
			continue
		_contain_fish(fish)
	# The hooked exhausted fish owns its retrieval path. Population maintenance
	# must not traverse or reconcile it while that path is active.
	if _has_exhausted_landing_target or _landing_visual_active:
		return
	_process_population_lifecycle(delta)

func _initialize_population() -> void:
	_reconcile_population()
	population_lifecycle.advance_pending(0.0, _spawn_population_request)

func _load_population_configs() -> void:
	var file := FileAccess.open(population_config_path, FileAccess.READ)
	assert(file != null, "Shore fish population configuration is unavailable")
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	assert(parsed is Dictionary and parsed.get("species", []) is Array)
	for raw_config: Variant in parsed["species"]:
		assert(raw_config is Dictionary)
		var config: Dictionary = raw_config
		var species_id: String = config.get("id", "")
		assert(not species_id.is_empty() and not population_configs.has(species_id))
		population_configs[species_id] = config
		population_species_order.append(species_id)
		entry_sides_seen_by_species[species_id] = {"left": false, "right": false}
		_next_replacement_from_left_by_species[species_id] = false
		_has_spawned_species[species_id] = false
	assert(population_configs.has(story_species_id))
	for required_id: String in story_prerequisite_species:
		assert(population_configs.has(required_id))

func _reconcile_population() -> void:
	var valid := population_lifecycle.prune(fish_in_scene)
	for fish: FishAI in valid:
		if (
			is_story_trophy_armed()
			and String(fish.get_meta("population_species_id", "")) == story_species_id
			and not bool(fish.get_meta(story_metadata_key, false))
			and fish != selected_fish
		):
			fish.queue_free()
	valid = population_lifecycle.prune(valid)
	fish_in_scene = valid
	population_lifecycle.reconcile(
		fish_in_scene,
		_get_population_target(),
		population_species_order,
		_get_population_extra_weights(),
		_get_population_species_id,
		POPULATION_ENTRANCE_STAGGER
	)

func _process_population_lifecycle(delta: float) -> void:
	fish_in_scene = population_lifecycle.retire_irrelevant(
		fish_in_scene,
		_is_population_fish_relevant,
		_is_population_fish_protected
	)
	population_lifecycle.advance_pending(delta, _spawn_population_request)
	_population_update_elapsed += delta
	if _population_update_elapsed < 0.25:
		return
	_population_update_elapsed = 0.0
	_reconcile_population()

func _get_population_target() -> int:
	var target := 0
	for species_id: String in population_species_order:
		target += int(population_configs[species_id].get("population_size", 1))
	return target

func _get_population_extra_weights() -> Dictionary:
	var weights: Dictionary = {}
	for species_id: String in population_species_order:
		# Existing 3/2/1/1 content becomes coverage plus its surplus weight.
		weights[species_id] = maxi(
			int(population_configs[species_id].get("population_size", 1)) - 1,
			0
		)
	return weights

func _get_population_species_id(fish: FishAI) -> String:
	return String(fish.get_meta("population_species_id", ""))

func _spawn_population_request(
	species_id: String,
	sequence: int,
	_payload: Dictionary
) -> void:
	_spawn_fish(
		species_id,
		sequence,
		_initial_entrance_from_left(species_id, sequence)
	)

func _get_population_relevance_rect() -> Rect2:
	var viewport_rect: Rect2 = fishing.get_settled_fishing_viewport_rect()
	var water_rect := get_population_water_rect()
	var expansion: float = viewport_rect.size.x * 0.35
	var left := maxf(water_rect.position.x, viewport_rect.position.x - expansion)
	var right := minf(water_rect.end.x, viewport_rect.end.x + expansion)
	return Rect2(Vector2(left, water_rect.position.y), Vector2(right - left, water_rect.size.y))

func _is_population_fish_relevant(fish: FishAI) -> bool:
	var relevance := _get_population_relevance_rect()
	return relevance.has_point(fish.global_position)

func _is_population_fish_protected(fish: FishAI) -> bool:
	return fish.state == FishAI.State.ENTERING or fish == selected_fish or fish.is_population_interaction_protected()

func _spawn_fish(species_id: String, slot: int, from_left: bool) -> void:
	var config: Dictionary = population_configs[species_id]
	if bool(config.get("stable_species_slots", false)):
		slot = _resolve_available_species_slot(
			species_id,
			int(config.get("population_size", 1)),
			slot
		)
	var fish_data: Node = get_node("/root/FishData")
	var species: Dictionary = fish_data.get_species(species_id).duplicate(true)
	species.merge(presentation_overrides.get(species_id, {}), true)
	if config.has("additional_baits"):
		species.bait_preference = species.bait_preference + config.additional_baits
	# Local encounter difficulty never depends on the player's equipment and
	# never changes the global species used by other maps.
	var is_story_trophy := species_id == story_species_id and is_story_trophy_armed()
	var fight_overrides: Dictionary = config.get("fight_overrides", {}).duplicate(true)
	if is_story_trophy:
		fight_overrides.merge(config.get("trophy_fight_overrides", {}), true)
	for key: String in ["fight_strength", "fight_stamina"]:
		if fight_overrides.has(key):
			species[key] = maxi(int(fight_overrides[key]), 1)
	assert(not species.is_empty(), "Shore fish species data is unavailable: %s" % species_id)
	var fish := FISH_SCENE.instantiate() as FishAI
	if fish == null:
		push_error("Shore fish scene is invalid")
		return
	var initialized := fish.set_species(species)
	if not initialized:
		fish.free()
		push_error("Shore fish presentation failed: %s" % species_id)
		return
	if is_story_trophy:
		var trophy_configured := fish.force_size_class(FishAI.SizeClass.TROPHY)
		if not trophy_configured:
			fish.free()
			push_error("Shore story trophy could not be configured")
			return
		fish.set_meta(story_metadata_key, true)
	elif config.get("size_class_by_slot", []) is Array:
		var size_classes: Array = config.get("size_class_by_slot", [])
		if not size_classes.is_empty():
			var configured_size_class := _fish_size_class_from_name(
				String(size_classes[posmod(slot, size_classes.size())])
			)
			assert(configured_size_class >= 0, "Unknown configured fish size class")
			var size_configured := fish.force_size_class(configured_size_class)
			assert(size_configured, "Configured fish size class could not be applied")
	var visual_range := _array_to_vector2(config["visual_length_range"])
	var speed_range := _array_to_vector2(config["swim_speed_range"])
	var visual_length := lerpf(
		visual_range.x, visual_range.y, fish.normalized_size_ratio
	)
	fish.set_meta("population_species_id", species_id)
	fish.set_meta("population_slot", slot)
	fish.set_meta("visual_length", visual_length)
	fish.set_meta("entry_from_left", from_left)
	fish.configure_visual_length(visual_length, centimeters_per_world_pixel)
	fish.speed = randf_range(speed_range.x, speed_range.y)
	var home_x_offsets: Array = config["home_x_offsets"]
	var home_y_offsets: Array = config["home_y_offsets"]
	var home_index := posmod(slot, home_x_offsets.size())
	var envelope := get_population_water_rect()
	var safe_x := _get_safe_root_x_range(fish)
	var home_x := clampf(
		envelope.get_center().x + float(home_x_offsets[home_index]),
		safe_x.x,
		safe_x.y
	)
	var reference_y_band := _get_species_root_y_band_at_x(species_id, fish, home_x)
	var center := Vector2(envelope.get_center().x, (reference_y_band.x + reference_y_band.y) * 0.5)
	var home := Vector2(
		home_x,
		clampf(
			center.y + float(home_y_offsets[home_index]),
			reference_y_band.x,
			reference_y_band.y
		)
	)
	var roam_radius := _array_to_vector2(config["roam_radius"])
	fish.configure_encounter(
		"itacimirim_%s" % species_id,
		center,
		home - center,
		roam_radius,
		0.0
	)
	fish.configure_swim_target_constraint(
		_project_population_swim_target.bind(fish, reference_y_band)
	)
	var entrance_bounds := _get_population_entrance_bounds(envelope)
	fish.configure_entrance(
		home,
		envelope.position.x,
		envelope.end.x,
		reference_y_band.x,
		reference_y_band.y,
		entrance_bounds.x,
		entrance_bounds.y,
		from_left,
		0.0,
		ENTRANCE_PADDING
	)
	fish_in_scene.append(fish)
	fish.entrance_safe_root_bounds = safe_x
	add_child(fish)
	fish.sprite.speed_scale = 1.0
	entry_sides_seen["left" if from_left else "right"] = true
	var species_sides: Dictionary = entry_sides_seen_by_species[species_id]
	species_sides["left" if from_left else "right"] = true
	entry_sides_seen_by_species[species_id] = species_sides
	_has_spawned_species[species_id] = true

func _get_population_entrance_bounds(envelope: Rect2) -> Vector2:
	var bounds := Vector2(envelope.position.x, envelope.end.x)
	# The fish domain is narrower than the camera's view at either map edge.
	# Use the whole camera travel range so later camera motion cannot reveal
	# a freshly created fish waiting just outside the logical fishing domain.
	var view_camera := fishing.get_parent().get_node_or_null("CameraRig/Camera2D") as Camera2D
	if view_camera != null:
		bounds.x = minf(bounds.x, float(view_camera.limit_left))
		bounds.y = maxf(bounds.y, float(view_camera.limit_right))
		if view_camera.is_current():
			var half_width := get_viewport_rect().size.x / view_camera.zoom.x * 0.5
			var center_x := view_camera.get_screen_center_position().x
			bounds.x = minf(bounds.x, center_x - half_width)
			bounds.y = maxf(bounds.y, center_x + half_width)
	return bounds

func _resolve_available_species_slot(
		species_id: String,
		population_size: int,
		fallback_slot: int
) -> int:
	var occupied: Dictionary = {}
	for active_fish: FishAI in fish_in_scene:
		if (
			is_instance_valid(active_fish)
			and not active_fish.is_queued_for_deletion()
			and String(active_fish.get_meta("population_species_id", "")) == species_id
		):
			occupied[int(active_fish.get_meta("population_slot", -1))] = true
	for candidate in range(maxi(population_size, 1)):
		if not occupied.has(candidate):
			return candidate
	return posmod(fallback_slot, maxi(population_size, 1))

func _fish_size_class_from_name(size_name: String) -> int:
	match size_name.to_lower():
		"small":
			return FishAI.SizeClass.SMALL
		"medium":
			return FishAI.SizeClass.MEDIUM
		"large":
			return FishAI.SizeClass.LARGE
		"trophy":
			return FishAI.SizeClass.TROPHY
	return -1

func _initial_entrance_from_left(species_id: String, slot: int) -> bool:
	if not bool(_has_spawned_species.get(species_id, false)):
		return slot != 1
	var result: bool = bool(_next_replacement_from_left_by_species[species_id])
	_next_replacement_from_left_by_species[species_id] = not result
	return result

func _refresh_population_area() -> void:
	if fishing == null or not is_instance_valid(fishing):
		return
	for fish: FishAI in fish_in_scene:
		if not is_instance_valid(fish) or fish.is_queued_for_deletion():
			continue
		if not fish.is_population_interaction_protected():
			var species_id: String = fish.get_meta("population_species_id", "")
			var water_rect := get_species_water_rect(species_id, fish)
			var center := water_rect.get_center()
			fish.swim_min_x = water_rect.position.x
			fish.swim_max_x = water_rect.end.x
			fish.swim_min_y = water_rect.position.y
			fish.swim_max_y = water_rect.end.y
			fish.update_encounter_center(center)

func get_population_water_rect() -> Rect2:
	var bounds := fishable_water_domain.polygon
	var horizontal := population_horizontal_bounds if expand_population_domain else Vector2(bounds[0].x, bounds[9].x)
	return Rect2(
		Vector2(horizontal.x, WATER_SURFACE_Y),
		Vector2(
			horizontal.y - horizontal.x,
			population_water_bottom_y - WATER_SURFACE_Y
		)
	)

func get_species_water_rect(species_id: String, fish: FishAI = null) -> Rect2:
	var envelope := get_population_water_rect()
	if fish == null:
		return envelope
	var root_y_band := _get_species_root_y_band_at_x(
		species_id,
		fish,
		fish.global_position.x
	)
	return Rect2(
		Vector2(envelope.position.x, root_y_band.x),
		Vector2(envelope.size.x, root_y_band.y - root_y_band.x)
	)

func _get_species_root_y_band_at_x(
		species_id: String,
		fish: FishAI,
		root_x: float
) -> Vector2:
	var safe_y := _get_population_safe_root_y_range_at_x(fish, root_x)
	assert(safe_y.y >= safe_y.x, "Fish has no legal vertical habitat at x=%.2f" % root_x)
	var band: Vector2 = _array_to_vector2(population_configs[species_id]["depth_band"]) if population_configs[species_id].has("depth_band") else DEPTH_BANDS.get(species_id, Vector2(0.18, 0.48))
	return Vector2(
		lerpf(safe_y.x, safe_y.y, band.x),
		lerpf(safe_y.x, safe_y.y, band.y)
	)

func _project_population_swim_target(
		candidate: Vector2,
		fish: FishAI,
		reference_y_band: Vector2
) -> Vector2:
	var safe_x := _get_safe_root_x_range(fish)
	candidate.x = clampf(candidate.x, safe_x.x, safe_x.y)
	var target_y_band := _get_species_root_y_band_at_x(
		String(fish.get_meta("population_species_id", "")),
		fish,
		candidate.x
	)
	var normalized_depth := 0.5
	if reference_y_band.y > reference_y_band.x:
		normalized_depth = clampf(
			inverse_lerp(reference_y_band.x, reference_y_band.y, candidate.y),
			0.0,
			1.0
		)
	candidate.y = lerpf(target_y_band.x, target_y_band.y, normalized_depth)
	return candidate

func _get_safe_root_y_range(fish: FishAI) -> Vector2:
	return _get_safe_root_y_range_at_x(fish, fish.global_position.x)

func _get_population_safe_root_y_range_at_x(fish: FishAI, root_x: float) -> Vector2:
	return _get_safe_root_y_range_at_x(fish, root_x, population_water_bottom_y)

func _get_safe_root_y_range_at_x(
		fish: FishAI,
		root_x: float,
		water_bottom_y: float = NAN
) -> Vector2:
	if is_nan(water_bottom_y):
		water_bottom_y = playable_water_bottom_y
	_get_visible_body_rect_source(fish)
	var scale := fish.sprite.global_scale.abs()
	var species_id := String(fish.get_meta("population_species_id", fish.species_data.get("id", "")))
	var columns: Dictionary = _visible_body_columns_source[species_id]
	var minimum_root_y_without_margin := -INF
	var maximum_root_y_without_margin := INF
	for local_x_value: Variant in columns:
		var local_x := float(local_x_value)
		if fish.sprite.flip_h:
			local_x = -local_x
		var vertical: Vector2 = columns[local_x_value]
		var world_x := root_x + local_x * scale.x
		minimum_root_y_without_margin = maxf(
			minimum_root_y_without_margin,
			_shoreline_y_at(world_x)
				- vertical.x * scale.y
		)
		maximum_root_y_without_margin = minf(
			maximum_root_y_without_margin,
			water_bottom_y
				- vertical.y * scale.y
		)
	var available_clearance := (
		maximum_root_y_without_margin - minimum_root_y_without_margin
	)
	if available_clearance < 0.0:
		return Vector2(
			minimum_root_y_without_margin,
			maximum_root_y_without_margin
		)
	# Preserve the authored safety padding wherever the corridor permits it.
	# A legitimate large fish may leave less than twice that padding while its
	# readable pixels still fit; split the available clearance evenly instead
	# of turning that valid world-space interval inside out.
	var effective_margin := minf(
		WATER_SAFETY_MARGIN,
		available_clearance * 0.5
	)
	return Vector2(
		minimum_root_y_without_margin + effective_margin,
		maximum_root_y_without_margin - effective_margin
	)

func _get_fish_body_textures(fish: FishAI) -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	var frames := fish.sprite.sprite_frames
	for animation in frames.get_animation_names():
		for frame_index in range(frames.get_frame_count(animation)):
			textures.append(frames.get_frame_texture(animation, frame_index))
	return textures

func _get_visible_body_rect_source(fish: FishAI) -> Rect2:
	var species_id := String(fish.get_meta("population_species_id", fish.species_data.get("id", "")))
	if _visible_body_rects_source.has(species_id):
		return _visible_body_rects_source[species_id]
	var combined := Rect2()
	var has_bounds := false
	for texture in _get_fish_body_textures(fish):
		assert(texture != null)
		var image := texture.get_image()
		assert(image != null)
		var used := _get_readable_alpha_rect(image)
		assert(used.has_area())
		var local_rect := Rect2(
			Vector2(used.position) - Vector2(texture.get_size()) * 0.5,
			Vector2(used.size)
		)
		combined = combined.merge(local_rect) if has_bounds else local_rect
		has_bounds = true
	assert(has_bounds)
	_visible_body_rects_source[species_id] = combined
	_visible_body_columns_source[species_id] = _build_visible_body_columns_source(fish)
	return combined

func _build_visible_body_columns_source(fish: FishAI) -> Dictionary:
	var columns: Dictionary = {}
	for texture in _get_fish_body_textures(fish):
		var image := texture.get_image()
		var used := image.get_used_rect()
		var center_x := float(texture.get_width()) * 0.5
		var center_y := float(texture.get_height()) * 0.5
		for x in range(
			used.position.x,
			used.end.x,
			READABLE_CONTOUR_SAMPLE_STEP
		):
			var column_min := INF
			var column_max := -INF
			for y in range(used.position.y, used.end.y):
				if image.get_pixel(x, y).a >= READABLE_ALPHA_THRESHOLD:
					column_min = minf(column_min, float(y) - center_y)
					column_max = maxf(column_max, float(y + 1) - center_y)
			if column_max >= column_min:
				var local_x := float(x) - center_x
				if columns.has(local_x):
					var existing: Vector2 = columns[local_x]
					columns[local_x] = Vector2(
						minf(existing.x, column_min),
						maxf(existing.y, column_max)
					)
				else:
					columns[local_x] = Vector2(column_min, column_max)
	assert(not columns.is_empty())
	return columns

func _get_readable_alpha_rect(image: Image) -> Rect2i:
	var nonzero := image.get_used_rect()
	var minimum := nonzero.end
	var maximum := nonzero.position - Vector2i.ONE
	for y in range(nonzero.position.y, nonzero.end.y):
		for x in range(nonzero.position.x, nonzero.end.x):
			if image.get_pixel(x, y).a >= READABLE_ALPHA_THRESHOLD:
				minimum.x = mini(minimum.x, x)
				minimum.y = mini(minimum.y, y)
				maximum.x = maxi(maximum.x, x)
				maximum.y = maxi(maximum.y, y)
	assert(maximum.x >= minimum.x and maximum.y >= minimum.y)
	return Rect2i(minimum, maximum - minimum + Vector2i.ONE)

func _get_safe_root_x_range(fish: FishAI) -> Vector2:
	var rect := _get_visible_body_rect_source(fish)
	var scale_x := absf(fish.sprite.global_scale.x)
	var left_extent := (-rect.position.x if not fish.sprite.flip_h else rect.end.x) * scale_x
	var right_extent := (rect.end.x if not fish.sprite.flip_h else -rect.position.x) * scale_x
	return Vector2(population_horizontal_bounds.x + left_extent + WATER_SAFETY_MARGIN, population_horizontal_bounds.y - right_extent - WATER_SAFETY_MARGIN)

func _shoreline_y_at(world_x: float) -> float:
	var profile := fishable_water_domain.polygon
	for index in range(0, 9):
		var a := profile[index]
		var b := profile[index + 1]
		if world_x >= a.x and world_x <= b.x:
			return lerpf(a.y, b.y, inverse_lerp(a.x, b.x, world_x))
	return profile[0].y if world_x < profile[0].x else profile[9].y

func _contain_fish(fish: FishAI) -> void:
	if fish == null or not is_instance_valid(fish) or fish.is_queued_for_deletion():
		return
	# Entrance starts outside the water domain. Clamping it to the interior
	# teleports the fish into view before it can swim across the boundary.
	if fish.state == FishAI.State.ENTERING:
		return
	var safe_x := _get_safe_root_x_range(fish)
	fish.global_position.x = clampf(fish.global_position.x, safe_x.x, safe_x.y)
	var safe_y := (
		_get_safe_root_y_range(fish)
		if fish.state == FishAI.State.HOOKED
		else _get_population_safe_root_y_range_at_x(fish, fish.global_position.x)
	)
	if fish.state == FishAI.State.HOOKED and safe_y.y < safe_y.x:
		fish.global_position.x = _find_nearest_root_x_with_vertical_clearance(
			fish,
			fish.global_position.x,
			safe_x
		)
		safe_y = _get_safe_root_y_range_at_x(fish, fish.global_position.x)
	if safe_y.y >= safe_y.x:
		fish.global_position.y = clampf(fish.global_position.y, safe_y.x, safe_y.y)

func _constrain_fish_root_position(fish: FishAI, candidate: Vector2) -> Vector2:
	var safe_x := _get_safe_root_x_range(fish)
	candidate.x = clampf(candidate.x, safe_x.x, safe_x.y)
	var safe_y := _get_safe_root_y_range_at_x(fish, candidate.x)
	if safe_y.y < safe_y.x:
		candidate.x = _find_nearest_root_x_with_vertical_clearance(
			fish,
			candidate.x,
			safe_x
		)
		safe_y = _get_safe_root_y_range_at_x(fish, candidate.x)
	assert(
		safe_y.y >= safe_y.x,
		"Readable fish body has no valid shoreline-domain range: %s x=%.2f range=%s"
		% [String(fish.get_meta("population_species_id", "")), candidate.x, safe_y]
	)
	candidate.y = clampf(candidate.y, safe_y.x, safe_y.y)
	return candidate

func _find_nearest_root_x_with_vertical_clearance(
		fish: FishAI,
		requested_x: float,
		safe_x: Vector2
) -> float:
	var maximum_offset := ceili(maxf(
		requested_x - safe_x.x,
		safe_x.y - requested_x
	))
	for offset: int in range(1, maximum_offset + 1):
		var left_x := requested_x - float(offset)
		if left_x >= safe_x.x:
			var left_range := _get_safe_root_y_range_at_x(fish, left_x)
			if left_range.x <= left_range.y:
				return left_x
		var right_x := requested_x + float(offset)
		if right_x <= safe_x.y:
			var right_range := _get_safe_root_y_range_at_x(fish, right_x)
			if right_range.x <= right_range.y:
				return right_x
	# The horizontal safe range is derived from the same readable contour. If
	# no X can contain it vertically, the authored water domain is impossible.
	assert(false, "Readable fish body has no vertical corridor in its safe X domain")
	return requested_x

func _array_to_vector2(value: Variant) -> Vector2:
	assert(value is Array and value.size() == 2)
	return Vector2(float(value[0]), float(value[1]))

func process_wait(_delta: float, bait_id: String) -> bool:
	if (
		selected_fish != null
		and is_instance_valid(selected_fish)
		and selected_fish.state in [FishAI.State.INTERESTED, FishAI.State.SWIM]
		and not _is_shore_bite_candidate_allowed(selected_fish)
	):
		selected_fish.preserve_after_encounter()
		bite_candidate_selector.release(selected_fish)
		selected_fish = null
	if selected_fish != null and is_instance_valid(selected_fish):
		if selected_fish.is_biting():
			var mouth_distance := selected_fish.get_mouth_anchor_global_position().distance_to(
				get_bite_hook_contact_global_position()
			)
			if mouth_distance <= _get_bite_contact_tolerance(selected_fish):
				return true
			_cancel_unreachable_bite(selected_fish)
			return false
		if selected_fish.state in [FishAI.State.INTERESTED, FishAI.State.SWIM]:
			if selected_fish.state == FishAI.State.INTERESTED:
				_update_selected_bite_approach()
			return false
		bite_candidate_selector.release(selected_fish)
		selected_fish = null
	selected_fish = bite_candidate_selector.reserve_best(
		fish_in_scene,
		bait_id,
		_is_shore_bite_candidate_allowed,
		_score_shore_bite_candidate
	)
	if selected_fish != null:
		if not _update_selected_bite_approach():
			_cancel_unreachable_bite(selected_fish)
			return false
		selected_fish.become_interested(_bite_approach_target)
	return false

func _is_shore_bite_candidate_allowed(fish: FishAI) -> bool:
	if Time.get_ticks_msec() < int(fish.get_meta("bite_retry_after_msec", 0)):
		return false
	var species_id: String = fish.get_meta("population_species_id", "")
	var config: Dictionary = population_configs.get(species_id, {})
	var detection_range: float = float(config.get("detection_range", 0.0))
	return fish.global_position.distance_to(fishing.lure_anchor.global_position) <= detection_range

func _score_shore_bite_candidate(fish: FishAI) -> float:
	return fish.global_position.distance_to(fishing.lure_anchor.global_position)

func _get_bite_contact_tolerance(fish: FishAI) -> float:
	if bool(fish.get_meta(story_metadata_key, false)):
		# R2.4 can consume the shoreline safety padding to keep this approved
		# large body readable. Allow that same bounded padding at bite contact;
		# the ordinary-species arrival radius remains unchanged.
		return STORY_TROPHY_BITE_CONTACT_TOLERANCE
	return BITE_CONTACT_DISTANCE + BITE_FRAME_TOLERANCE

func _update_selected_bite_approach() -> bool:
	if (
		selected_fish == null
		or not is_instance_valid(selected_fish)
		or not selected_fish.has_authoritative_mouth_anchor()
	):
		return false
	var hook_position := get_bite_hook_contact_global_position()
	selected_fish.set_interest_contact(hook_position)
	var before := selected_fish.global_position
	if selected_fish.state != FishAI.State.INTERESTED:
		selected_fish.set_facing_left(hook_position.x < before.x)
	var mouth_before := selected_fish.get_mouth_anchor_global_position()
	var mouth_offset := mouth_before - before
	var requested_root := hook_position - mouth_offset
	var constrained_root := _constrain_fish_root_position(selected_fish, requested_root)
	var reachable_distance := (constrained_root + mouth_offset).distance_to(hook_position)
	last_bite_diagnostic = {
		"species": String(selected_fish.get_meta("population_species_id", "")),
		"fish_before": before,
		"mouth_before": mouth_before,
		"hook": hook_position,
		"requested_root": requested_root,
		"constrained_root": constrained_root,
		"mouth_distance_before": mouth_before.distance_to(hook_position),
		"reachable_mouth_distance": reachable_distance,
		"visible_body_rect_source": _get_visible_body_rect_source(selected_fish),
		"safe_root_y": _get_safe_root_y_range_at_x(
			selected_fish, constrained_root.x
		),
	}
	if reachable_distance > _get_bite_contact_tolerance(selected_fish):
		return false
	var approach_direction := before.direction_to(constrained_root)
	_bite_approach_target.global_position = (
		constrained_root
		+ Vector2(
			signf(approach_direction.x)
				* (BITE_CONTACT_DISTANCE - BITE_FRAME_TOLERANCE),
			0.0
		)
	)
	return true

func _cancel_unreachable_bite(fish: FishAI) -> void:
	fish.set_meta("bite_retry_after_msec", Time.get_ticks_msec() + BITE_RETRY_DELAY_MSEC)
	fish.preserve_after_encounter()
	if selected_fish == fish:
		bite_candidate_selector.release(fish)
		selected_fish = null

func get_bite_hook_contact_global_position() -> Vector2:
	var equipment := fishing.equipment_rig as ArthurAct2EquipmentRig
	assert(equipment != null)
	return equipment.get_bait_contact_global_position()

func begin_hook() -> void:
	assert(selected_fish != null and is_instance_valid(selected_fish))
	selected_fish.get_hooked()
	bite_candidate_selector.release(selected_fish)
	hook_elapsed = 0.0
	hook_prompt.text = "FISGUE!"
	hook_prompt.visible = true

func process_hook(delta: float) -> StringName:
	hook_elapsed += delta
	var result := FishingHookRules.resolve(
		hook_elapsed, float(selected_fish.species_data.get("bite_window_ms", 0)),
		float(fishing.game_state.get_hook_window_ms()), FishingHookRules.hook_just_pressed()
	)
	if result != &"waiting":
		hook_prompt.visible = false
	if result == &"miss":
		release_selected_fish()
	return result

func begin_fight() -> void:
	assert(selected_fish != null and is_instance_valid(selected_fish))
	fight_behavior = FishingFightRules.new_behavior(-1, String(selected_fish.species_data.get("id", "")))
	line_tension = 0.0
	var profile := selected_fish.get_fight_profile()
	fish_fight_strength = float(profile.strength)
	fish_max_stamina = float(profile.maximum_stamina)
	fish_stamina = fish_max_stamina
	FishingFightRules.configure_burst_recovery(fight_behavior, fish_fight_strength, fish_max_stamina)
	fight_behavior.recovery_rate = FishingFightRules.recovery_rate(selected_fish.size_class, String(selected_fish.species_data.get("rarity", "common")), float(profile.size_ratio))
	fight_behavior.recovery_remaining = fish_max_stamina * FishingFightRules.RECOVERY_BUDGET_RATIO
	resistance_state = FishingFightRules.ResistanceState.OPPORTUNITY
	resistance_elapsed = 0.0
	continuous_no_reel_time = 0.0
	fight_motion_velocity = Vector2.ZERO
	fight_visual_elapsed = 0.0
	fight_state_visual_multiplier = FishingFightMotionModel.OPPORTUNITY_VISUAL_MULTIPLIER
	_catch_transition_claimed = false
	_has_exhausted_landing_target = false
	_landing_visual_active = false
	_landing_visual_elapsed = 0.0
	landing_visual_crossed_water_surface = false
	landing_visual_crossing_elapsed = -1.0
	landing_visual_completed_elapsed = 0.0
	last_capture_eligibility_distance = INF
	exhaustion_transition_count = 0
	water_side_target_resolution_count = 0
	fight_initial_capture_distance = maxf(
		_get_capture_distance() - FishingFightRules.CAPTURE_DISTANCE,
		FishingFightRules.STAMINA_EXHAUSTION_EPSILON
	)
	fight_hud.configure_fight(
		float(fishing.game_state.get_line_strength()),
		fish_max_stamina,
		line_tension,
		fish_stamina
	)
	fight_hud.update_resistance(line_tension, fish_stamina, false)
	fight_hud.show_fight()

func process_fight(delta: float) -> StringName:
	if selected_fish == null or not is_instance_valid(selected_fish):
		return &"escaped"
	var is_reeling := Input.is_action_pressed(&"recolher")
	var result := FishingFightRules.advance(
		delta,
		is_reeling,
		fish_fight_strength,
		float(fishing.game_state.get_line_strength()),
		resistance_state,
		resistance_elapsed,
		line_tension,
		fish_stamina,
		fish_max_stamina,
		continuous_no_reel_time,
		fight_behavior
	)
	resistance_state = int(result["resistance_state"])
	resistance_elapsed = float(result["resistance_elapsed"])
	line_tension = float(result["line_tension"])
	fish_stamina = float(result["fish_stamina"])
	continuous_no_reel_time = float(result["continuous_no_reel_time"])
	var exhausted := bool(result["exhausted"])
	selected_fish.set_fight_intensity(float(fight_behavior.get("intensity", 1.0)), exhausted)
	if exhausted:
		_enter_exhausted_retrieval()
	# Match the shared cycle: a broken line ends the fight before movement;
	# an already eligible catch wins over the no-reel timeout on this frame.
	if bool(result["line_broken"]):
		release_selected_fish()
		return &"line_broken"
	var capture_ready := FishingFightRules.is_capture_ready(exhausted, _get_capture_distance())
	if bool(result["escaped"]) and not capture_ready:
		release_selected_fish()
		return &"escaped"
	if capture_ready:
		fight_hud.update_resistance(line_tension, 0.0, true)
		return &"fighting"
	_move_hooked_fish(delta, is_reeling, exhausted)
	fight_hud.update_resistance(
		line_tension,
		fish_stamina,
		exhausted
	)
	return &"fighting"

func _move_hooked_fish(delta: float, is_reeling: bool, exhausted: bool) -> void:
	var movement_target: Vector2 = fishing.get_line_origin().global_position
	if exhausted and is_reeling:
		movement_target = _exhausted_landing_target
	var step := FishingFightMotionModel.advance(
		delta, is_reeling, fish_fight_strength,
		fish_max_stamina, float(fishing.game_state.get_line_strength()),
		movement_target, selected_fish.global_position,
		fish_stamina, line_tension, exhausted, resistance_state, fight_visual_elapsed,
		fight_state_visual_multiplier, fight_motion_velocity,
		fishing.controller.facing_left, _get_fight_boundary_bias, _limit_fight_displacement, fight_behavior
	)
	selected_fish.global_position = step.position
	fight_motion_velocity = step.velocity
	var actual_velocity: Vector2 = step.actual_velocity
	if selected_fish.sprite and absf(actual_velocity.x) > 0.5:
		selected_fish.set_facing_left(actual_velocity.x < 0.0)
	fight_visual_elapsed += delta
	fight_state_visual_multiplier = FishingFightMotionModel.advance_visual_multiplier(
		fight_state_visual_multiplier, resistance_state, delta
	)

func _get_fight_boundary_bias(position: Vector2) -> Vector2:
	var safe_x := _get_safe_root_x_range(selected_fish)
	var safe_y := _get_safe_root_y_range_at_x(selected_fish, position.x)
	return FishingFightMotionModel.boundary_bias(
		position, Rect2(Vector2(safe_x.x, safe_y.x), Vector2(safe_x.y - safe_x.x, maxf(safe_y.y - safe_y.x, 0.0)))
	)

func _limit_fight_displacement(position: Vector2, displacement: Vector2) -> Vector2:
	return _constrain_fish_root_position(selected_fish, position + displacement) - position

func _enter_exhausted_retrieval() -> void:
	if _has_exhausted_landing_target:
		return
	_exhausted_landing_target = _resolve_water_side_landing_target(selected_fish)
	_has_exhausted_landing_target = true
	exhaustion_transition_count += 1
	fish_exhausted.emit(selected_fish)

func claim_exhausted_catch_after_line_sync() -> bool:
	var fish_exhausted := (
		fish_stamina <= FishingFightRules.STAMINA_EXHAUSTION_EPSILON
	)
	var landing_distance := _get_capture_distance()
	if (
		_catch_transition_claimed
		or not _has_exhausted_landing_target
		or not FishingFightRules.is_capture_ready(
			fish_exhausted,
			landing_distance
		)
	):
		return false
	_catch_transition_claimed = true
	last_capture_eligibility_distance = landing_distance
	return true

func begin_landing_visual() -> void:
	assert(selected_fish != null and is_instance_valid(selected_fish))
	assert(_catch_transition_claimed)
	assert(not _landing_visual_active)
	_landing_visual_active = true
	_landing_visual_elapsed = 0.0
	_landing_visual_start = selected_fish.global_position
	_landing_visual_target = _resolve_landing_visual_target(selected_fish)
	_landing_original_z_index = selected_fish.z_index
	_landing_original_z_as_relative = selected_fish.z_as_relative
	selected_fish.z_as_relative = false
	selected_fish.z_index = 1
	landing_visual_crossed_water_surface = false
	landing_visual_crossing_elapsed = -1.0
	landing_visual_completed_elapsed = 0.0
	fight_hud.hide_and_reset()

func process_landing_visual(delta: float) -> bool:
	assert(_landing_visual_active)
	assert(selected_fish != null and is_instance_valid(selected_fish))
	_landing_visual_elapsed = minf(
		_landing_visual_elapsed + delta,
		LANDING_VISUAL_DURATION
	)
	var progress := clampf(
		_landing_visual_elapsed / LANDING_VISUAL_DURATION,
		0.0,
		1.0
	)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	selected_fish.global_position = _landing_visual_start.lerp(
		_landing_visual_target,
		eased
	)
	if (
		not landing_visual_crossed_water_surface
		and _is_readable_body_above_water_surface(selected_fish)
	):
		landing_visual_crossed_water_surface = true
		landing_visual_crossing_elapsed = _landing_visual_elapsed
	if progress < 1.0:
		return false
	selected_fish.global_position = _landing_visual_target
	assert(_is_readable_body_above_water_surface(selected_fish))
	assert(landing_visual_crossed_water_surface)
	landing_visual_completed_elapsed = _landing_visual_elapsed
	return true

func _resolve_landing_visual_target(fish: FishAI) -> Vector2:
	_get_visible_body_rect_source(fish)
	var species_id := String(fish.get_meta(
		"population_species_id", fish.species_data.get("id", "")
	))
	var columns: Dictionary = _visible_body_columns_source[species_id]
	var scale_y := absf(fish.sprite.global_scale.y)
	var readable_bottom_offset := -INF
	for vertical_value: Variant in columns.values():
		var vertical: Vector2 = vertical_value
		readable_bottom_offset = maxf(
			readable_bottom_offset,
			vertical.y * scale_y
		)
	var presentation_x := move_toward(
		fish.global_position.x,
		fishing.get_capture_reference_global_position().x,
		LANDING_VISUAL_MAX_HORIZONTAL_TRAVEL
	)
	return Vector2(
		presentation_x,
		WATER_SURFACE_Y
			- readable_bottom_offset
			- LANDING_VISUAL_WATER_CLEARANCE
	)

func _is_readable_body_above_water_surface(fish: FishAI) -> bool:
	_get_visible_body_rect_source(fish)
	var species_id := String(fish.get_meta(
		"population_species_id", fish.species_data.get("id", "")
	))
	var columns: Dictionary = _visible_body_columns_source[species_id]
	var scale_y := absf(fish.sprite.global_scale.y)
	for vertical_value: Variant in columns.values():
		var vertical: Vector2 = vertical_value
		if (
			fish.global_position.y + vertical.y * scale_y
			> WATER_SURFACE_Y - WATER_EXIT_CLEAR_EPSILON
		):
			return false
	return true

func _is_readable_body_clear_of_water(fish: FishAI) -> bool:
	_get_visible_body_rect_source(fish)
	var species_id := String(fish.get_meta("population_species_id", ""))
	var columns: Dictionary = _visible_body_columns_source[species_id]
	var scale := fish.sprite.global_scale.abs()
	for local_x_value: Variant in columns:
		var local_x := float(local_x_value)
		if fish.sprite.flip_h:
			local_x = -local_x
		var vertical: Vector2 = columns[local_x_value]
		var world_x := fish.global_position.x + local_x * scale.x
		var readable_bottom := fish.global_position.y + vertical.y * scale.y
		if (
			readable_bottom
			> _shoreline_y_at(world_x) - WATER_EXIT_CLEAR_EPSILON
		):
			return false
	return true

func _restore_landing_visual_presentation() -> void:
	if selected_fish == null or not is_instance_valid(selected_fish):
		return
	selected_fish.z_index = _landing_original_z_index
	selected_fish.z_as_relative = _landing_original_z_as_relative
	_landing_visual_active = false

func _get_capture_distance() -> float:
	var target: Vector2 = fishing.get_capture_reference_global_position()
	if fish_stamina <= FishingFightRules.STAMINA_EXHAUSTION_EPSILON:
		assert(_has_exhausted_landing_target)
		target = _exhausted_landing_target
	return selected_fish.global_position.distance_to(target)

func _resolve_water_side_landing_target(fish: FishAI) -> Vector2:
	water_side_target_resolution_count += 1
	var rod: Vector2 = fishing.get_capture_reference_global_position()
	var safe_x := _get_safe_root_x_range(fish)
	var origin_x := clampf(rod.x, safe_x.x, safe_x.y)
	# A trophy may fit in two disconnected coastal corridors. Searching outward
	# from Arthur could choose the opposite corridor, beyond impassable water.
	# Walk from the fish toward Arthur and stop at the first geometric barrier.
	var target_x := clampf(fish.global_position.x, safe_x.x, safe_x.y)
	var safe_y := _get_safe_root_y_range_at_x(fish, target_x)
	if safe_y.y < safe_y.x:
		target_x = _find_nearest_root_x_with_vertical_clearance(fish, target_x, safe_x)
		safe_y = _get_safe_root_y_range_at_x(fish, target_x)
	for _step in range(ceili(absf(origin_x - target_x) / 8.0) + 1):
		if is_equal_approx(target_x, origin_x):
			break
		var next_x := move_toward(target_x, origin_x, 8.0)
		var next_y := _get_safe_root_y_range_at_x(fish, next_x)
		if next_y.y < next_y.x:
			break
		target_x = next_x
		safe_y = next_y
	return Vector2(target_x, safe_y.x)

func begin_catch() -> void:
	assert(selected_fish != null and is_instance_valid(selected_fish))
	assert(_catch_transition_claimed)
	catch_transaction_count += 1
	catch_elapsed = 0.0
	_pending_catch_context = {}
	_catch_save_succeeded = false
	var species_id: String = selected_fish.species_data.get("id", "")
	var narrative_encounter := bool(selected_fish.get_meta(story_metadata_key, false))
	var size_class := int(selected_fish.size_class)
	var display_name: String = selected_fish.species_data.get("name_pt", species_id)
	last_catch = {
		"species_id": species_id,
		"name": display_name,
		"length_cm": selected_fish.individual_length_cm,
		"weight_kg": selected_fish.get_individual_weight(),
	}
	var game_state: Node = fishing.game_state
	var save_manager: Node = fishing.save_manager
	var transaction := FishingCatchTransaction.commit(
		game_state, save_manager, species_id, float(last_catch["weight_kg"]), _apply_capture_progression.bind(species_id, size_class, narrative_encounter)
	)
	if not transaction.committed:
		push_error("[ShoreFishingEncounter] Captura recusada pelo inventário")
		return
	var catch_id: int = transaction.catch_id
	_catch_save_succeeded = transaction.saved
	_pending_catch_context = {
		"species_id": species_id,
		"size_class": size_class,
		"narrative_encounter": narrative_encounter,
		"catch_id": catch_id,
		"specimen_committed": true,
		"catch_save_succeeded": _catch_save_succeeded,
	}
	catch_label.text = "%s\n%.1f cm · %.2f kg" % [
		display_name,
		last_catch["length_cm"], last_catch["weight_kg"]
	]
	catch_label.visible = false
	capture_card.present(species_id, last_catch["weight_kg"], last_catch["length_cm"])
	fight_hud.hide_and_reset()

func process_catch(delta: float) -> bool:
	catch_elapsed += delta
	if catch_elapsed < CATCH_DISPLAY_DURATION:
		return false
	catch_label.visible = false
	if selected_fish != null and is_instance_valid(selected_fish):
		_restore_landing_visual_presentation()
		fish_in_scene.erase(selected_fish)
		selected_fish.queue_free()
	bite_candidate_selector.release(selected_fish)
	selected_fish = null
	_has_exhausted_landing_target = false
	_reconcile_population()
	if _catch_save_succeeded:
		catch_committed.emit(_pending_catch_context.duplicate(true))
	_pending_catch_context = {}
	_catch_save_succeeded = false
	return true

func release_selected_fish() -> void:
	if selected_fish != null and is_instance_valid(selected_fish):
		_restore_landing_visual_presentation()
		selected_fish.release_from_hook()
		bite_candidate_selector.release(selected_fish)
		selected_fish = null
	_has_exhausted_landing_target = false
	fight_hud.hide_and_reset()

func abort_encounter() -> void:
	capture_card.dismiss()
	hook_prompt.visible = false
	catch_label.visible = false
	release_selected_fish()

func get_hooked_fish() -> FishAI:
	if selected_fish != null and is_instance_valid(selected_fish):
		return selected_fish
	return null

func get_active_fish(species_id: String = "") -> Array[FishAI]:
	var result: Array[FishAI] = []
	for fish: FishAI in fish_in_scene:
		if is_instance_valid(fish) and not fish.is_queued_for_deletion():
			if (
				not species_id.is_empty()
				and String(fish.get_meta("population_species_id", "")) != species_id
			):
				continue
			result.append(fish)
	return result

func _get_fight_bottom(fish: FishAI, viewport_rect: Rect2) -> float:
	return minf(playable_water_bottom_y, viewport_rect.end.y)

func _apply_capture_progression(species_id: String, size_class: int, narrative_encounter: bool) -> void:
	if capture_progression.is_valid():
		capture_progression.call(species_id, size_class, narrative_encounter)
