extends Control
## Opaque video frames, using the same atlas playback as the title screen.
const FRAMES: SpriteFrames = preload("res://assets/shared/ui/intro/preparativos_frames_v1/preparativos_frames.tres")
const ARTHUR_FRAMES: SpriteFrames = preload("res://assets/shared/ui/intro/arthur_frames_v1/arthur_frames.tres")
const FRAME_SIZE := Vector2(1728, 960)
var player: AnimatedSprite2D

func _ready() -> void:
	name = "IntroAnimatedBackground"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	player = AnimatedSprite2D.new()
	player.centered = false
	player.sprite_frames = FRAMES
	add_child(player)
	resized.connect(_fit_frames)
	_fit_frames()
	player.play(&"preparativos")

func show_passage(index: int) -> void:
	player.stop()
	player.sprite_frames = FRAMES if index == 0 else ARTHUR_FRAMES
	player.play(&"preparativos" if index == 0 else &"arthur")

func _fit_frames() -> void:
	if is_instance_valid(player):
		var factor := maxf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
		player.scale = Vector2.ONE * factor
		player.position = (size - FRAME_SIZE * factor) * 0.5

func _exit_tree() -> void:
	if is_instance_valid(player):
		player.stop()
