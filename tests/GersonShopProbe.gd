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
	for map_id: String in ["dique_do_tororo", "itacimirim", "pituacu"]:
		GameState.reset_new_game()
		if map_id != "dique_do_tororo":
			GameState.complete_act("act_1")
		if map_id == "pituacu":
			GameState.complete_act("act_2")
		GameState.select_map_destination(map_id)
		var scene := (load(MapRegistry.get_scene_path(map_id)) as PackedScene).instantiate()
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
		var greeting := view._greeting.text
		var reply := view._greeting_reply.text
		check("Arthur" in greeting and view._greeting.is_visible_in_tree(), "opening shows a localized greeting")
		check(not reply.is_empty(), "greeting has a continuation")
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
		view.select_tab(0)
		check(view.pager.visible and view.previous_page.disabled and not view.next_page.disabled, "bait catalog starts on first page")
		check(ui._bait_buttons.size() == EquipmentRegistry.BAITS.size(), "all registered baits have a shop card")
		check(ui._rod_buttons.size() == EquipmentRegistry.RODS.size(), "all registered rods have a shop card")
		check(ui._bait_buttons["minhoca"].get_parent().get_node("EquippedIndicator").is_visible_in_tree(), "basic bait is visible on first page")
		check(ui._rod_buttons["rod_fabio"].disabled, "story rod cannot be bought")
		view.next_page.grab_focus()
		view.next_page.pressed.emit()
		check(view.active_page == 1 and ui._bait_buttons["camarao"].is_visible_in_tree(), "second page shows coastal bait")
		await settle()
		check(view.pages[0].size.y <= view.scroll.size.y + 1, "all three bait cards fit the catalog area")
		if DisplayServer.get_name() != "headless" and map_id == "itacimirim":
			await RenderingServer.frame_post_draw
			var output := "res://.validation/gerson-shop-baits-page-2-%d.png" % DisplayServer.window_get_size().x
			check(get_viewport().get_texture().get_image().save_png(output) == OK, "second bait page screenshot saved")
		check(not ui._bait_buttons["minhoca"].get_parent().get_node("EquippedIndicator").is_visible_in_tree(), "first page is hidden")
		view.next_page.pressed.emit()
		check(view.active_page == 2 and ui._bait_buttons["isca_fundo"].is_visible_in_tree(), "last page shows bottom lure")
		check(view.next_page.disabled and view.previous_page.has_focus(), "pager retains controller focus at last page")
		view.previous_page.pressed.emit()
		view.previous_page.pressed.emit()
		check(view.active_page == 0 and view.next_page.has_focus(), "first page restores forward focus")
		check(view._greeting.text == greeting and view._greeting_reply.text == reply, "greeting stays fixed through tabs and pages")
		GameState.money = 850
		ui._refresh_shop()
		check(ui._bait_buttons["camarao"].disabled == (map_id == "dique_do_tororo"), "coastal bait follows map progress")
		check(ui._bait_buttons["isca_fundo"].disabled == (map_id != "pituacu"), "bottom lure follows map progress")
		ui._refresh_shop()
		check(ui._rod_buttons["rod_purchasable_2"].disabled, "unaffordable rod disabled")
		view.select_tab(1)
		check(not view.pager.visible and ui._rod_buttons["rod_fabio"].is_visible_in_tree(), "rods fit on one page")
		await settle()
		check(view.canvas.get_global_rect().size.x <= get_viewport().get_visible_rect().size.x + 1, "canvas fits viewport")
		check(view.pages[1].size.y <= view.scroll.size.y + 1, "all three rods fit the catalog area")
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
		ui.toggle_shop()
		check(view._greeting.text != greeting, "reopening shows a different greeting")
		var greeting_lifetime := view._greeting_lifetime
		greeting_lifetime.pause()
		greeting_lifetime.custom_step(6.9)
		check(view._greeting_caption.visible and view._greeting_caption.modulate.a == 1.0, "greeting stays visible for seven seconds")
		greeting_lifetime.custom_step(0.4)
		check(not view._greeting_caption.visible and ui.current_modal == SharedRuntimeUI.Modal.SHOP, "greeting expires with the shop still open")
		view.select_tab(0)
		check(not view._greeting_caption.visible, "tab changes do not revive an expired greeting")
		ui.close_shop()
		scene.queue_free()
		await settle()
	print("GERSON_SHOP_OK" if failures == 0 else "GERSON_SHOP_FAILURES=%d" % failures)
	get_tree().quit(0 if failures == 0 else 1)
