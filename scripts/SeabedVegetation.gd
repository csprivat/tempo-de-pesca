extends Node2D

@export var animation_fps: float = 12.0
var _elapsed: float = 0.0
var _last_step: int = -1
var _phase_by_plant: Dictionary = {}

## Vary each authored plant once per visit without changing its position or depth.
func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for child in get_children():
		if child is Sprite2D:
			var plant := child as Sprite2D
			plant.scale *= rng.randf_range(0.88, 1.12)
			_phase_by_plant[plant] = rng.randi_range(0, 24)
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
		plant.frame = (step + int(_phase_by_plant[plant])) % 25
