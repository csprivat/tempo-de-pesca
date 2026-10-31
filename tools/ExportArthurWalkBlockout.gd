extends SceneTree

const RESOURCE_PATH := (
	"res://assets/shared/characters/arthur/reference/"
	+ "arthur_walk_cycle_8_pose_blockout.tres"
)
const OUTPUT_DIR := (
	"res://assets/shared/characters/arthur/reference/blockout_frames"
)
const OUTPUT_NAMES: Array[String] = [
	"arthur_walk_blockout_01_contact_a.png",
	"arthur_walk_blockout_02_down_a.png",
	"arthur_walk_blockout_03_passing_a.png",
	"arthur_walk_blockout_04_up_a.png",
	"arthur_walk_blockout_05_contact_b.png",
	"arthur_walk_blockout_06_down_b.png",
	"arthur_walk_blockout_07_passing_b.png",
	"arthur_walk_blockout_08_up_b.png",
]

func _init() -> void:
	var frames := load(RESOURCE_PATH) as SpriteFrames
	if frames == null or frames.get_frame_count(&"walk") != OUTPUT_NAMES.size():
		push_error("Invalid Arthur walk blockout resource")
		quit(1)
		return
	var absolute_output_dir := ProjectSettings.globalize_path(OUTPUT_DIR)
	if DirAccess.make_dir_recursive_absolute(absolute_output_dir) != OK:
		push_error("Could not create blockout frame directory")
		quit(1)
		return
	for frame_index: int in range(OUTPUT_NAMES.size()):
		var texture := frames.get_frame_texture(&"walk", frame_index)
		var image := texture.get_image()
		if image == null or image.get_size() != Vector2i(200, 600):
			push_error("Invalid blockout frame %d" % frame_index)
			quit(1)
			return
		var output_path := absolute_output_dir.path_join(OUTPUT_NAMES[frame_index])
		if image.save_png(output_path) != OK:
			push_error("Could not save " + output_path)
			quit(1)
			return
	print("ARTHUR_WALK_PNG_EXPORT_OK: %d" % OUTPUT_NAMES.size())
	quit()
