class_name FishingFightRules
extends RefCounted

enum ResistanceState { OPPORTUNITY, RESISTING }

const OPPORTUNITY_DURATION: float = 1.60
const RESISTING_DURATION: float = 1.20
const OPPORTUNITY_TENSION_FACTOR: float = 2.0
const OPPORTUNITY_STAMINA_RATE: float = 12.0
const RESISTING_TENSION_FACTOR: float = 3.5
const RESISTING_STAMINA_RATE: float = 2.0
const RELEASE_TENSION_RATE: float = 20.0
const ESCAPE_NO_REEL_DURATION: float = 4.0
const CAPTURE_DISTANCE: float = 150.0
const STAMINA_EXHAUSTION_EPSILON: float = 0.01
const RECOVERY_BUDGET_RATIO: float = 0.25
const BURST_RECOVERY_BASE: float = 0.012
const BURST_RECOVERY_PER_STRENGTH: float = 0.0016
const RARITY_FIGHT_FACTORS: Dictionary = {
	"common": 1.0, "uncommon": 1.08, "rare": 1.16, "legendary": 1.24,
}

## Per-capture random stream, retained across frames (never rerolled per tick).
static func new_behavior(seed_value: int = -1, species_id: String = "") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	var behavior := {"rng": rng, "species_id": species_id}
	_roll_phase(behavior, ResistanceState.OPPORTUNITY)
	return behavior

static func _roll_phase(behavior: Dictionary, state: int) -> void:
	var rng: RandomNumberGenerator = behavior.rng
	var resisting := state == ResistanceState.RESISTING
	behavior.duration = rng.randf_range(0.65, 1.85) if resisting else rng.randf_range(0.85, 2.1)
	behavior.intensity = rng.randf_range(1.15, 1.85) if resisting else rng.randf_range(0.8, 1.05)
	behavior.escape_angle = rng.randf_range(-0.85, 0.85)
	behavior.motion_phase = rng.randf_range(0.0, TAU)
	# Cadence and pressure specialize the shared fight, never specimen stats.
	# Every burst is followed by a readable opportunity to reel.
	match String(behavior.get("species_id", "")):
		"corre_costa":
			behavior.duration = rng.randf_range(0.60, 0.95) if resisting else rng.randf_range(0.70, 1.05)
			behavior.intensity = rng.randf_range(1.40, 1.75) if resisting else rng.randf_range(0.8, 0.95)
			behavior.escape_angle = rng.randf_range(-0.45, 0.45)
		"pampo_galhudo":
			behavior.duration = rng.randf_range(0.75, 1.15) if resisting else rng.randf_range(1.4, 2.0)
			behavior.intensity = rng.randf_range(1.65, 1.95) if resisting else rng.randf_range(0.8, 0.95)
		"bagre_bandeira":
			behavior.duration = rng.randf_range(1.65, 2.2) if resisting else rng.randf_range(1.3, 1.75)
			behavior.intensity = rng.randf_range(1.15, 1.35) if resisting else rng.randf_range(0.9, 1.0)
			behavior.escape_angle = rng.randf_range(-0.3, 0.3)
		"traira":
			behavior.duration = rng.randf_range(0.65, 0.95) if resisting else rng.randf_range(1.8, 2.4)
			behavior.intensity = rng.randf_range(1.8, 2.05) if resisting else rng.randf_range(0.7, 0.85)

## Use the same relative size as the sprite. Converting the display to kg
## cannot change the fight or how different maps balance the same species.
static func specimen_profile(species: Dictionary, specimen_size_ratio: float) -> Dictionary:
	var size_ratio := clampf(specimen_size_ratio, 0.0, 1.0) if is_finite(specimen_size_ratio) else 0.5
	var rarity := float(RARITY_FIGHT_FACTORS.get(species.get("rarity", "common"), 1.0))
	var strength := maxf(float(species.get("fight_strength", 1.0)), 1.0)
	var stamina := maxf(float(species.get("fight_stamina", 1.0)), 1.0)
	return {
		"strength": strength * rarity * lerpf(0.76, 1.20, size_ratio),
		"maximum_stamina": maximum_stamina(stamina) * rarity * lerpf(0.78, 1.20, size_ratio),
		"size_ratio": size_ratio,
	}

static func is_capture_ready(
	fish_exhausted: bool,
	landing_distance: float,
	capture_distance: float = CAPTURE_DISTANCE
) -> bool:
	return fish_exhausted and landing_distance <= capture_distance

static func maximum_stamina(fight_stamina: float) -> float:
	return 30.0 + float(fight_stamina) * 5.0

static func configure_burst_recovery(behavior: Dictionary, specimen_strength: float, maximum_resistance: float) -> void:
	# Specimen strength already accounts for species, rarity and individual weight.
	behavior.burst_recovery_rate = maximum_resistance * (BURST_RECOVERY_BASE + specimen_strength * BURST_RECOVERY_PER_STRENGTH)

## Rates are fractions of maximum stamina per second, applied only to shore acts.
static func recovery_rate(size_class: int, rarity: String, size_ratio: float) -> float:
	if size_class == 3 or rarity == "legendary":
		return lerpf(0.009, 0.011, clampf(size_ratio, 0.0, 1.0))
	if size_class == 2 or rarity == "rare":
		return 0.007
	if size_class == 1 or rarity == "uncommon":
		return 0.005
	return 0.003

## Bound pressure by time, including a slower final stretch above the warning level.
static func maximum_tension_after(start: float, delta: float, line_strength: float, behavior: Dictionary) -> float:
	if not behavior.has("tension_low_rate"):
		return line_strength
	var low_rate := line_strength * float(behavior.get("tension_low_rate"))
	var high_rate := line_strength * float(behavior.get("tension_high_rate"))
	var threshold := line_strength * float(behavior.get("tension_threshold"))
	if start >= threshold:
		return minf(line_strength, start + high_rate * delta)
	var time_to_threshold := (threshold - start) / maxf(low_rate, 0.000001)
	if delta <= time_to_threshold:
		return minf(line_strength, start + low_rate * delta)
	return minf(line_strength, threshold + high_rate * (delta - time_to_threshold))

static func advance(
	delta: float,
	is_reeling: bool,
	fish_strength: float,
	line_strength: float,
	resistance_state: int,
	resistance_elapsed: float,
	line_tension: float,
	fish_stamina: float,
	fish_max_stamina: float,
	continuous_no_reel_time: float,
	behavior: Dictionary = {},
	tension_multiplier: float = 1.0,
	maximum_tension_gain_per_second: float = INF
) -> Dictionary:
	if is_reeling:
		continuous_no_reel_time = 0.0
	else:
		continuous_no_reel_time += maxf(delta, 0.0)
	# Integrate each phase separately: a frame crossing a phase boundary must
	# spend only its actual remaining time at the old tension/stamina rates.
	var remaining := maxf(delta, 0.0)
	while remaining > 0.0000001:
		if fish_stamina <= STAMINA_EXHAUSTION_EPSILON:
			if not is_reeling:
				line_tension -= RELEASE_TENSION_RATE * remaining
			break
		var duration := float(behavior.get("duration", _resistance_duration(resistance_state)))
		var step := minf(remaining, maxf(duration - resistance_elapsed, 0.0))
		var opportunity := resistance_state == ResistanceState.OPPORTUNITY
		var burst_recovery_rate := float(behavior.get("burst_recovery_rate", 0.0))
		var recovering_during_burst := not opportunity and burst_recovery_rate > 0.0
		if is_reeling:
			var stamina_rate := OPPORTUNITY_STAMINA_RATE if opportunity else RESISTING_STAMINA_RATE
			var time_to_exhaustion := INF if recovering_during_burst else (fish_stamina - STAMINA_EXHAUSTION_EPSILON) / stamina_rate
			step = minf(step, time_to_exhaustion)
			var intensity := float(behavior.get("intensity", 1.0))
			# Integrate a smooth surge exactly, independent of frame rate.
			var pressure_time := step
			if not opportunity and not behavior.is_empty():
				var omega := TAU / duration
				pressure_time = 1.25 * step - 0.25 / omega * (sin(omega * (resistance_elapsed + step)) - sin(omega * resistance_elapsed))
			var tension_gain := fish_strength * (OPPORTUNITY_TENSION_FACTOR if opportunity else RESISTING_TENSION_FACTOR) * pressure_time * intensity * maxf(tension_multiplier, 0.0)
			var capped_gain := minf(tension_gain, maxf(maximum_tension_gain_per_second, 0.0) * step)
			line_tension = minf(line_tension + capped_gain, maximum_tension_after(line_tension, step, line_strength, behavior))
			if not recovering_during_burst:
				fish_stamina = 0.0 if step >= time_to_exhaustion else fish_stamina - stamina_rate * step
		else:
			line_tension -= RELEASE_TENSION_RATE * step
			if not recovering_during_burst and fish_stamina > STAMINA_EXHAUSTION_EPSILON and behavior.has("recovery_remaining"):
				var gain := minf(fish_max_stamina * float(behavior.get("recovery_rate", 0.0)) * step, float(behavior.recovery_remaining))
				gain = minf(gain, maxf(fish_max_stamina - fish_stamina, 0.0))
				fish_stamina += gain
				behavior.recovery_remaining = maxf(0.0, float(behavior.recovery_remaining) - gain)
		# During a burst the fish regains stamina up to its initial maximum.
		if recovering_during_burst and fish_stamina > STAMINA_EXHAUSTION_EPSILON:
			fish_stamina += burst_recovery_rate * step
		line_tension = clampf(line_tension, 0.0, line_strength)
		fish_stamina = clampf(fish_stamina, 0.0, fish_max_stamina)
		resistance_elapsed += step
		remaining -= step
		if resistance_elapsed >= duration - 0.0000001:
			resistance_elapsed = maxf(resistance_elapsed - duration, 0.0)
			resistance_state = ResistanceState.RESISTING if resistance_state == ResistanceState.OPPORTUNITY else ResistanceState.OPPORTUNITY
			if not behavior.is_empty():
				_roll_phase(behavior, resistance_state)
		if line_tension >= line_strength:
			break

	line_tension = clampf(line_tension, 0.0, line_strength)
	fish_stamina = clampf(fish_stamina, 0.0, fish_max_stamina)
	var exhausted := fish_stamina <= STAMINA_EXHAUSTION_EPSILON
	if exhausted:
		fish_stamina = 0.0
	return {
		"resistance_state": resistance_state,
		"resistance_elapsed": resistance_elapsed,
		"line_tension": line_tension,
		"fish_stamina": fish_stamina,
		"continuous_no_reel_time": continuous_no_reel_time,
		"exhausted": exhausted,
		"line_broken": line_tension >= line_strength,
		"escaped": continuous_no_reel_time >= ESCAPE_NO_REEL_DURATION,
	}

static func _resistance_duration(resistance_state: int) -> float:
	if resistance_state == ResistanceState.OPPORTUNITY:
		return OPPORTUNITY_DURATION
	return RESISTING_DURATION

static func capture_bar_remaining(
	fish_stamina: float, fish_max_stamina: float, fight_initial_capture_distance: float,
	capture_distance: float,
	exhausted: bool
) -> float:
	if exhausted and capture_distance <= CAPTURE_DISTANCE:
		return 0.0
	var stamina_remaining_ratio := clampf(
		fish_stamina
			/ maxf(
				fish_max_stamina,
				STAMINA_EXHAUSTION_EPSILON
			),
		0.0,
		1.0
	)
	var distance_remaining_ratio := clampf(
		(capture_distance - CAPTURE_DISTANCE)
			/ fight_initial_capture_distance,
		0.0,
		1.0
	)
	# Both parts must reach zero, while stamina progress remains visible even
	# when a strong fish is still far from the rod.
	var remaining_ratio := 0.70 * stamina_remaining_ratio + 0.30 * distance_remaining_ratio
	var displayed_ratio := ceilf(
		remaining_ratio * 100.0
	) / 100.0
	return fish_max_stamina * displayed_ratio

