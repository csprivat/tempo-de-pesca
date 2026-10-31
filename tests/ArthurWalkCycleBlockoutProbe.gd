extends Node

func _ready() -> void:
	var sheet := load(
		"res://assets/shared/characters/arthur/reference/arthur_walk_cycle_8_pose_blockout.svg"
	) as Texture2D
	assert(sheet != null)
	var sheet_image := sheet.get_image()
	assert(sheet_image != null and sheet_image.get_size() == Vector2i(1600, 600))
	var output_dir := ProjectSettings.globalize_path("res://.validation/animation")
	DirAccess.make_dir_recursive_absolute(output_dir)
	assert(sheet_image.save_png(output_dir.path_join("arthur_walk_cycle_8_pose_blockout.png")) == OK)
	var atlas_frames := load(
		"res://assets/shared/characters/arthur/reference/arthur_walk_cycle_8_pose_blockout.tres"
	) as SpriteFrames
	assert(atlas_frames != null)
	for frame: int in range(8):
		var texture := atlas_frames.get_frame_texture(&"walk", frame) as AtlasTexture
		assert(texture != null)
		assert(texture.region == Rect2(frame * 200.0, 0.0, 200.0, 600.0))
	var frames := load(
		"res://assets/shared/characters/arthur/reference/arthur_walk_cycle_8_pose_blockout_png.tres"
	) as SpriteFrames
	assert(frames != null)
	assert(frames.has_animation(&"walk"))
	assert(frames.get_frame_count(&"walk") == 8)
	assert(frames.get_animation_loop(&"walk"))
	assert(is_equal_approx(frames.get_animation_speed(&"walk"), 8.0))
	for frame: int in range(8):
		var texture := frames.get_frame_texture(&"walk", frame)
		assert(texture != null and texture.get_size() == Vector2(200.0, 600.0))
	print("ARTHUR_WALK_BLOCKOUT_OK")
	get_tree().quit()
