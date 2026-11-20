extends Node

var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func verify(ui: SharedRuntimeUI, bait: String, context: String) -> void:
	if ui._hud_bait_label.text != tr("bait_" + bait) or ui._hud_bait_image.texture != UISkin.item_texture(UISkin.BAIT_ART.get(bait, "")):
		failures += 1
		push_error("BAIT_HUD_FAILED: " + context + " " + bait)

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	for map: String in ["FishingSpot", "Itacimirim", "Pituacu"]:
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		GameState.unlock_bait("massa")
		GameState.unlock_bait("artificial")
		var scene = load("res://scenes/" + map + ".tscn").instantiate()
		get_tree().root.add_child(scene)
		get_tree().current_scene = scene
		await get_tree().process_frame
		var ui: SharedRuntimeUI = scene.get_node("SharedRuntimeUI")
		verify(ui, "minhoca", map)
		ui.toggle_shop()
		ui._on_bait_button_pressed("massa")
		verify(ui, "massa", map + " shop")
		ui._bait_buttons["artificial"].pressed.emit()
		verify(ui, "artificial", map + " shop")
		ui._bait_buttons["minhoca"].pressed.emit()
		verify(ui, "minhoca", map + " shop")
		ui.close_shop()
		GameState.current_bait = "minhoca"
		verify(ui, "minhoca", map + " restore")
		GameState.select_bait("massa")
		verify(ui, "massa", map + " state")
		get_tree().paused = false
		scene.queue_free()
		await get_tree().process_frame
	print("BAIT_HUD_OK" if failures == 0 else "BAIT_HUD_FAILED")
	get_tree().quit(0 if failures == 0 else 1)
