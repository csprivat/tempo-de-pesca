extends Node

class FailedSave:
	extends Node
	func save_game() -> bool:
		return false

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
		var fish := (load("res://scenes/Fish.tscn") as PackedScene).instantiate() as FishAI
		var initialized := fish.set_species(record)
		check(initialized, "size data initializes a specimen: " + id)
		if initialized:
			fish.force_size_class(FishAI.SizeClass.SMALL)
			var ordinary_length := fish.individual_length_cm
			fish.force_size_class(FishAI.SizeClass.TROPHY)
			check(fish.individual_length_cm >= float(record.length_range_cm[0]) and fish.individual_length_cm <= float(record.length_range_cm[1]), "trophy fits the species range: " + id)
			check_specimen_measurements(fish, record, id)
			check(fish.individual_length_cm > ordinary_length, "larger size class increases specimen length: " + id)
		fish.free()
		var previous := 0
		for i in range(101):
			var weight := FishAI.weight_from_length(record, lerpf(10.0, 125.0, i / 100.0))
			var price := FishData.calculate_price(id, weight)
			check(price > 0 and price >= previous, "positive monotonic value: " + id)
			previous = price
		check(previous > FishData.calculate_price(id, FishAI.weight_from_length(record, 10.0)), "larger fish pay more: " + id)
	var specimen := FishData.get_species("corre_costa")
	var original_rarity: String = specimen.rarity
	var last := 0
	for rarity: String in ["common", "uncommon", "rare", "legendary"]:
		specimen.rarity = rarity
		var value := FishData.calculate_price("corre_costa", 2.0)
		check(value > last, "rarity premium for same species tariff and weight: " + rarity)
		last = value
	specimen.rarity = original_rarity
	check(FishData.calculate_price("carapicu", 1.0) == 23 and FishData.calculate_price("corre_costa", 1.0) == 21, "same weight and rarity use each species' tariff")
	check(FishData.calculate_price("tilapia", 0.074) == 7, "small Dique catches still fund the first bait")
	check(FishData.calculate_price("tambaqui", 0.56) == 28, "Dique baseline to the artificial lure stays reachable")
	check(FishData.calculate_price("corre_costa", 2.72) == 41, "Itacimirim reference catch applies reduced marginal value")
	check(FishData.calculate_price("tucunare", 18.23) * 5 < EquipmentRegistry.get_rod_entry("rod_purchasable_1").price, "five large Pituaçu catches do not skip the first rod")
	check(FishData.calculate_price("missing", 1.0) == 0, "unknown species rejected")
	for invalid: float in [0.0, -1.0, INF, NAN]:
		check(FishData.calculate_price("carapicu", invalid) == 0, "invalid weights rejected")
	GameState.reset_new_game()
	for region_bait: String in EquipmentRegistry.REGIONAL_BAIT_IDS:
		check(not GameState.is_bait_offered(region_bait), "regional offers stay locked at the start")
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	GameState.add_fish_to_inventory("carapicu", 0.15)
	GameState.add_fish_to_inventory("pampo_galhudo", 0.4)
	GameState.add_fish_to_inventory("bagre_bandeira", 0.9)
	var expected := 3 + 9 + 24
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
		var button: Button = ui._bait_buttons[bait]
		check(str(price) in button.text, "shop displays configured unlock price: " + bait)
		ui._on_bait_button_pressed(bait)
		check(not GameState.has_bait(bait) and GameState.money == price - 1, "insufficient funds do not purchase: " + bait)
		GameState.money = price
		ui._on_bait_button_pressed(bait)
		check(GameState.has_bait(bait) and GameState.money == 0, "exact price unlocks permanently: " + bait)
		ui._on_bait_button_pressed(bait)
		check(GameState.has_bait(bait) and GameState.money == 0, "owned bait cannot charge again: " + bait)
	_test_regional_offers(ui)
	for bait: String in ["camarao", "sardinha"]:
		GameState.money = int(GameState.BAIT_PRICES[bait])
		ui._refresh_shop()
		var previous := GameState.current_bait
		ui._bait_buttons[bait].pressed.emit()
		check(GameState.has_bait(bait) and GameState.money == 0 and GameState.current_bait == previous, "purchase preserves equipped bait: " + bait)
		ui._bait_buttons[bait].pressed.emit()
		check(GameState.money == 0 and GameState.current_bait == bait, "coastal bait purchases and equips: " + bait)
		check(SaveManager.load_game() and GameState.has_bait(bait) and GameState.current_bait == bait, "coastal bait persists: " + bait)
	_test_regional_lure_motion()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	print("ECONOMY_OK" if failures == 0 else "ECONOMY_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func check_specimen_measurements(fish: FishAI, record: Dictionary, id: String) -> void:
	var measured_length := fish._swim_body_width_source * absf(fish.sprite.scale.x) * FishAI.CENTIMETERS_PER_WORLD_PIXEL
	check(is_equal_approx(fish.individual_length_cm, measured_length), "visible body matches recorded length: " + id)
	check(is_equal_approx(fish.individual_weight, FishAI.weight_from_length(record, measured_length)), "weight follows measured length: " + id)

func _test_regional_offers(ui: SharedRuntimeUI) -> void:
	var coastal := EquipmentRegistry.BAIT_COASTAL_PLUG_ID
	var bottom := EquipmentRegistry.BAIT_BOTTOM_LURE_ID
	var buttons := ui._bait_buttons
	GameState.money = 800
	ui._refresh_shop()
	check(not buttons[coastal].disabled and buttons[bottom].disabled, "coastal offer unlocks with Itacimirim")
	ui._on_bait_button_pressed(bottom)
	check(GameState.money == 800 and not GameState.has_bait(bottom), "locked regional offer cannot charge")
	var save_manager := ui._save_manager
	var failed_save := FailedSave.new()
	ui._save_manager = failed_save
	ui._on_bait_button_pressed(coastal)
	check(GameState.money == 800 and not GameState.has_bait(coastal) and GameState.current_bait == "artificial", "failed regional sale rolls back coins, ownership and equipment")
	ui._save_manager = save_manager
	failed_save.free()
	ui._refresh_shop()
	buttons[coastal].pressed.emit()
	check(GameState.money == 450 and GameState.has_bait(coastal) and GameState.current_bait == "artificial", "purchase only unlocks coastal lure")
	buttons[coastal].pressed.emit()
	check(GameState.money == 450 and GameState.has_bait(coastal) and GameState.current_bait == coastal, "coastal offer costs 350 and equips")
	GameState.complete_act("act_2")
	ui._refresh_shop()
	check(not buttons[bottom].disabled, "bottom lure can be bought when Pituaçu unlocks")
	buttons[bottom].pressed.emit()
	check(GameState.money == 0 and GameState.has_bait(bottom) and GameState.current_bait == coastal, "purchase only unlocks bottom lure")
	buttons[bottom].pressed.emit()
	check(GameState.money == 0 and GameState.has_bait(bottom) and GameState.current_bait == bottom, "bottom lure costs 450 and equips")
	check(SaveManager.load_game() and GameState.has_bait(bottom) and GameState.current_bait == bottom, "regional lure purchase survives reload")
	ui._on_bait_button_pressed(coastal)
	check(GameState.money == 0 and GameState.current_bait == coastal and GameState.has_bait("artificial"), "switching to an owned plug is free")

func _test_regional_lure_motion() -> void:
	var coastal := EquipmentRegistry.BAIT_COASTAL_PLUG_ID
	var bottom := EquipmentRegistry.BAIT_BOTTOM_LURE_ID
	var legacy_depth := _lure_depth_after_second("artificial", false)
	check(_lure_depth_after_second(coastal, false) < legacy_depth - 10.0, "coastal plug stays higher through a pause")
	check(_lure_depth_after_second(bottom, false) > legacy_depth + 25.0, "bottom lure reaches deeper water sooner")
	check(_lure_depth_after_second(bottom, true) > _lure_depth_after_second("artificial", true) + 20.0, "bottom lure rises more slowly on retrieve")
	var near_floor_y := 535.0
	var passive_depth := _lure_depth_after_second(bottom, false, near_floor_y)
	check(passive_depth > near_floor_y and passive_depth < _lure_depth_after_second("artificial", false, near_floor_y), "bottom lure slows its passive descent near the floor")
	check(_lure_depth_after_second(bottom, false, near_floor_y, 1.0) > passive_depth + 30.0, "manual sinking still takes the bottom lure deeper")

func _lure_depth_after_second(bait_id: String, reel: bool, initial_y: float = 220.0, depth_input: float = 0.0) -> float:
	var position := Vector2(240.0, initial_y)
	var velocity := Vector2.ZERO
	for tick in range(60):
		var step := FishingWaitBaitMotionModel.advance(
			position, velocity, 1.0 / 60.0, reel, depth_input, bait_id, 240.0,
			Vector2(0, -60), Rect2(0, 0, 600, 600), reel, reel
		)
		position = step.position
		velocity = step.velocity
	return position.y
