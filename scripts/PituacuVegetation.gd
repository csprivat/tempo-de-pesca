extends Node2D

const PLANTS: Array[Texture2D] = [
	preload("res://assets/acts/act_3/landscape/pituacu/vegetacao/planta_folhas_longas_sheet.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/vegetacao/planta_folhas_ovais_sheet.png"),
]
const FRAME_COUNT := 25
const FPS := 9.0

var _phases: Dictionary = {}
var _elapsed := 0.0
var _last_frame := -1

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	# Alternating homogeneous and mixed groups guarantees both arrangements.
	for group_index in range(9):
		var center_x := -1430.0 + group_index * 345.0 + rng.randf_range(-65.0, 65.0)
		var count := rng.randi_range(2, 3)
		var species := rng.randi_range(0, 1)
		for member in range(count):
			var plant := Sprite2D.new()
			var plant_species := species if group_index % 2 == 0 else (species + member) % 2
			plant.texture = PLANTS[plant_species]
			plant.hframes = 5
			plant.vframes = 5
			var size := rng.randf_range(0.19, 0.34)
			plant.scale = Vector2(size, size)
			plant.flip_h = rng.randi_range(0, 1) == 1
			# The bed covers the roots present in the supplied sheets.
			plant.position = Vector2(center_x + (member - (count - 1) * 0.5) * 46.0 + rng.randf_range(-10.0, 10.0), 480.0 - 256.0 * size)
			plant.modulate = Color(0.83, 0.9, 0.78, 0.93)
			add_child(plant)
			_phases[plant] = rng.randi_range(0, FRAME_COUNT - 1)
			plant.frame = _phases[plant]

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	var step := int(_elapsed * FPS)
	if step == _last_frame:
		return
	_last_frame = step
	for plant: Sprite2D in _phases:
		plant.frame = (step + int(_phases[plant])) % FRAME_COUNT
