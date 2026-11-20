extends SceneTree

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/fish.json"))
	for species: Dictionary in data.species:
		var fish = load("res://scenes/Fish.tscn").instantiate()
		check(fish.set_species(species), "species initializes")
		root.add_child(fish)
		check(fish.sprite.sprite_frames.get_frame_count(&"swim") == 25, "25 swim frames")
		check(fish.sprite.sprite_frames.get_frame_count(&"fight") == 25, "25 fight frames")
		fish.state = FishAI.State.BITING
		fish._sync_animation()
		check(fish.sprite.animation == &"fight", "bite starts fight animation")
		fish.get_hooked()
		check(fish.sprite.animation == &"fight", "hook retains fight")
		fish.release_from_hook()
		check(fish.sprite.animation == &"swim", "release restores swimming")
		# Body alignment can require a short step opposite the mouth direction.
		var proxy := Node2D.new()
		root.add_child(proxy)
		fish.global_position = Vector2(100.0, 100.0)
		fish.set_facing_left(false)
		proxy.global_position = Vector2(70.0, 100.0)
		fish.become_interested(proxy)
		fish.set_interest_contact(fish.get_mouth_anchor_global_position())
		fish._interested_behavior(0.1)
		check(is_equal_approx(fish.global_position.x, 100.0) and not fish.sprite.flip_h and fish.is_biting(), "nearby bait bites without reversing")
		fish.get_hooked()
		fish.global_position = Vector2(100.0, 560.0)
		var jump_behavior := FishingFightRules.new_behavior(12)
		var jumped := false
		for attempt in range(30):
			fish.jump_cooldown = 0.0
			fish.advance_fight_jump(0.016, 540.0, false, jump_behavior)
			fish.advance_fight_jump(0.24, 540.0, true, jump_behavior)
			if fish.jump_elapsed >= 0.0:
				jumped = true
				break
		check(jumped == (species.id == "tucunare"), "only tucunaré jumps")
		if jumped:
			check(fish.sprite.position.y < -20.0 and fish.get_mouth_anchor_global_position().y < 540.0, "jump emerges above surface and line follows mouth")
			fish.advance_fight_jump(1.0, 540.0, false, jump_behavior)
			check(fish.sprite.position == Vector2.ZERO and fish.jump_elapsed < 0.0, "jump lands and resets")
		proxy.free()
		fish.free()
	for seed_value in range(40):
		var whole := integrate(seed_value, 1)
		for fps in [30, 60, 120]:
			var split := integrate(seed_value, fps * 12)
			check(absf(whole.line_tension - split.line_tension) < 0.01, "random pressure frame independence")
			check(absf(whole.fish_stamina - split.fish_stamina) < 0.01, "random stamina frame independence")
	check(not is_equal_approx(integrate(1, 720).line_tension, integrate(2, 720).line_tension), "different captures have different pressure")
	for species_id in ["corre_costa", "pampo_galhudo", "bagre_bandeira", "traira"]:
		for seed_value in range(10):
			var whole := integrate(seed_value, 1, species_id)
			for fps in [30, 60, 120]:
				var split := integrate(seed_value, fps * 12, species_id)
				check(absf(whole.line_tension - split.line_tension) < 0.01, species_id + " pressure frame independence")
				check(absf(whole.fish_stamina - split.fish_stamina) < 0.01, species_id + " stamina frame independence")
			var temperament := FishingFightRules.new_behavior(seed_value, species_id)
			var opening := float(temperament.duration)
			FishingFightRules._roll_phase(temperament, FishingFightRules.ResistanceState.RESISTING)
			if species_id == "corre_costa":
				check(opening <= 1.05 and temperament.duration <= 0.95, "corre-costa short frequent movements")
			elif species_id == "bagre_bandeira":
				check(temperament.duration >= 1.65 and temperament.intensity <= 1.35, "bagre sustained pressure")
			else:
				check(opening > temperament.duration and temperament.intensity >= 1.65, species_id + " burst followed by recovery window")
	var behavior := FishingFightRules.new_behavior(12)
	behavior.duration = 1.5
	behavior.intensity = 1.4
	var fight := FishingFightRules.advance(0.5, true, 8.0, 40.0, 1, 0.0, 20.0, 80.0, 80.0, 0.0, behavior)
	var calm := FishingFightRules.advance(0.5, true, 8.0, 40.0, 0, 0.0, 20.0, 80.0, 80.0, 0.0)
	check(fight.line_broken and not calm.line_broken, "surge increases actual line break risk")
	var release := FishingFightRules.advance(0.5, false, 8.0, 40.0, 1, 0.0, 35.0, 80.0, 80.0, 0.0, behavior)
	check(release.line_tension < 35.0 and not release.line_broken, "release provides counterplay")
	print("FISH_FIGHT_RANDOM_OK" if failures == 0 else "FISH_FIGHT_RANDOM_FAILED")
	quit(0 if failures == 0 else 1)

func integrate(seed_value: int, ticks: int, species_id: String = "") -> Dictionary:
	var behavior := FishingFightRules.new_behavior(seed_value, species_id)
	var result := {"resistance_state": 0, "resistance_elapsed": 0.0, "line_tension": 0.0, "fish_stamina": 1000.0}
	for tick in range(ticks):
		result = FishingFightRules.advance(12.0 / ticks, true, 8.0, 10000.0, result.resistance_state, result.resistance_elapsed, result.line_tension, result.fish_stamina, 1000.0, 0.0, behavior)
	return result
