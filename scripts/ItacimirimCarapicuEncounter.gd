class_name ItacimirimCarapicuEncounter
extends ShoreFishingEncounter

## Compatibility adapter: defaults in the shared shore encounter preserve ACT II.
func _story_bagre_is_armed() -> bool:
	return is_story_trophy_armed()
