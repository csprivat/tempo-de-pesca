class_name FishingHookRules
extends RefCounted

## Input wins on the timeout frame, as in the validated Dique implementation.
static func resolve(elapsed: float, species_window_ms: float, equipment_window_ms: float, pressed: bool) -> StringName:
	if pressed:
		return &"fight"
	if elapsed >= maxf(species_window_ms, equipment_window_ms) / 1000.0:
		return &"miss"
	return &"waiting"
