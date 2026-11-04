class_name FishingHookRules
extends RefCounted

## A new reel press is also a deliberate hook response on a controller.
static func hook_just_pressed() -> bool:
	return Input.is_action_just_pressed(&"fisgar") or Input.is_action_just_pressed(&"recolher")

## Input wins on the timeout frame, as in the validated Dique implementation.
static func resolve(elapsed: float, species_window_ms: float, equipment_window_ms: float, pressed: bool) -> StringName:
	if pressed:
		return &"fight"
	if elapsed >= maxf(species_window_ms, equipment_window_ms) / 1000.0:
		return &"miss"
	return &"waiting"
