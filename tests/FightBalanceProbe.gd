extends Node

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FIGHT_BALANCE_FAILED: " + message)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	var combinations := 0
	var longest := 0.0
	for species: Dictionary in FishData.species:
		var last_strength := 0.0
		var last_stamina := 0.0
		for ratio: float in [0.0, 0.15, 0.5, 0.85, 1.0]:
			var profile := FishingFightRules.specimen_profile(species, ratio)
			check(profile.strength > last_strength and profile.maximum_stamina > last_stamina, "continuous size progression " + String(species.id))
			last_strength = profile.strength
			last_stamina = profile.maximum_stamina
			var previous_time := INF
			for line: float in [40.0, 65.0, 100.0]:
				var result := simulate(profile, line, true, String(species.id))
				check(result.success, "skillful base equipment can exhaust " + String(species.id))
				check(result.time <= previous_time + 0.02, "better rods do not prolong the same fight " + String(species.id))
				previous_time = result.time
				longest = maxf(longest, result.time)
				combinations += 1
	var baseline := FishData.get_species("tilapia").duplicate(true)
	var previous := 0.0
	for rarity: String in ["common", "uncommon", "rare", "legendary"]:
		baseline.rarity = rarity
		var profile := FishingFightRules.specimen_profile(baseline, 1.0)
		check(profile.strength > previous, "rarity increases pressure for equal species parameters and size")
		previous = profile.strength
	var default_profile := FishingFightRules.specimen_profile(baseline, NAN)
	check(is_finite(default_profile.strength), "invalid weight safely uses medium size")
	var strong_species := FishData.get_species("traira").duplicate(true)
	strong_species.fight_strength = 14
	strong_species.fight_stamina = 14
	var trophy := FishingFightRules.specimen_profile(strong_species, 1.0)
	for line: float in [40.0, 65.0, 100.0]:
		var skilled := simulate(trophy, line, true, "traira")
		check(skilled.success and skilled.time < 60.0, "largest story trophy remains beatable with line " + str(line))
		check(not simulate(trophy, line, false, "traira").success, "continuous reeling loses even with line " + str(line))
		print("FIGHT_TROPHY line=%d exhaustion_seconds=%.2f" % [line, skilled.time])
	_test_frame_partition()
	_test_recovery()
	_test_burst_recovery()
	_test_exhausted_retrieval()
	await _test_production_profiles()
	print("FIGHT_BALANCE combinations=%d longest_regular_exhaustion=%.2fs" % [combinations, longest])
	print("FIGHT_BALANCE_OK" if failures == 0 else "FIGHT_BALANCE_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func _test_burst_recovery() -> void:
	var tilapia := FishData.get_species("tilapia")
	var tucunare := FishData.get_species("tucunare")
	var previous_ratio := 0.5
	for profile: Dictionary in [
		FishingFightRules.specimen_profile(tilapia, 0.0),
		FishingFightRules.specimen_profile(tilapia, 1.0),
		FishingFightRules.specimen_profile(tucunare, 1.0),
	]:
		var behavior := FishingFightRules.new_behavior(4)
		FishingFightRules.configure_burst_recovery(behavior, float(profile.strength), float(profile.maximum_stamina))
		behavior.duration = 1.5
		var maximum := float(profile.maximum_stamina)
		var result := FishingFightRules.advance(0.5, true, float(profile.strength), 1000.0, 1, 0.0, 0.0, maximum * 0.5, maximum, 0.0, behavior)
		var ratio := float(result.fish_stamina) / maximum
		check(ratio > previous_ratio, "visible burst recovery increases with species and specimen weight")
		previous_ratio = ratio
	var behavior := FishingFightRules.new_behavior(4)
	FishingFightRules.configure_burst_recovery(behavior, 10.0, 100.0)
	behavior.duration = 1.5
	var capped := FishingFightRules.advance(0.5, false, 10.0, 1000.0, 1, 0.0, 20.0, 99.9, 100.0, 0.0, behavior)
	check(capped.fish_stamina == 100.0 and capped.line_tension == 10.0, "recovery is capped and releasing relieves the line")
	var depleted := FishingFightRules.advance(0.5, true, 10.0, 1000.0, 0, 0.0, 0.0, 50.0, 100.0, 0.0, behavior)
	check(depleted.fish_stamina == 44.0, "reeling during an opportunity depletes the bar")
	var exhausted := FishingFightRules.advance(0.5, true, 10.0, 1000.0, 1, 0.0, 0.0, 0.0, 100.0, 0.0, behavior)
	check(exhausted.exhausted and exhausted.fish_stamina == 0.0, "exhausted fish cannot regain resistance")

func _test_exhausted_retrieval() -> void:
	var behavior := FishingFightRules.new_behavior(12)
	behavior.duration = 1.5
	behavior.intensity = 1.0
	var crossing := FishingFightRules.advance(0.5, true, 10.0, 100.0, 0, 0.0, 20.0, 1.21, 100.0, 0.0, behavior)
	check(crossing.exhausted and is_equal_approx(float(crossing.line_tension), 22.0), "line pressure stops at the exact exhaustion time")
	var exhausted := FishingFightRules.advance(0.5, true, 10.0, 100.0, 1, 0.0, 80.0, 0.0, 100.0, 0.0, behavior)
	check(exhausted.line_tension == 80.0 and exhausted.resistance_elapsed == 0.0, "reeling a tired fish adds no pressure or new bursts")
	var released := FishingFightRules.advance(1.0, false, 10.0, 100.0, 1, 0.0, 80.0, 0.0, 100.0, 0.0, behavior)
	check(not released.escaped and released.line_tension == 60.0, "releasing still relieves existing tension after exhaustion")
	var no_bias := func(_point: Vector2) -> Vector2: return Vector2.ZERO
	var unbounded := func(_point: Vector2, displacement: Vector2) -> Vector2: return displacement
	var fish_position := Vector2(260.0, 120.0)
	var residual_burst := Vector2(40.0, 20.0)
	var idle := FishingFightMotionModel.advance(0.1, false, 10.0, 100.0, 100.0, Vector2.ZERO, fish_position, 0.0, 80.0, true, 1, 2.0, 1.35, residual_burst, false, no_bias, unbounded)
	var reel := FishingFightMotionModel.advance(0.1, true, 10.0, 100.0, 100.0, Vector2.ZERO, fish_position, 0.0, 80.0, true, 1, 2.0, 1.35, residual_burst, false, no_bias, unbounded)
	var movement: Vector2 = reel.position - fish_position
	check(idle.position == fish_position and idle.velocity == Vector2.ZERO, "exhaustion cancels outward momentum")
	check(movement.dot(fish_position) < 0.0 and absf(movement.cross(fish_position)) < 0.01, "exhausted retrieval is directly inward without thrashing")

func simulate(profile: Dictionary, line: float, skilled: bool, species_id: String = "", seed_value: int = 12345) -> Dictionary:
	var behavior := FishingFightRules.new_behavior(seed_value, species_id)
	FishingFightRules.configure_burst_recovery(behavior, float(profile.strength), float(profile.maximum_stamina))
	behavior.recovery_rate = 0.011
	behavior.recovery_remaining = float(profile.maximum_stamina) * FishingFightRules.RECOVERY_BUDGET_RATIO
	var tension := 0.0
	var stamina := float(profile.maximum_stamina)
	var state := FishingFightRules.ResistanceState.OPPORTUNITY
	var elapsed := 0.0
	var no_reel := 0.0
	for tick in range(7200):
		var reel := true
		if skilled:
			reel = state == FishingFightRules.ResistanceState.OPPORTUNITY and tension < line * 0.6
		var result := FishingFightRules.advance(1.0 / 60.0, reel, float(profile.strength), line, state, elapsed, tension, stamina, float(profile.maximum_stamina), no_reel, behavior)
		state = int(result.resistance_state)
		elapsed = float(result.resistance_elapsed)
		tension = float(result.line_tension)
		stamina = float(result.fish_stamina)
		no_reel = float(result.continuous_no_reel_time)
		if result.line_broken or result.escaped:
			return {"success": false, "time": (tick + 1) / 60.0}
		if result.exhausted:
			return {"success": true, "time": (tick + 1) / 60.0}
	return {"success": false, "time": 120.0}

func _test_recovery() -> void:
	check(is_equal_approx(FishingFightRules.recovery_rate(0, "common", 0.0), 0.003), "small common recovery")
	check(is_equal_approx(FishingFightRules.recovery_rate(1, "common", 0.5), 0.005), "medium recovery")
	check(is_equal_approx(FishingFightRules.recovery_rate(2, "rare", 0.8), 0.007), "large or rare recovery")
	check(is_equal_approx(FishingFightRules.recovery_rate(3, "common", 0.0), 0.009) and is_equal_approx(FishingFightRules.recovery_rate(3, "legendary", 1.0), 0.011), "trophy recovery range")
	var behavior := FishingFightRules.new_behavior(2)
	behavior.recovery_rate = 0.011
	behavior.recovery_remaining = 25.0
	var result := FishingFightRules.advance(2.0, false, 5.0, 100.0, 0, 0.0, 20.0, 50.0, 100.0, 0.0, behavior)
	check(absf(float(result.fish_stamina) - 52.2) < 0.001, "released line recovers smoothly at configured rate")
	var exhausted := FishingFightRules.advance(1.0, false, 5.0, 100.0, 0, 0.0, 0.0, 0.0, 100.0, 0.0, behavior)
	check(exhausted.exhausted and exhausted.fish_stamina == 0.0, "exhaustion remains final")
	behavior.recovery_remaining = 0.5
	var bounded := FishingFightRules.advance(1.0, false, 5.0, 100.0, 0, 0.0, 0.0, 50.0, 100.0, 0.0, behavior)
	check(is_equal_approx(float(bounded.fish_stamina), 50.5) and is_zero_approx(float(behavior.recovery_remaining)), "total recovery budget is bounded")

func _test_frame_partition() -> void:
	var whole := FishingFightRules.advance(5.6, true, 6.0, 1000.0, 0, 0.0, 0.0, 200.0, 200.0, 0.0)
	check(is_equal_approx(float(whole.line_tension), 88.8) and is_equal_approx(float(whole.fish_stamina), 156.8), "phase boundary uses exact elapsed time")
	for fps in [30, 60, 120]:
		var step: Dictionary = {"resistance_state": 0, "resistance_elapsed": 0.0, "line_tension": 0.0, "fish_stamina": 200.0, "continuous_no_reel_time": 0.0}
		for tick in range(int(5.6 * fps)):
			step = FishingFightRules.advance(1.0 / fps, true, 6.0, 1000.0, int(step.resistance_state), float(step.resistance_elapsed), float(step.line_tension), float(step.fish_stamina), 200.0, 0.0)
		check(absf(float(step.line_tension) - float(whole.line_tension)) < 0.001 and absf(float(step.fish_stamina) - float(whole.fish_stamina)) < 0.001, "same pressure and stamina at %d FPS" % fps)
	var escaping := FishingFightRules.advance(4.0, false, 6.0, 40.0, 0, 0.0, 30.0, 50.0, 50.0, 0.0)
	check(escaping.escaped and escaping.line_tension == 0.0, "release relieves tension but prolonged inactivity permits escape")
	var zero := FishingFightRules.advance(-1.0, false, 6.0, 40.0, 0, 0.0, 30.0, 50.0, 50.0, 0.0)
	check(zero.line_tension == 30.0 and zero.fish_stamina == 50.0, "negative delta cannot reverse a fight")

func _test_production_profiles() -> void:
	GameState.reset_new_game()
	var dique = load("res://scenes/FishingSpot.tscn").instantiate()
	get_tree().root.add_child(dique)
	get_tree().current_scene = dique
	await get_tree().process_frame
	var fish := load("res://scenes/Fish.tscn").instantiate() as FishAI
	check(fish.set_species(FishData.get_species("tilapia").duplicate(true)), "Dique specimen initialized")
	dique.add_child(fish)
	dique._hooked_fish = fish
	dique._setup_fight()
	check(is_equal_approx(dique._get_act_1_tension_multiplier(), 0.50), "first Act I fish has beginner tension")
	var beginner_pressure := FishingFightRules.advance(0.5, true, 5.0, 100.0, FishingFightRules.ResistanceState.RESISTING, 0.0, 0.0, 100.0, 100.0, 0.0, {}, dique._get_act_1_tension_multiplier())
	var standard_pressure := FishingFightRules.advance(0.5, true, 5.0, 100.0, FishingFightRules.ResistanceState.RESISTING, 0.0, 0.0, 100.0, 100.0, 0.0)
	check(is_equal_approx(beginner_pressure.line_tension, standard_pressure.line_tension * 0.5), "Act I tuning reduces actual line pressure")
	var tambaqui := FishData.get_species("tambaqui")
	var heavy_profile := FishingFightRules.specimen_profile(tambaqui, 1.0)
	var capped := FishingFightRules.advance(2.0, true, float(heavy_profile.strength), 40.0, FishingFightRules.ResistanceState.RESISTING, 0.0, 0.0, float(heavy_profile.maximum_stamina), float(heavy_profile.maximum_stamina), 0.0, FishingFightRules.new_behavior(4), 0.28, 40.0 * 0.27)
	check(capped.line_tension <= 21.61 and not capped.line_broken, "heavy tambaqui cannot fill the line in two seconds")
	var peak := FishingFightRules.new_behavior(19)
	peak.duration = 10.0
	peak.intensity = 1.85
	peak.tension_low_rate = 0.25
	peak.tension_high_rate = 0.10
	peak.tension_threshold = 0.70
	var danger := FishingFightRules.advance(1.0, true, 12.0, 40.0, FishingFightRules.ResistanceState.RESISTING, 0.0, 28.0, 200.0, 200.0, 0.0, peak, 0.82)
	check(danger.line_tension <= 32.01 and not danger.line_broken, "tucunaré leaves at least two seconds to react from 80 percent")
	var relieved := FishingFightRules.advance(0.5, false, 12.0, 40.0, FishingFightRules.ResistanceState.RESISTING, 1.0, float(danger.line_tension), 200.0, 200.0, 0.0, peak, 0.82)
	check(relieved.line_tension <= danger.line_tension - 9.99, "releasing the reel promptly relieves tucunaré pressure")
	check(is_equal_approx(dique.fish_fight_strength, float(fish.get_fight_profile().strength)) and is_equal_approx(dique.fish_max_stamina, float(fish.get_fight_profile().maximum_stamina)), "Dique consumes authoritative specimen profile")
	fish.global_position = dique.rod_tip.global_position + Vector2(180.0, 100.0)
	var expected_weight := fish.individual_weight
	var expected_length := fish.individual_length_cm
	dique._enter_phase(dique.Phase.FIGHT)
	for tick in range(7200):
		if dique.current_phase != dique.Phase.FIGHT:
			break
		var reel: bool = (dique.fight_resistance_state == 0 or dique.fish_is_exhausted) and dique.line_tension < GameState.get_line_strength() * 0.6
		if reel:
			Input.action_press("recolher")
		else:
			Input.action_release("recolher")
		dique._process_fight(1.0 / 60.0)
	Input.action_release("recolher")
	check(dique.current_phase == dique.Phase.CATCH and GameState.fish_inventory.size() == 1, "Dique fight reaches actual committed capture")
	if not GameState.fish_inventory.is_empty():
		check(is_equal_approx(float(GameState.fish_inventory.back().weight), expected_weight), "Dique inventory uses the measured weight")
	check(dique.capture_card._details.text == "%.2f kg · %.1f cm" % [expected_weight, expected_length], "Dique capture displays both specimen measurements")
	var tucunare := load("res://scenes/Fish.tscn").instantiate() as FishAI
	check(tucunare.set_species(FishData.get_species("tucunare").duplicate(true)), "tucunaré initialized")
	dique.add_child(tucunare)
	dique._hooked_fish = tucunare
	tucunare.get_hooked()
	dique._setup_fight()
	check(float(dique.fight_behavior.get("tension_high_rate", 0.0)) == 0.10, "Dique tucunaré uses reaction limit")
	check(FishingFightRules.maximum_tension_after(32.0, 0.5, 40.0, dique.fight_behavior) <= 34.01, "jump and reel share the high-tension limit")
	tucunare.global_position = dique.rod_tip.global_position + Vector2(500.0, 150.0)
	check(is_equal_approx(dique.fight_hud.fish_stamina_bar.value, dique.fish_max_stamina), "Dique fight starts with a full bar")
	dique.fish_stamina = dique.fish_max_stamina * 0.5
	dique._refresh_fight_meters()
	var halfway_progress: float = dique.fight_hud.fish_stamina_bar.value
	check(is_equal_approx(halfway_progress, dique.fish_max_stamina * 0.5), "tucunaré HUD shows remaining resistance before exhaustion")
	dique.fish_stamina = 0.0
	dique.fish_is_exhausted = true
	dique._refresh_fight_meters()
	check(dique.fight_hud.fish_stamina_bar.value > 0.0, "capture progress stays visible until exhausted tucunaré is retrieved")
	dique.set_physics_process(false)
	dique._process_fight(1.0 / 60.0)
	var tired_frame := tucunare.sprite.frame
	await get_tree().create_timer(0.55).timeout
	check(tucunare.sprite.animation == &"swim" and tucunare.sprite.frame != tired_frame, "Dique exhausted fish keeps animating across physics frames")
	tucunare.global_position = dique.rod_tip.global_position + Vector2(120.0, 0.0)
	dique._refresh_fight_meters()
	check(dique.fight_hud.fish_stamina_bar.value == 0.0 and dique._is_hooked_fish_capture_ready(), "tucunaré capture progress ends with actual catch eligibility")
	dique.queue_free()
	await get_tree().process_frame
	GameState.complete_act("act_1")
	GameState.complete_act("act_2")
	for path: String in ["res://scenes/Itacimirim.tscn", "res://scenes/Pituacu.tscn"]:
		var scene = load(path).instantiate()
		get_tree().root.add_child(scene)
		get_tree().current_scene = scene
		await get_tree().process_frame
		await get_tree().process_frame
		var encounter: ShoreFishingEncounter = scene.encounter
		encounter.selected_fish = encounter.fish_in_scene[0]
		encounter.begin_fight()
		check(is_equal_approx(encounter.fight_hud.fish_stamina_bar.value, encounter.fish_max_stamina), "shore fight starts with a full bar " + path)
		var profile := encounter.selected_fish.get_fight_profile()
		check(is_equal_approx(encounter.fish_fight_strength, float(profile.strength)) and is_equal_approx(encounter.fish_max_stamina, float(profile.maximum_stamina)), "shore consumer shares specimen calculation " + path)
		var tired_fish := encounter.selected_fish
		tired_fish.get_hooked()
		encounter.fish_stamina = 0.0
		encounter.process_fight(1.0 / 60.0)
		var previous_frame := tired_fish.sprite.frame
		await get_tree().create_timer(0.55).timeout
		check(tired_fish.sprite.animation == &"swim" and tired_fish.sprite.frame != previous_frame, "exhausted fish keeps animating across physics frames " + path)
		check(tired_fish.state == FishAI.State.HOOKED and encounter.fish_stamina == 0.0, "slow animation keeps exhausted fish hooked " + path)
		if path == "res://scenes/Itacimirim.tscn":
			_test_corre_costa_difficulty(encounter.population_configs["corre_costa"])
		scene.queue_free()
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout

func _test_corre_costa_difficulty(config: Dictionary) -> void:
	var species := FishData.get_species("corre_costa").duplicate(true)
	species.merge(config.get("fight_overrides", {}), true)
	var small := FishingFightRules.specimen_profile(species, 0.15)
	var large := FishingFightRules.specimen_profile(species, 0.85)
	for seed_value: int in [7, 42, 12345]:
		var small_result := simulate(small, 40.0, true, "corre_costa", seed_value)
		var large_result := simulate(large, 40.0, true, "corre_costa", seed_value)
		check(small_result.success and large_result.success and large_result.time >= small_result.time * 1.3, "Itacimirim large Corre-Costa takes longer than a small specimen with the starting rod")
		for line: float in [40.0, 65.0, 100.0]:
			check(not simulate(large, line, false, "corre_costa", seed_value).success, "holding the reel fails against a large Corre-Costa on line %.0f" % line)
