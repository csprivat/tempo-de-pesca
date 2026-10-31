extends SceneTree

func _initialize() -> void:
	for id: String in ["ui_float_idle", "ui_capture_highlight", "ui_reward_reveal"]:
		var frames: SpriteFrames = load("res://assets/shared/ui/animations/%s_v1.tres" % id)
		assert(frames != null)
		assert(frames.get_frame_count("source_full") == 16)
		for index: int in range(16):
			var texture: AtlasTexture = frames.get_frame_texture("source_full", index)
			assert(texture != null)
			assert(texture.region.size == Vector2(256, 256))
	var idle: SpriteFrames = load("res://assets/shared/ui/animations/ui_float_idle_v1.tres")
	assert(idle.get_frame_count("idle") == 6)
	assert(idle.get_animation_loop("idle"))
	var capture: SpriteFrames = load("res://assets/shared/ui/animations/ui_capture_highlight_v1.tres")
	assert(not capture.get_animation_loop("capture"))
	var reward: SpriteFrames = load("res://assets/shared/ui/animations/ui_reward_reveal_v1.tres")
	assert(reward.get_frame_count("reward") == 16)
	assert(not reward.get_animation_loop("reward"))
	print("UI_AUTOSPRITE_RESOURCES_OK")
	quit()
