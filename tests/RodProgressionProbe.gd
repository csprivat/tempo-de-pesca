extends Node

class FailedSave:
	extends Node
	func save_game() -> bool:
		return false

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("RODS_FAILED: " + message)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	GameState.reset_new_game()
	check(GameState.get_line_strength() == 40.0, "unchanged starting equipment")
	GameState.money = 5000
	check(not GameState.purchase_rod("missing") and not GameState.purchase_rod("rod_fabio"), "unknown and gifted rods cannot be bought")
	check(GameState.money == 5000, "invalid purchases do not charge")
	GameState.complete_act("act_1")
	GameState.select_map_destination("itacimirim")
	var scene = load("res://scenes/Itacimirim.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await get_tree().process_frame
	await get_tree().process_frame
	var ui: SharedRuntimeUI = scene.runtime_ui
	check(ui._rod_buttons.size() == 3, "shop lists the story gift and both purchasable rods")
	ui._on_rod_button_pressed("rod_purchasable_1")
	check(not GameState.has_rod("rod_purchasable_1"), "closed shop rejects purchase")
	ui.toggle_shop()
	GameState.money = 599
	ui._on_rod_button_pressed("rod_purchasable_1")
	check(GameState.money == 599 and not GameState.has_rod("rod_purchasable_1"), "insufficient funds leave ownership intact")
	var failed_save := FailedSave.new()
	ui._save_manager = failed_save
	GameState.money = 600
	ui._on_rod_button_pressed("rod_purchasable_1")
	check(GameState.money == 600 and not GameState.has_rod("rod_purchasable_1") and GameState.equipped_rod_id.is_empty(), "save failure rolls back charge and equipment")
	ui._save_manager = SaveManager
	failed_save.free()
	for id: String in ["rod_purchasable_1", "rod_purchasable_2"]:
		var entry := EquipmentRegistry.get_rod_entry(id)
		GameState.money = int(entry.price)
		ui._on_rod_button_pressed(id)
		check(GameState.has_rod(id) and GameState.equipped_rod_id != id and GameState.money == 0, "purchase leaves equipment unchanged " + id)
		ui._on_rod_button_pressed(id)
		check(GameState.has_rod(id) and GameState.equipped_rod_id == id and GameState.money == 0, "exact price purchases and equips " + id)
		var strength := 65.0 if int(entry.level) == 2 else 100.0
		check(GameState.get_line_strength() == strength, "real fight benefit " + id)
		check(GameState.get_rod_power() == 30.0, "upgrade preserves cast charge time " + id)
		check(scene.fishing.equipment_rig.active_rod_slot == int(entry.level) - 1, "production rig uses equipped rod " + id)
		check(scene.fishing.equipment_rig.rod_sprite.texture.resource_path == String(entry.visual_path), "correct existing artwork " + id)
		ui._on_rod_button_pressed(id)
		check(GameState.money == 0, "duplicate click never charges " + id)
	check(SaveManager.load_game(), "reload purchased equipment")
	check(GameState.has_rod("rod_purchasable_1") and GameState.has_rod("rod_purchasable_2") and GameState.get_line_strength() == 100.0, "ownership and effective stats survive reload")
	ui._on_rod_button_pressed("rod_purchasable_1")
	check(GameState.get_line_strength() == 65.0 and GameState.money == 0, "switching to owned rod is free and restores its stats")
	ui._rod_buttons["rod_purchasable_2"].pressed.emit()
	check(GameState.get_line_strength() == 100.0, "shop applies rod stats")
	ui.close_shop()
	GameState.pending_mare_mansa_cutscene = true
	var cinematic := load("res://scenes/MareMansaCutscene.tscn").instantiate() as MareMansaCutscene
	get_tree().root.add_child(cinematic)
	cinematic._complete_reward()
	check(GameState.has_rod("rod_fabio") and GameState.equipped_rod_id == "rod_purchasable_2", "story gift preserves stronger purchased equipment")
	# Leave the Act II story armed below to exercise its production trophy too.
	GameState.completed_act_ids.erase("act_2")
	await get_tree().process_frame
	ui.toggle_shop()
	ui._rod_buttons["rod_fabio"].pressed.emit()
	check(GameState.equipped_rod_id == "rod_fabio" and GameState.get_line_strength() == 40.0, "shop equips the gifted rod for free")
	var shore_rig: ArthurAct2EquipmentRig = scene.fishing.equipment_rig
	check(absf(shore_rig.rod_tip.position.length() - ArthurAct2EquipmentRig.ROD_TIP_OFFSET.length()) < 0.1, "Mare Mansa matches the shore rods' grip-to-tip length")
	ui._rod_buttons["rod_purchasable_1"].pressed.emit()
	ui.close_shop()
	check(SaveManager.save_game(), "save before legacy mismatch")
	var snapshot: Dictionary = SaveManager._build_save_data()
	snapshot.rod_level = 1
	SaveManager._apply_save_data(snapshot)
	check(GameState.get_line_strength() == 65.0, "equipped identity resolves stale saved level")
	check(FishData.get_species("bagre_bandeira").fight_strength == 4, "global species remains unchanged")
	for fish: FishAI in scene.encounter.fish_in_scene:
		if fish.species_data.id == "bagre_bandeira":
			check(fish.species_data.fight_strength == 6, "regular Act II encounter difficulty")
	for id: String in ["carapicu", "corre_costa", "pampo_galhudo"]:
		GameState.record_catch(id, 1.0)
	scene.encounter._reconcile_population()
	scene.encounter._spawn_fish("bagre_bandeira", 0, true)
	var story_seen := false
	for fish: FishAI in scene.encounter.fish_in_scene:
		if fish.is_queued_for_deletion():
			continue
		if fish.get_meta(scene.encounter.story_metadata_key, false):
			story_seen = true
			check(fish.species_data.fight_strength == 12 and fish.species_data.fight_stamina == 12, "Act II trophy surpasses Dique's final fish at equal relative size")
	check(story_seen, "production trophy spawned")
	scene.queue_free()
	await get_tree().process_frame
	GameState.complete_act("act_2")
	GameState.select_map_destination("pituacu")
	scene = load("res://scenes/Pituacu.tscn").instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	for tick in range(120):
		if not scene.encounter.get_active_fish("traira").is_empty():
			break
		await get_tree().physics_frame
	var trophy_seen := false
	for fish: FishAI in scene.encounter.fish_in_scene:
		if fish.species_data.id == "traira":
			trophy_seen = true
			check(fish.species_data.fight_strength == 14 and fish.species_data.fight_stamina == 14, "Act III trophy is the strongest challenge")
			GameState.equip_rod("rod_purchasable_2")
			check(fish.species_data.fight_strength == 14, "equipping does not scale fish difficulty")
	check(trophy_seen, "production Act III trophy spawned")
	check(FishData.get_species("traira").fight_strength == 4, "local difficulty does not mutate registry")
	var last_break_time := 0.0
	for strength: float in [40.0, 65.0, 100.0]:
		var time := continuous_reel_break_time(strength)
		check(time > last_break_time and time < 10.0, "stronger rods offer margin but still require tension control")
		last_break_time = time
	if "--visual" in OS.get_cmdline_user_args():
		ui = scene.get_node("SharedRuntimeUI")
		ui.toggle_shop()
		ui._gerson_shop.select_tab(1)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.validation/rods-shop.png")
		ui.close_shop()
	scene.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	print("RODS_OK" if failures == 0 else "RODS_FAILED")
	get_tree().quit(0 if failures == 0 else 1)

func continuous_reel_break_time(strength: float) -> float:
	var tension := 0.0
	var stamina := 100.0
	var state := FishingFightRules.ResistanceState.OPPORTUNITY
	var elapsed := 0.0
	for tick in range(600):
		var result := FishingFightRules.advance(1.0 / 60.0, true, 14.0, strength, state, elapsed, tension, stamina, 100.0, 0.0)
		state = int(result.resistance_state)
		elapsed = float(result.resistance_elapsed)
		tension = float(result.line_tension)
		stamina = float(result.fish_stamina)
		if result.line_broken:
			return (tick + 1) / 60.0
	return 10.0
