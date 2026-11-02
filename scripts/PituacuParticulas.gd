extends Node2D

const PARTICLE_COUNT := 28
const WATER_AREA := Rect2(760, 1110, 2400, 335)

var _particles: Array[Dictionary] = []
var _elapsed := 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(PARTICLE_COUNT):
		_particles.append({
			"origin": WATER_AREA.position + Vector2(rng.randf() * WATER_AREA.size.x, rng.randf() * WATER_AREA.size.y),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.08, 0.16),
			"radius": rng.randf_range(0.8, 1.7),
			"opacity": rng.randf_range(0.12, 0.22),
		})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	for particle in _particles:
		var phase: float = particle.phase
		var t: float = _elapsed * particle.speed
		var offset := Vector2(
			sin(t + phase) * 9.0 + sin(t * 0.37 + phase * 1.7) * 4.0,
			cos(t * 0.73 + phase) * 4.0 + sin(t * 0.29 + phase) * 2.0
		)
		draw_circle(particle.origin + offset, particle.radius, Color(0.67, 0.76, 0.61, particle.opacity))
