extends Node2D
class_name FishAI

signal fight_jump_water_exit

enum State { ENTERING, SWIM, INTERESTED, BITING, HOOKED, FLEEING }
enum SizeClass { SMALL, MEDIUM, LARGE, TROPHY }

var state: State = State.SWIM
var species_data: Dictionary = {}
var swim_target: Vector2 = Vector2.ZERO
var speed: float = 50.0
var smooth_free_swim := false
var _swim_velocity := Vector2.ZERO
var _fight_exhausted := false
var bite_timer: float = 0.0
var swim_min_x: float = 200.0
var swim_max_x: float = 1720.0
var swim_min_y: float = 620.0
var swim_max_y: float = 900.0
var species_base_visual_scale: float = 0.0220
var size_class: SizeClass = SizeClass.MEDIUM
var size_multiplier: float = 1.0
var visual_scale: float = 0.0220
var individual_weight: float
var individual_length_cm: float
var normalized_size_ratio: float = 0.0
var sprite_base_scale: Vector2 = Vector2.ONE
var swim_max_frame_width: float = 0.0
var _swim_body_width_source: float = 0.0
var _centimeters_per_world_pixel: float = DIQUE_CENTIMETERS_PER_WORLD_PIXEL
static var _swim_body_widths: Dictionary = {}
var swim_frame_count: int = 0
var presentation_initialized: bool = false
var encounter_id: String = ""
var encounter_configured: bool = false
var encounter_home_center: Vector2 = Vector2.ZERO
var encounter_home_offset: Vector2 = Vector2.ZERO
var encounter_roam_radius: Vector2 = Vector2.ZERO
var encounter_is_trophy: bool = false
var encounter_cohesion_retarget_delay: float = 0.0
var swim_target_constraint: Callable = Callable()
var entrance_configured: bool = false
var entrance_safe_root_bounds := Vector2(-INF, INF)
var entrance_logical_destination: Vector2 = Vector2.ZERO
var entrance_visible_left_x: float = 0.0
var entrance_visible_right_x: float = 0.0
var entrance_from_left: bool = true
var entrance_delay_remaining: float = 0.0
var entrance_fully_visible_center_x: float = 0.0
var entrance_edge_padding: float = FISH_ENTRANCE_EDGE_PADDING
var dismissal_fleeing: bool = false
var interest_target: Node2D = null
var interest_contact_position: Vector2 = Vector2.ZERO
var interest_has_contact: bool = false
var jump_elapsed: float = -1.0
var jump_cooldown: float = 0.0
var jump_last_resistance: int = -1
var jump_height: float = 0.0
var _jump_water_exit_emitted := false
const JUMP_DURATION: float = 0.82
var mouth_anchor: Marker2D = null
var mouth_anchor_source_offset: Vector2 = Vector2.ZERO
var mouth_anchor_configured: bool = false
var _mouth_anchor_fallback_reported: bool = false

const FISH_ENTRANCE_EDGE_PADDING: float = 16.0
const SWIM_ANIMATION: StringName = &"swim"
## Dique wait pose: Arthur's visible head is about 37 world px, calibrated to 18.5 cm.
const DIQUE_CENTIMETERS_PER_WORLD_PIXEL: float = 18.5 / 37.0
const EXHAUSTED_SWIM_SPEED: float = 0.55
const SIZE_SMALL_THRESHOLD: float = 0.30
const SIZE_LARGE_THRESHOLD: float = 0.70
const SIZE_TROPHY_THRESHOLD: float = 0.92
const SIZE_SMALL_MULTIPLIER: float = 0.82
const SIZE_TROPHY_MULTIPLIER: float = 1.38
const SIZE_RATIO_UPPER_BOUND_MARGIN: float = 0.000001
const SIZE_CLASS_PROBABILITY_TOTAL: int = 100
const SIZE_CLASS_DISTRIBUTION: Dictionary = {
	"small": 45,
	"medium": 35,
	"large": 16,
	"trophy": 4
}
const ENCOUNTER_SOFT_COHESION_MULTIPLIER: float = 2.2
const ENCOUNTER_COHESION_RETARGET_DELAY_RANGE: Vector2 = Vector2(0.6, 1.8)

@onready var sprite: AnimatedSprite2D = $Sprite2D

func _ready() -> void:
	if not presentation_initialized or not sprite:
		push_error("[FishAI] Fish entered the scene tree without a valid species presentation")
		if sprite:
			sprite.visible = false
		set_physics_process(false)
		return
	if entrance_configured:
		_initialize_entrance()
	else:
		_pick_new_target()
	sprite.speed_scale = randf_range(0.85, 1.15)
	sprite.play(SWIM_ANIMATION)
	sprite.frame = randi_range(0, swim_frame_count - 1)
	sprite.visible = true

func _physics_process(delta: float) -> void:
	_sync_animation()
	var initial_position := global_position
	var initial_state := state
	match state:
		State.ENTERING:
			_process_entrance(delta)
		State.SWIM:
			_swim_behavior(delta)
		State.INTERESTED:
			_interested_behavior(delta)
		State.BITING:
			_biting_behavior(delta)
		State.HOOKED:
			pass
		State.FLEEING:
			_flee_behavior(delta)
	if smooth_free_swim and initial_state != State.SWIM:
		_swim_velocity = (global_position - initial_position) / delta

func set_species(data: Dictionary) -> bool:
	if presentation_initialized:
		push_error("[FishAI] Species presentation cannot be replaced after initialization")
		return false
	species_data = data
	var species_id: String = String(species_data.get("id", "<unknown>"))
	var visual_path_value: Variant = species_data.get("sprite", "")
	if not visual_path_value is String or String(visual_path_value).is_empty():
		return _fail_species_initialization(species_id, String(visual_path_value), "missing or empty sprite path")
	var visual_path: String = String(visual_path_value)
	var presentation_sprite: AnimatedSprite2D = get_node_or_null("Sprite2D") as AnimatedSprite2D
	if not presentation_sprite:
		return _fail_species_initialization(species_id, visual_path, "AnimatedSprite2D node is missing")
	sprite = presentation_sprite
	mouth_anchor = get_node_or_null("Sprite2D/MouthAnchor") as Marker2D
	sprite.visible = false
	if not ResourceLoader.exists(visual_path, "SpriteFrames"):
		return _fail_species_initialization(species_id, visual_path, "SpriteFrames resource does not exist")
	var loaded_resource: Resource = ResourceLoader.load(visual_path, "SpriteFrames")
	if not loaded_resource is SpriteFrames:
		return _fail_species_initialization(species_id, visual_path, "resource is not SpriteFrames")
	var loaded_frames: SpriteFrames = loaded_resource as SpriteFrames
	if not loaded_frames.has_animation(SWIM_ANIMATION):
		return _fail_species_initialization(species_id, visual_path, "required swim animation is missing")
	var configured_frame_count: int = loaded_frames.get_frame_count(SWIM_ANIMATION)
	if configured_frame_count <= 0:
		return _fail_species_initialization(species_id, visual_path, "swim animation has no frames")
	var maximum_frame_width: float = 0.0
	var frame_index: int = 0
	while frame_index < configured_frame_count:
		var frame_texture: Texture2D = loaded_frames.get_frame_texture(SWIM_ANIMATION, frame_index)
		if not frame_texture:
			return _fail_species_initialization(species_id, visual_path, "swim animation contains an empty frame")
		maximum_frame_width = maxf(maximum_frame_width, float(frame_texture.get_width()))
		frame_index += 1
	if maximum_frame_width <= 0.0:
		return _fail_species_initialization(species_id, visual_path, "swim animation has no usable frame width")
	sprite_base_scale = sprite.scale
	sprite.sprite_frames = loaded_frames
	sprite.animation = SWIM_ANIMATION
	var mouth_offset_value: Variant = species_data.get("mouth_anchor_source_offset")
	if (
		mouth_anchor != null
		and mouth_offset_value is Array
		and mouth_offset_value.size() == 2
	):
		mouth_anchor_source_offset = Vector2(
			float(mouth_offset_value[0]),
			float(mouth_offset_value[1])
		)
		mouth_anchor_configured = not is_zero_approx(mouth_anchor_source_offset.x)
		_sync_mouth_anchor()
	swim_frame_count = configured_frame_count
	swim_max_frame_width = maximum_frame_width
	_swim_body_width_source = _get_swim_body_width(loaded_frames)
	if _swim_body_width_source <= 0.0:
		return _fail_species_initialization(species_id, visual_path, "swim frames have no visible body")
	size_class = _select_size_class()
	normalized_size_ratio = _generate_size_ratio(size_class)
	speed = 40.0 + (10.0 * float(data.get("fight_strength", 1)))
	species_base_visual_scale = 0.0220
	match data.get("rarity", "common"):
		"uncommon": species_base_visual_scale = 0.0314
		"rare": species_base_visual_scale = 0.0440
		"legendary": species_base_visual_scale = 0.0597
	species_base_visual_scale *= float(data.get("presentation_scale_correction", 1.0))
	size_multiplier = lerpf(SIZE_SMALL_MULTIPLIER, SIZE_TROPHY_MULTIPLIER, normalized_size_ratio)
	visual_scale = species_base_visual_scale * size_multiplier
	_apply_final_visual_scale()
	presentation_initialized = true
	return true

## Production encounter hook: called before the fish enters the scene so the
## established size/weight and visual initialization remain the sole source.
func force_size_class(configured_size_class: SizeClass) -> bool:
	if not presentation_initialized or is_inside_tree():
		return false
	size_class = configured_size_class
	normalized_size_ratio = _generate_size_ratio(size_class)
	size_multiplier = lerpf(SIZE_SMALL_MULTIPLIER, SIZE_TROPHY_MULTIPLIER, normalized_size_ratio)
	visual_scale = species_base_visual_scale * size_multiplier
	_apply_final_visual_scale()
	return true

func _fail_species_initialization(species_id: String, visual_path: String, reason: String) -> bool:
	push_error("[FishAI] Species '%s' visual initialization failed for '%s': %s" % [species_id, visual_path, reason])
	if sprite:
		sprite.visible = false
	set_physics_process(false)
	return false

func _select_size_class() -> SizeClass:
	var probability_roll: int = randi_range(1, SIZE_CLASS_PROBABILITY_TOTAL)
	var cumulative_probability: int = int(SIZE_CLASS_DISTRIBUTION["small"])
	if probability_roll <= cumulative_probability:
		return SizeClass.SMALL
	cumulative_probability += int(SIZE_CLASS_DISTRIBUTION["medium"])
	if probability_roll <= cumulative_probability:
		return SizeClass.MEDIUM
	cumulative_probability += int(SIZE_CLASS_DISTRIBUTION["large"])
	if probability_roll <= cumulative_probability:
		return SizeClass.LARGE
	return SizeClass.TROPHY

func _generate_size_ratio(configured_size_class: SizeClass) -> float:
	var ratio_range: Vector2 = _get_size_class_ratio_range(configured_size_class)
	var maximum_ratio: float = ratio_range.y
	if configured_size_class != SizeClass.TROPHY:
		maximum_ratio = maxf(ratio_range.x, maximum_ratio - SIZE_RATIO_UPPER_BOUND_MARGIN)
	return randf_range(ratio_range.x, maximum_ratio)

func _get_size_class_ratio_range(configured_size_class: SizeClass) -> Vector2:
	match configured_size_class:
		SizeClass.SMALL:
			return Vector2(0.0, SIZE_SMALL_THRESHOLD)
		SizeClass.MEDIUM:
			return Vector2(SIZE_SMALL_THRESHOLD, SIZE_LARGE_THRESHOLD)
		SizeClass.LARGE:
			return Vector2(SIZE_LARGE_THRESHOLD, SIZE_TROPHY_THRESHOLD)
		SizeClass.TROPHY:
			return Vector2(SIZE_TROPHY_THRESHOLD, 1.0)
	return Vector2(SIZE_SMALL_THRESHOLD, SIZE_LARGE_THRESHOLD)

func _get_swim_body_width(frames: SpriteFrames) -> float:
	var path := frames.resource_path
	if _swim_body_widths.has(path):
		return _swim_body_widths[path]
	var width := 0.0
	for index in range(swim_frame_count):
		var image := frames.get_frame_texture(SWIM_ANIMATION, index).get_image()
		width = maxf(width, float(image.get_used_rect().size.x))
	if not path.is_empty():
		_swim_body_widths[path] = width
	return width

func _apply_final_visual_scale() -> void:
	if sprite:
		sprite.scale = sprite_base_scale * visual_scale
		individual_length_cm = _swim_body_width_source * absf(sprite.scale.x) * _centimeters_per_world_pixel
		individual_weight = weight_from_length(species_data, individual_length_cm)

## FishBase coefficients use total length in cm and return mass in grams.
static func weight_from_length(species: Dictionary, length_cm: float) -> float:
	return float(species.length_weight_a) * pow(length_cm, float(species.length_weight_b)) / 1000.0

func has_authoritative_mouth_anchor() -> bool:
	return mouth_anchor_configured and mouth_anchor != null

func get_mouth_anchor_global_position() -> Vector2:
	if has_authoritative_mouth_anchor():
		_sync_mouth_anchor()
		return mouth_anchor.global_position
	if not _mouth_anchor_fallback_reported:
		_mouth_anchor_fallback_reported = true
		push_error(
			"[FishAI] Missing MouthAnchor calibration for hookable species '%s'"
			% String(species_data.get("id", "<unknown>"))
		)
	return global_position

func set_facing_left(facing_left: bool) -> void:
	if sprite:
		sprite.flip_h = facing_left
	_sync_mouth_anchor()

func _sync_mouth_anchor() -> void:
	if mouth_anchor == null or not mouth_anchor_configured:
		return
	var offsets: Array = sprite.sprite_frames.get_meta(String(sprite.animation) + "_mouth_offsets", [])
	if sprite.frame < offsets.size():
		mouth_anchor_source_offset = offsets[sprite.frame]
	var facing_sign := -1.0 if sprite != null and sprite.flip_h else 1.0
	mouth_anchor.position = Vector2(
		absf(mouth_anchor_source_offset.x) * facing_sign,
		mouth_anchor_source_offset.y
	)

func get_individual_weight() -> float:
	return individual_weight

func get_fight_profile() -> Dictionary:
	return FishingFightRules.specimen_profile(species_data, normalized_size_ratio)

func configure_encounter(
		configured_encounter_id: String,
		configured_home_center: Vector2,
		configured_home_offset: Vector2,
		configured_roam_radius: Vector2,
		configured_speed_variation: float
) -> void:
	encounter_id = configured_encounter_id
	encounter_home_center = configured_home_center
	encounter_home_offset = configured_home_offset
	encounter_roam_radius = Vector2(
		maxf(configured_roam_radius.x, 0.0),
		maxf(configured_roam_radius.y, 0.0)
	)
	encounter_is_trophy = size_class == SizeClass.TROPHY
	encounter_cohesion_retarget_delay = randf_range(
		ENCOUNTER_COHESION_RETARGET_DELAY_RANGE.x,
		ENCOUNTER_COHESION_RETARGET_DELAY_RANGE.y
	)
	var safe_speed_variation: float = clampf(configured_speed_variation, 0.0, 0.25)
	speed *= randf_range(1.0 - safe_speed_variation, 1.0 + safe_speed_variation)
	encounter_configured = true

func update_encounter_center(updated_center: Vector2) -> void:
	if encounter_configured:
		encounter_home_center = updated_center

## Optional map-geometry adapter. FishAI remains responsible for choosing each
## independent destination; non-rectangular habitats may project that chosen
## point into their legal water domain without replacing the swim mechanic.
func configure_swim_target_constraint(configured_constraint: Callable) -> void:
	swim_target_constraint = configured_constraint

func is_encounter_member() -> bool:
	return encounter_configured and not encounter_id.is_empty() and not dismissal_fleeing

func is_large_specimen() -> bool:
	return size_class == SizeClass.LARGE

func is_trophy_specimen() -> bool:
	return size_class == SizeClass.TROPHY

func set_swim_area(min_x: float, max_x: float) -> void:
	swim_min_x = min(min_x, max_x)
	swim_max_x = max(min_x, max_x)
	_pick_new_target()

func configure_entrance(
		logical_destination: Vector2,
		configured_swim_min_x: float,
		configured_swim_max_x: float,
		configured_swim_min_y: float,
		configured_swim_max_y: float,
		visible_left_x: float,
		visible_right_x: float,
		from_left: bool,
		entrance_delay: float,
		configured_edge_padding: float
) -> void:
	entrance_configured = true
	entrance_logical_destination = logical_destination
	swim_min_x = minf(configured_swim_min_x, configured_swim_max_x)
	swim_max_x = maxf(configured_swim_min_x, configured_swim_max_x)
	swim_min_y = minf(configured_swim_min_y, configured_swim_max_y)
	swim_max_y = maxf(configured_swim_min_y, configured_swim_max_y)
	entrance_visible_left_x = visible_left_x
	entrance_visible_right_x = visible_right_x
	entrance_from_left = from_left
	entrance_delay_remaining = maxf(entrance_delay, 0.0)
	entrance_edge_padding = maxf(configured_edge_padding, 0.0)
	state = State.ENTERING

func _initialize_entrance() -> void:
	var visual_half_width: float = _get_maximum_visual_half_width()
	var interior_left_x: float = entrance_visible_left_x + visual_half_width + entrance_edge_padding
	var interior_right_x: float = entrance_visible_right_x - visual_half_width - entrance_edge_padding
	var left_entrance_feasible: bool = entrance_logical_destination.x >= interior_left_x
	var right_entrance_feasible: bool = entrance_logical_destination.x <= interior_right_x
	if left_entrance_feasible and right_entrance_feasible:
		pass
	elif left_entrance_feasible:
		entrance_from_left = true
	elif right_entrance_feasible:
		entrance_from_left = false
	else:
		push_error("[FishAI] No feasible entrance edge for the configured camera bounds")
		set_physics_process(false)
		return
	swim_target = entrance_logical_destination
	if entrance_from_left:
		global_position = Vector2(
			entrance_visible_left_x - visual_half_width - entrance_edge_padding,
			entrance_logical_destination.y
		)
		entrance_fully_visible_center_x = maxf(interior_left_x, entrance_safe_root_bounds.x)
	else:
		global_position = Vector2(
			entrance_visible_right_x + visual_half_width + entrance_edge_padding,
			entrance_logical_destination.y
		)
		entrance_fully_visible_center_x = minf(interior_right_x, entrance_safe_root_bounds.y)
	if sprite:
		set_facing_left(not entrance_from_left)
	state = State.ENTERING

func _get_maximum_visual_half_width() -> float:
	if not sprite:
		return 0.0
	return swim_max_frame_width * 0.5 * absf(sprite.global_scale.x)

func _process_entrance(delta: float) -> void:
	var movement_delta: float = delta
	if entrance_delay_remaining > 0.0:
		var previous_delay: float = entrance_delay_remaining
		entrance_delay_remaining = maxf(entrance_delay_remaining - delta, 0.0)
		if entrance_delay_remaining > 0.0:
			return
		movement_delta = maxf(delta - previous_delay, 0.0)
	var to_target: Vector2 = swim_target - global_position
	var direction: Vector2 = to_target.normalized()
	global_position += direction * speed * movement_delta
	if sprite:
		set_facing_left(direction.x < 0.0)
	var is_fully_visible: bool = false
	if entrance_from_left:
		is_fully_visible = global_position.x >= entrance_fully_visible_center_x
	else:
		is_fully_visible = global_position.x <= entrance_fully_visible_center_x
	if is_fully_visible:
		state = State.SWIM

func _swim_behavior(delta: float) -> void:
	encounter_cohesion_retarget_delay = maxf(encounter_cohesion_retarget_delay - delta, 0.0)
	if encounter_configured and encounter_cohesion_retarget_delay <= 0.0:
		var personal_home: Vector2 = _get_encounter_personal_home()
		var cohesion_radius: Vector2 = Vector2(
			maxf(encounter_roam_radius.x * ENCOUNTER_SOFT_COHESION_MULTIPLIER, 1.0),
			maxf(encounter_roam_radius.y * ENCOUNTER_SOFT_COHESION_MULTIPLIER, 1.0)
		)
		var normalized_offset: Vector2 = Vector2(
			(global_position.x - personal_home.x) / cohesion_radius.x,
			(global_position.y - personal_home.y) / cohesion_radius.y
		)
		if normalized_offset.length_squared() > 1.0:
			_pick_new_target()
		_reset_encounter_cohesion_delay()
	var to_target: Vector2 = swim_target - global_position
	if to_target.length() < 10.0:
		_pick_new_target()
		to_target = swim_target - global_position
	var direction: Vector2 = to_target.normalized()
	if smooth_free_swim:
		_move_in_free_swim(direction * speed, delta)
		return
	global_position += direction * speed * delta
	if sprite:
		set_facing_left(direction.x < 0.0)

func _move_in_free_swim(target_velocity: Vector2, delta: float) -> void:
	# Smooth only free swimming. Bait and fight still use their exact movement.
	_swim_velocity = _swim_velocity.move_toward(target_velocity, speed * 5.0 * delta)
	var next_position := global_position + _swim_velocity * delta
	# A fish entering from beyond the habitat can swim inward without snapping.
	next_position.x = clampf(next_position.x, minf(swim_min_x, global_position.x), maxf(swim_max_x, global_position.x))
	next_position.y = clampf(next_position.y, minf(swim_min_y, global_position.y), maxf(swim_max_y, global_position.y))
	_swim_velocity = (next_position - global_position) / delta
	global_position = next_position
	if sprite and absf(_swim_velocity.x) > speed * 0.08:
		set_facing_left(_swim_velocity.x < 0.0)

func _interested_behavior(delta: float) -> void:
	var hook: Node2D = interest_target
	if hook == null or not is_instance_valid(hook):
		hook = get_tree().current_scene.get_node_or_null("Hook") as Node2D
	if not hook:
		state = State.SWIM
		return
	# Shore encounters pass a body destination; ordinary fishing passes the
	# bait itself. Neither destination should reverse the fish's facing.
	var body_target := hook.global_position
	if interest_target == null:
		var mouth_offset := get_mouth_anchor_global_position() - global_position
		body_target -= mouth_offset
	var to_target := body_target - global_position
	var facing_direction := -1.0 if sprite.flip_h else 1.0
	if to_target.x * facing_direction < -0.5:
		var contact := interest_contact_position if interest_has_contact else hook.global_position
		if get_mouth_anchor_global_position().distance_to(contact) <= 16.25:
			state = State.BITING
			bite_timer = 0.0
		else:
			# Rejoin the swim and seek a new approach instead of backing up.
			state = State.SWIM
			_pick_new_target()
		return
	if to_target.length() < 15.0:
		state = State.BITING
		bite_timer = 0.0
	else:
		global_position += to_target.normalized() * minf(to_target.length(), speed * 0.7 * delta)

func _biting_behavior(delta: float) -> void:
	bite_timer += delta
	var bite_window = species_data.get("bite_window_ms", 500) / 1000.0
	if bite_timer >= bite_window:
		state = State.FLEEING
		_pick_new_target()

func _flee_behavior(delta: float) -> void:
	var to_target: Vector2 = swim_target - global_position
	if to_target.length() < 10.0:
		if dismissal_fleeing:
			queue_free()
			return
		state = State.SWIM
		_pick_new_target()
	var direction: Vector2 = to_target.normalized()
	global_position += direction * speed * 1.5 * delta
	if sprite:
		set_facing_left(direction.x < 0.0)

func become_interested(target: Node2D = null) -> void:
	if state == State.SWIM:
		interest_target = target
		interest_has_contact = false
		if target == null:
			var bait := get_tree().current_scene.get_node_or_null("Hook") as Node2D
			if bait:
				set_facing_left(bait.global_position.x < global_position.x)
		state = State.INTERESTED

func set_interest_contact(position: Vector2) -> void:
	interest_contact_position = position
	interest_has_contact = true

func get_hooked() -> void:
	state = State.HOOKED
	_fight_exhausted = false
	reset_fight_jump()
	_sync_animation()

func advance_fight_jump(delta: float, surface_y: float, resisting: bool, behavior: Dictionary) -> bool:
	var species_id := String(species_data.get("id", ""))
	if species_id != "tucunare":
		return false
	jump_cooldown = maxf(jump_cooldown - delta, 0.0)
	var entered_resistance := resisting and jump_last_resistance != 1
	jump_last_resistance = 1 if resisting else 0
	if jump_elapsed < 0.0 and entered_resistance and jump_cooldown <= 0.0:
		var size_ratio := normalized_size_ratio
		var chance := 0.38 + 0.26 * size_ratio
		var near_surface := global_position.y - surface_y <= 125.0
		var rng: RandomNumberGenerator = behavior.get("rng")
		if near_surface and rng != null and rng.randf() < chance:
			jump_elapsed = 0.0
			_jump_water_exit_emitted = false
			jump_height = 50.0 + 32.0 * size_ratio
			jump_cooldown = 3.8
	if jump_elapsed < 0.0:
		return false
	jump_elapsed += delta
	var progress := clampf(jump_elapsed / JUMP_DURATION, 0.0, 1.0)
	var rise := sin(PI * progress)
	# Only the visual leaves the water; the hooked body keeps its legal habitat.
	sprite.position.y = -(maxf(global_position.y - surface_y, 0.0) + jump_height) * rise
	sprite.rotation = (-0.12 if sprite.flip_h else 0.12) * sin(TAU * progress)
	_sync_mouth_anchor()
	if not _jump_water_exit_emitted and sprite.global_position.y < surface_y:
		_jump_water_exit_emitted = true
		fight_jump_water_exit.emit()
	if progress >= 1.0:
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0
		jump_elapsed = -1.0
		return false
	return progress >= 0.22 and progress <= 0.75

func reset_fight_jump() -> void:
	_jump_water_exit_emitted = false
	jump_elapsed = -1.0
	jump_cooldown = 0.0
	jump_last_resistance = -1
	if sprite:
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0

func _sync_animation() -> void:
	if not sprite or not presentation_initialized:
		return
	var animation := SWIM_ANIMATION
	if not _fight_exhausted and state in [State.BITING, State.HOOKED] and sprite.sprite_frames.has_animation(&"fight"):
		animation = &"fight"
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	_sync_mouth_anchor()

func set_fight_intensity(intensity: float, exhausted: bool = false) -> void:
	_fight_exhausted = exhausted
	_sync_animation()
	sprite.speed_scale = EXHAUSTED_SWIM_SPEED if exhausted else clampf(intensity, 0.75, 1.65)

func release_from_hook() -> void:
	reset_fight_jump()
	_fight_exhausted = false
	interest_target = null
	interest_has_contact = false
	bite_timer = 0.0
	dismissal_fleeing = false
	state = State.SWIM
	_pick_new_target()
	_sync_animation()
	sprite.speed_scale = randf_range(0.85, 1.15)

func configure_visual_length(world_length: float, centimeters_per_world_pixel: float) -> void:
	if not presentation_initialized or swim_max_frame_width <= 0.0:
		return
	_centimeters_per_world_pixel = centimeters_per_world_pixel
	visual_scale = maxf(world_length, 1.0) / swim_max_frame_width
	_apply_final_visual_scale()

func is_swimming() -> bool:
	return state == State.SWIM

func is_biting() -> bool:
	return state == State.BITING

func flee() -> void:
	dismissal_fleeing = false
	state = State.FLEEING
	_pick_new_target()

func dismiss(visible_left_x: float, visible_right_x: float, edge_padding: float) -> void:
	var visual_half_width: float = _get_maximum_visual_half_width()
	var distance_to_left: float = absf(global_position.x - visible_left_x)
	var distance_to_right: float = absf(global_position.x - visible_right_x)
	var dismiss_left: bool = distance_to_left <= distance_to_right
	var safe_edge_padding: float = maxf(edge_padding, 0.0)
	var target_x: float = visible_left_x - visual_half_width - safe_edge_padding
	if not dismiss_left:
		target_x = visible_right_x + visual_half_width + safe_edge_padding
	dismissal_fleeing = true
	state = State.FLEEING
	swim_target = Vector2(target_x, global_position.y)

func preserve_after_encounter() -> void:
	var returned_to_ambient: bool = false
	if state in [State.INTERESTED, State.BITING]:
		bite_timer = 0.0
		state = State.SWIM
		returned_to_ambient = true
	elif state == State.FLEEING and not dismissal_fleeing:
		state = State.SWIM
		returned_to_ambient = true
	if returned_to_ambient:
		interest_target = null
		_pick_new_target()
		_reset_encounter_cohesion_delay()

func is_active_population_fish() -> bool:
	return state in [State.ENTERING, State.SWIM]

func is_population_interaction_protected() -> bool:
	return state in [State.INTERESTED, State.BITING, State.HOOKED] or dismissal_fleeing

func get_population_activity_bounds() -> Vector2:
	if encounter_configured:
		var personal_home: Vector2 = _get_encounter_personal_home()
		var activity_radius_x: float = encounter_roam_radius.x * ENCOUNTER_SOFT_COHESION_MULTIPLIER
		return Vector2(
			minf(minf(global_position.x, swim_target.x), personal_home.x - activity_radius_x),
			maxf(maxf(global_position.x, swim_target.x), personal_home.x + activity_radius_x)
		)
	return Vector2(
		minf(global_position.x, swim_min_x),
		maxf(global_position.x, swim_max_x)
	)

func is_completely_outside_horizontal(left_x: float, right_x: float) -> bool:
	var visual_half_width: float = _get_maximum_visual_half_width()
	return global_position.x + visual_half_width < left_x or global_position.x - visual_half_width > right_x

func _pick_new_target() -> void:
	var candidate: Vector2
	if encounter_configured:
		var personal_home: Vector2 = _get_encounter_personal_home()
		var target_min_x: float = maxf(swim_min_x, personal_home.x - encounter_roam_radius.x)
		var target_max_x: float = minf(swim_max_x, personal_home.x + encounter_roam_radius.x)
		var target_min_y: float = maxf(swim_min_y, personal_home.y - encounter_roam_radius.y)
		var target_max_y: float = minf(swim_max_y, personal_home.y + encounter_roam_radius.y)
		candidate = Vector2(
			randf_range(target_min_x, target_max_x),
			randf_range(target_min_y, target_max_y)
		)
	else:
		candidate = Vector2(
			randf_range(swim_min_x, swim_max_x),
			randf_range(swim_min_y, swim_max_y)
		)
	if swim_target_constraint.is_valid():
		var constrained: Variant = swim_target_constraint.call(candidate)
		assert(constrained is Vector2, "Fish swim target constraint must return Vector2")
		candidate = constrained
	swim_target = candidate

func _get_encounter_personal_home() -> Vector2:
	var personal_home: Vector2 = encounter_home_center + encounter_home_offset
	personal_home.x = clampf(personal_home.x, swim_min_x, swim_max_x)
	personal_home.y = clampf(personal_home.y, swim_min_y, swim_max_y)
	return personal_home

func _reset_encounter_cohesion_delay() -> void:
	encounter_cohesion_retarget_delay = randf_range(
		ENCOUNTER_COHESION_RETARGET_DELAY_RANGE.x,
		ENCOUNTER_COHESION_RETARGET_DELAY_RANGE.y
	)
