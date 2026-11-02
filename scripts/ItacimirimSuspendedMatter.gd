extends Node2D

const PARTICLE_COUNT := 24
const WATER_TOP := 910.0
const WATER_BOTTOM := 1370.0

var _particles: Array[Dictionary] = []
var _elapsed := 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 24731
	for index in range(PARTICLE_COUNT):
		var x := 100.0 + (float(index) + rng.randf()) * (3640.0 / PARTICLE_COUNT)
		_particles.append({
			"base": Vector2(x, rng.randf_range(WATER_TOP, WATER_BOTTOM)),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.055, 0.12),
			"radius": rng.randf_range(1.0, 1.8),
			"alpha": rng.randf_range(0.22, 0.38),
		})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	for particle: Dictionary in _particles:
		var phase: float = particle["phase"]
		var t: float = _elapsed * float(particle["speed"])
		var displacement := Vector2(
			12.0 * sin(t + phase) + 4.0 * sin(t * 0.57 + phase * 1.7),
			6.0 * sin(t * 0.73 + phase * 1.3) + 3.0 * sin(t * 1.17 + phase)
		)
		var point: Vector2 = particle["base"]
		draw_circle(point + displacement, float(particle["radius"]), Color(0.60, 0.70, 0.72, float(particle["alpha"])))
