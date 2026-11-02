extends Node2D

# Decorative freshwater plants, placed in world coordinates behind gameplay.
const PLANTS: Array[Texture2D] = [
	preload("res://assets/acts/act_3/landscape/pituacu/vegetacao/planta_folhas_longas_sheet.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/vegetacao/planta_folhas_ovais_sheet.png"),
]
const FRAME_COUNT := 25
const FPS := 9.0
var _elapsed := 0.0
var _last_step := -1
var _phases: Dictionary = {}

func _ready() -> void:
	# Irregular gaps and deliberate combinations keep the same natural layout on each visit.
	var patches: Array[Dictionary] = [
		{"x": 155.0, "species": [0]},
		{"x": 410.0, "species": [1, 1]},
		{"x": 790.0, "species": [0, 1, 0]},
		{"x": 1120.0, "species": [1]},
		{"x": 1390.0, "species": [0, 0]},
		{"x": 1790.0, "species": [1, 0]},
		{"x": 2060.0, "species": [0]},
		{"x": 2340.0, "species": [1, 1, 0]},
		{"x": 2760.0, "species": [0, 0]},
		{"x": 3060.0, "species": [1]},
		{"x": 3310.0, "species": [0, 1]},
		{"x": 3690.0, "species": [1, 1]},
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 10271
	for patch: Dictionary in patches:
		var species: Array = patch.species
		for member in range(species.size()):
			var plant := Sprite2D.new()
			plant.texture = PLANTS[int(species[member])]
			plant.hframes = 5
			plant.vframes = 5
			var size := rng.randf_range(0.14, 0.23)
			plant.scale = Vector2(size, size)
			plant.flip_h = rng.randi_range(0, 1) == 1
			var x := float(patch.x) + (float(member) - float(species.size() - 1) * 0.5) * 39.0 + rng.randf_range(-7.0, 7.0)
			var root_y := rng.randf_range(998.0, 1004.0)
			plant.position = Vector2(x, root_y - 256.0 * size)
			plant.modulate = Color(0.76, 0.81, 0.68, 1.0)
			plant.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			add_child(plant)
			_phases[plant] = rng.randi_range(0, FRAME_COUNT - 1)
			plant.frame = _phases[plant]
func _process(delta: float) -> void:
	_elapsed += delta
	var step := int(_elapsed * FPS)
	if step == _last_step:
		return
	_last_step = step
	for plant: Sprite2D in _phases:
		plant.frame = (step + int(_phases[plant])) % FRAME_COUNT
