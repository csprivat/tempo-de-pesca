extends Node2D

# Decorative only: the group has no physics or fishing interactions.
const FISH := preload("res://assets/acts/act_1/landscape/dique/ornamental_fish/fish_swim_v1.png")
const FRAME_SIZE := 512.0
const FRAME_COUNT := 25
const GROUP_SIZE := 8
@export var enter_from_right := false
var elapsed := 0.0
var fish: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 2 if enter_from_right else 1
	for i in range(GROUP_SIZE):
		fish.append({
			"offset": Vector2(rng.randf_range(-65.0, 65.0), rng.randf_range(-22.0, 22.0)),
			"phase": rng.randf_range(0.0, TAU),
			"frequency": rng.randf_range(0.16, 0.38),
			"amplitude": rng.randf_range(14.0, 35.0),
			"vertical_phase": rng.randf_range(0.0, TAU),
			"size": rng.randf_range(38.0, 62.0),
			"fps": rng.randf_range(8.0, 11.0),
			"frame_offset": rng.randi_range(0, FRAME_COUNT - 1),
		})

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	# Each school roams around its own location in the lake, independent of the camera.
	var side := 1.0 if enter_from_right else -1.0
	var home_x := 2880.0 if enter_from_right else 960.0
	var group_x := home_x + sin(elapsed * 0.025 + side) * 280.0
	var group_y := 940.0 + sin(elapsed * 0.06 + side) * 10.0
	var group_velocity := cos(elapsed * 0.025 + side) * 7.0
	for member: Dictionary in fish:
		var phase: float = elapsed * float(member.frequency) + float(member.phase)
		var offset: Vector2 = member.offset
		var position := Vector2(group_x, group_y) + offset
		position += Vector2(sin(phase) * float(member.amplitude), sin(phase * 0.67 + float(member.vertical_phase)) * 7.0)
		var velocity_x := group_velocity + cos(phase) * float(member.frequency) * float(member.amplitude)
		var facing := -1.0 if velocity_x < 0.0 else 1.0
		var frame := (int(elapsed * float(member.fps)) + int(member.frame_offset)) % FRAME_COUNT
		var source := Rect2(float(frame % 5) * FRAME_SIZE, floori(frame / 5.0) * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
		var size: float = member.size
		draw_set_transform(position, 0.0, Vector2(facing, 1.0))
		draw_texture_rect_region(FISH, Rect2(-size * 0.5, -size * 0.5, size, size), source, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
