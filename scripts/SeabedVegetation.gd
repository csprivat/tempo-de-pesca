extends Node2D

const PLANTS: Array[Texture2D] = [
	preload("res://assets/acts/act_2/landscape/itacimirim/underwater/sea_lettuce_rock_sheet_v1.png"),
	preload("res://assets/acts/act_2/landscape/itacimirim/underwater/seagrass_rock_sheet_v1.png"),
	preload("res://assets/acts/act_2/landscape/itacimirim/underwater/brown_seaweed_rock_sheet_v1.png"),
]
const TINTS: Array[Color] = [Color(0.6, 0.75, 0.7, 0.9), Color.WHITE, Color(0.7, 0.76, 0.8, 0.9)]
const FRAME_COUNT := 25

@export var animation_fps: float = 12.0
var _elapsed: float = 0.0
var _last_step: int = -1
var _phase_by_plant: Dictionary = {}

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for group_index in range(4):
		var center_x := 1120.0 + group_index * 555.0 + rng.randf_range(-70.0, 70.0)
		var count := rng.randi_range(2, 3)
		var species := rng.randi_range(0, PLANTS.size() - 1)
		var direction := 1 if rng.randi_range(0, 1) == 0 else 2
		var available_sizes: Array[float] = [0.30, 0.40, 0.50]
		for member in range(count):
			var plant_species := (species + member * direction) % PLANTS.size()
			var plant := Sprite2D.new()
			plant.texture = PLANTS[plant_species]
			plant.hframes = 5
			plant.vframes = 5
			var size_index := rng.randi_range(0, available_sizes.size() - 1)
			var size := available_sizes[size_index] + rng.randf_range(-0.01, 0.01)
			available_sizes.remove_at(size_index)
			plant.scale = Vector2(size, size)
			plant.flip_h = rng.randi_range(0, 1) == 1
			plant.modulate = TINTS[plant_species]
			plant.position = Vector2(center_x + (member - (count - 1) * 0.5) * 45.0 + rng.randf_range(-8.0, 8.0), 1470.0 + (0.4 - size) * 80.0)
			add_child(plant)
			_phase_by_plant[plant] = rng.randi_range(0, FRAME_COUNT - 1)
			plant.frame = _phase_by_plant[plant]

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	var step := int(_elapsed * animation_fps)
	if step == _last_step:
		return
	_last_step = step
	for plant: Sprite2D in _phase_by_plant:
		plant.frame = (step + int(_phase_by_plant[plant])) % FRAME_COUNT
