class_name FishingCatchTransaction
extends RefCounted

## Inventory first, act-specific progression second, persistence last.
## Presentation and narrative dispatch remain with the consumer.
static func commit(game_state: Node, save_manager: Node, species_id: String, weight: float, before_save: Callable = Callable()) -> Dictionary:
	var first_species: bool = not game_state.caught_fish.has(species_id)
	var catch_id: int = int(game_state.next_catch_id)
	# Never put this mutation inside assert(): release builds omit assertions.
	var committed: bool = game_state.add_fish_to_inventory(species_id, weight)
	if not committed:
		return {"committed": false, "saved": false, "catch_id": -1}
	if before_save.is_valid():
		before_save.call()
	var saved: bool = save_manager.save_game()
	if not saved:
		push_error("[FishingCatchTransaction] Falha ao salvar captura; progresso mantido em memória")
	return {"committed": true, "saved": saved, "catch_id": catch_id, "first_species": first_species}
