extends Node2D

const FISH: Array[Texture2D] = [
	preload("res://assets/acts/act_3/landscape/pituacu/peixes_ornamentais/ornamental_01_swim.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/peixes_ornamentais/ornamental_02_swim.png"),
]
const FRAME_COUNT := 25
const GROUP_SIZE := 7

@export var group_seed := 1
var _elapsed := 0.0
var _members: Array[Dictionary] = []

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = group_seed
	for index in range(GROUP_SIZE):
		_members.append({
			"offset": Vector2(rng.randf_range(-75.0, 75.0), rng.randf_range(-22.0, 22.0)),
			"phase": rng.randf_range(0.0, TAU),
			"frequency": rng.randf_range(0.16, 0.38),
			"amplitude": rng.randf_range(14.0, 35.0),
			"vertical_phase": rng.randf_range(0.0, TAU),
			"size": rng.randf_range(43.0, 65.0),
			"fps": rng.randf_range(8.0, 11.0),
			"frame_offset": rng.randi_range(0, FRAME_COUNT - 1),
			"variant": rng.randi_range(0, FISH.size() - 1),
		})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	var group_phase := _elapsed * 0.035 + float(group_seed) * 0.23
	var center := Vector2(sin(group_phase) * 75.0, sin(group_phase * 0.7) * 5.0)
	var center_velocity := cos(group_phase) * 2.625
	for member: Dictionary in _members:
		var phase := _elapsed * float(member["frequency"]) + float(member["phase"])
		var amplitude: float = member["amplitude"]
		var point: Vector2 = center + (member["offset"] as Vector2) + Vector2(sin(phase) * amplitude, sin(phase * 0.67 + float(member["vertical_phase"])) * 7.0)
		var velocity := center_velocity + cos(phase) * float(member["frequency"]) * amplitude
		var facing := -1.0 if velocity < 0.0 else 1.0
		var frame := (int(_elapsed * float(member["fps"])) + int(member["frame_offset"])) % FRAME_COUNT
		var texture: Texture2D = FISH[int(member["variant"])]
		var cell_size := Vector2(texture.get_size()) / 5.0
		var source := Rect2(Vector2(float(frame % 5), float(floori(frame / 5.0))) * cell_size, cell_size)
		var size: float = member["size"]
		draw_set_transform(point, 0.0, Vector2(facing, 1.0))
		draw_texture_rect_region(texture, Rect2(-size * 0.5, -size * 0.5, size, size), source, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
