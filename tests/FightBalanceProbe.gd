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
			var weight := lerpf(float(species.min_weight), float(species.max_weight), ratio)
			var profile := FishingFightRules.specimen_profile(species, weight)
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
	var trophy := FishingFightRules.specimen_profile(strong_species, float(strong_species.max_weight))
	for line: float in [40.0, 65.0, 100.0]:
		var skilled := simulate(trophy, line, true, "traira")
		check(skilled.success and skilled.time < 60.0, "largest story trophy remains beatable with line " + str(line))
		check(not simulate(trophy, line, false, "traira").success, "continuous reeling loses even with line " + str(line))
		print("FIGHT_TROPHY line=%d exhaustion_seconds=%.2f" % [line, skilled.time])
	_test_frame_partition()
	_test_recovery()
	await _test_production_profiles()
	print("FIGHT_BALANCE combinations=%d longest_regular_exhaustion=%.2fs" % [combinations, longest])
	print("FIGHT_BALANCE_OK" if failures == 0 else "FIGHT_BALANCE_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func simulate(profile: Dictionary, line: float, skilled: bool, species_id: String = "") -> Dictionary:
	var behavior := FishingFightRules.new_behavior(12345, species_id)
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
	var heavy_profile := FishingFightRules.specimen_profile(tambaqui, float(tambaqui.max_weight))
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
	var tucunare := load("res://scenes/Fish.tscn").instantiate() as FishAI
	check(tucunare.set_species(FishData.get_species("tucunare").duplicate(true)), "tucunaré initialized")
	dique.add_child(tucunare)
	dique._hooked_fish = tucunare
	dique._setup_fight()
	check(float(dique.fight_behavior.get("tension_high_rate", 0.0)) == 0.10, "Dique tucunaré uses reaction limit")
	check(FishingFightRules.maximum_tension_after(32.0, 0.5, 40.0, dique.fight_behavior) <= 34.01, "jump and reel share the high-tension limit")
	tucunare.global_position = dique.rod_tip.global_position + Vector2(500.0, 150.0)
	dique.fish_stamina = dique.fish_max_stamina * 0.5
	dique._refresh_fight_meters()
	var halfway_progress: float = dique.fight_hud.fish_stamina_bar.value
	check(halfway_progress > 0.0 and halfway_progress < dique.fish_max_stamina, "tucunaré capture progress falls while fish remains distant")
	dique.fish_stamina = 0.0
	dique.fish_is_exhausted = true
	dique._refresh_fight_meters()
	check(dique.fight_hud.fish_stamina_bar.value > 0.0, "capture progress stays visible until exhausted tucunaré is retrieved")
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
		var profile := encounter.selected_fish.get_fight_profile()
		check(is_equal_approx(encounter.fish_fight_strength, float(profile.strength)) and is_equal_approx(encounter.fish_max_stamina, float(profile.maximum_stamina)), "shore consumer shares specimen calculation " + path)
		scene.queue_free()
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
