extends Node

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("GERSON_SHOP_FAILED: " + message)

func _ready() -> void:
	call_deferred("run")

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	check(GersonShopView.art_available(), "approved art installed")
	for map_id: String in ["dique", "itacimirim", "pituacu"]:
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		var paths := {"dique": "FishingSpot", "itacimirim": "Itacimirim", "pituacu": "Pituacu"}
		if map_id != "dique":
			GameState.select_map_destination(map_id)
		var scene := (load("res://scenes/%s.tscn" % paths[map_id]) as PackedScene).instantiate()
		get_tree().root.add_child(scene)
		get_tree().current_scene = scene
		await settle()
		var ui := scene.get_node("SharedRuntimeUI") as SharedRuntimeUI
		ui.toggle_shop()
		await settle()
		check(ui.current_modal == SharedRuntimeUI.Modal.SHOP, map_id + " opens shop")
		var view := ui._gerson_shop
		check(view != null, map_id + " uses Gerson shop")
		if view == null:
			continue
		check(view.tabs[0].has_focus(), "initial visible tab focused")
		for index in range(3):
			view.tabs[index].pressed.emit()
			await settle()
			check(view.active_tab == index and view.pages[index].visible, "tab switches")
			check(view.tabs[index].has_focus(), "tab focus retained")
			for other in range(3):
				check(view.pages[other].visible == (other == index), "only selected page visible")
			if DisplayServer.get_name() != "headless" and map_id == "itacimirim":
				await RenderingServer.frame_post_draw
				var tab_output := "res://.validation/gerson-shop-tab-%d-%d.png" % [index, DisplayServer.window_get_size().x]
				check(get_viewport().get_texture().get_image().save_png(tab_output) == OK, "tab screenshot saved")
		GameState.money = 850
		ui._refresh_shop()
		check(ui._rod_buttons["rod_purchasable_2"].disabled, "unaffordable rod disabled")
		view.select_tab(1)
		await settle()
		check(view.canvas.get_global_rect().size.x <= get_viewport().get_visible_rect().size.x + 1, "canvas fits viewport")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var output := "res://.validation/gerson-shop-%s-%d.png" % [map_id, DisplayServer.window_get_size().x]
			check(get_viewport().get_texture().get_image().save_png(output) == OK, "screenshot saved")
		ui._on_rod_button_pressed("rod_purchasable_1")
		check(GameState.money == 250 and GameState.has_rod("rod_purchasable_1"), "purchase charges once")
		ui._on_rod_button_pressed("rod_purchasable_1")
		check(GameState.money == 250, "equipped rod cannot charge again")
		view.select_tab(2)
		GameState.add_fish_to_inventory("tilapia", 1.0)
		ui._refresh_shop()
		check(ui.sell_all_fish(), "sale commits from new shop")
		var money_after_sale := GameState.money
		check(not ui.sell_all_fish() and GameState.money == money_after_sale, "sale cannot duplicate money")
		ui._handle_cancel()
		check(ui.current_modal == SharedRuntimeUI.Modal.NONE and not get_tree().paused, "cancel restores gameplay")
		scene.queue_free()
		await settle()
	print("GERSON_SHOP_OK" if failures == 0 else "GERSON_SHOP_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
