extends Node

const RESOURCE_PATH := (
	"res://assets/shared/characters/arthur/reference/user_order/"
	+ "arthur_walk_user_order_6f.tres"
)

func _ready() -> void:
	var frames := load(RESOURCE_PATH) as SpriteFrames
	assert(frames != null)
	assert(frames.has_animation(&"walk"))
	assert(frames.get_frame_count(&"walk") == 6)
	assert(frames.get_animation_loop(&"walk"))
	assert(is_equal_approx(frames.get_animation_speed(&"walk"), 8.0))
	for frame_index: int in range(6):
		var texture := frames.get_frame_texture(&"walk", frame_index) as AtlasTexture
		assert(texture != null)
		assert(texture.region == Rect2(frame_index * 360.0, 0.0, 360.0, 620.0))
	var act_2_frames := load(
		"res://assets/acts/act_2/characters/arthur/resources/"
		+ "arthur_ato2_sprite_frames.tres"
	) as SpriteFrames
	assert(act_2_frames != null)
	assert(act_2_frames.get_frame_count(&"walk") == 8)
	assert(act_2_frames.get_animation_loop(&"walk"))
	for frame_index: int in range(8):
		var production_texture := act_2_frames.get_frame_texture(&"walk", frame_index)
		assert(production_texture != null)
		assert(production_texture.get_size() == Vector2(1024.0, 1536.0))
		assert(
			production_texture.resource_path.begins_with(
				"res://assets/acts/act_2/characters/arthur/frames/arthur_walk_"
			)
		)
	print("ARTHUR_WALK_REFERENCE_AND_ROLLBACK_OK")
	get_tree().quit()
