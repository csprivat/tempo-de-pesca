extends Node2D

const FISH: Array[Texture2D] = [
	preload("res://assets/acts/act_2/landscape/itacimirim/underwater/ornamental_fish/ornamental_fish_blue_swim_v1.png"),
	preload("res://assets/acts/act_2/landscape/itacimirim/underwater/ornamental_fish/ornamental_fish_olive_swim_v1.png"),
]
const FRAME_COUNT := 25
const GROUP_SIZE := 7

@export var group_seed: int = 1
var _elapsed := 0.0
var _members: Array[Dictionary] = []

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = group_seed
	for index in range(GROUP_SIZE):
		_members.append({
			"offset": Vector2(rng.randf_range(-62.0, 62.0), rng.randf_range(-22.0, 22.0)),
			"phase": rng.randf_range(0.0, TAU),
			"frequency": rng.randf_range(0.18, 0.42),
			"amplitude": rng.randf_range(15.0, 34.0),
			"vertical_phase": rng.randf_range(0.0, TAU),
			"size": rng.randf_range(32.0, 46.0),
			"fps": rng.randf_range(8.0, 11.0),
			"frame_offset": rng.randi_range(0, FRAME_COUNT - 1),
			"variant": index % FISH.size(),
		})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	var group_phase := _elapsed * 0.035 + float(group_seed) * 0.23
	var center := Vector2(sin(group_phase) * 95.0, sin(group_phase * 0.7) * 6.0)
	var center_velocity := cos(group_phase) * 3.325
	for member: Dictionary in _members:
		var phase := _elapsed * float(member["frequency"]) + float(member["phase"])
		var amplitude: float = member["amplitude"]
		var offset: Vector2 = member["offset"]
		var point := center + offset + Vector2(sin(phase) * amplitude, sin(phase * 0.67 + float(member["vertical_phase"])) * 8.0)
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
