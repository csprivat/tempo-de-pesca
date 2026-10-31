class_name TitleAnimatedBackground
extends Control

const FRAMES: SpriteFrames = preload("res://assets/shared/ui/backgrounds/title_water_upscale_v3/title_water_upscale_v3.tres")
const FRAME_SIZE := Vector2(2256, 1680)
const FRAME_COUNT := 97
var player: AnimatedSprite2D

func _ready() -> void:
	name = "TitleAnimatedBackground"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	player = AnimatedSprite2D.new()
	player.name = "AnimatedWater"
	player.centered = false
	player.sprite_frames = FRAMES
	add_child(player)
	resized.connect(_fit_frames)
	_fit_frames()
	player.play(&"water")

func _fit_frames() -> void:
	if player != null:
		# Cover the viewport with the complete frame without stretching it.
		var factor := maxf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
		player.scale = Vector2.ONE * factor
		player.position = (size - FRAME_SIZE * factor) * 0.5

func _exit_tree() -> void:
	if is_instance_valid(player):
		player.stop()
