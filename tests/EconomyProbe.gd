extends Node

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("ECONOMY_FAILED: " + message)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	for record: Dictionary in FishData.species:
		var id := String(record.id)
		var low := float(record.min_weight)
		var high := float(record.max_weight)
		var previous := 0
		for i in range(101):
			var price := FishData.calculate_price(id, lerpf(low, high, i / 100.0))
			check(price > 0 and price >= previous, "positive monotonic value: " + id)
			previous = price
		check(FishData.calculate_price(id, high) > FishData.calculate_price(id, low), "larger fish pay more: " + id)
	var rarities := ["carapicu", "pampo_galhudo", "traira", "tucunare"]
	var last := 0
	for id: String in rarities:
		var value := FishData.calculate_price(id, 1.0)
		check(value > last, "rarity premium at equal weight: " + id)
		last = value
	check(FishData.calculate_price("carapicu", 0.08) == 7, "smallest carapicu has meaningful value")
	check(FishData.calculate_price("carapicu", 0.15) == 8, "150g carapicu no longer pays one coin")
	check(FishData.calculate_price("tucunare", 5.0) == 82, "minimum legendary price respects progression")
	check(FishData.calculate_price("tucunare", 12.0) == 100, "maximum legendary cannot finance an advanced rod")
	check(FishData.calculate_price("tucunare", 12.0) * 5 < EquipmentRegistry.get_rod_entry("rod_purchasable_1").price, "five largest legendary fish do not skip first purchased rod")
	check(FishData.calculate_price("missing", 1.0) == 0, "unknown species rejected")
	for invalid: float in [0.0, -1.0, INF, NAN]:
		check(FishData.calculate_price("carapicu", invalid) == 0, "invalid weights rejected")
	GameState.reset_new_game()
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	GameState.add_fish_to_inventory("carapicu", 0.15)
	GameState.add_fish_to_inventory("pampo_galhudo", 0.4)
	GameState.add_fish_to_inventory("bagre_bandeira", 0.9)
	var expected := 8 + 18 + 28
	var ui: SharedRuntimeUI = scene.runtime_ui
	ui.toggle_shop()
	check(str(expected) in ui.inventory_value_label.text, "shop preview uses total sale value")
	check(ui.sell_all_fish(), "mixed catch sale succeeds")
	check(GameState.money == expected and GameState.fish_inventory.is_empty(), "sale credits exact total and consumes fish")
	check(not ui.sell_all_fish() and GameState.money == expected, "sale cannot pay twice")
	for bait: String in ["massa", "artificial"]:
		var price := int(GameState.BAIT_PRICES[bait])
		GameState.money = price - 1
		ui._refresh_shop()
		var button: Button = ui.dough_button if bait == "massa" else ui.artificial_button
		check(str(price) in button.text, "shop displays configured unlock price: " + bait)
		ui._on_bait_button_pressed(bait)
		check(not GameState.has_bait(bait) and GameState.money == price - 1, "insufficient funds do not purchase: " + bait)
		GameState.money = price
		ui._on_bait_button_pressed(bait)
		check(GameState.has_bait(bait) and GameState.money == 0, "exact price unlocks permanently: " + bait)
		ui._on_bait_button_pressed(bait)
		check(GameState.has_bait(bait) and GameState.money == 0, "owned bait cannot charge again: " + bait)
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	print("ECONOMY_OK" if failures == 0 else "ECONOMY_FAILED")
	get_tree().quit(0 if failures == 0 else 1)
