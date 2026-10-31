extends Sprite2D

const DRIFT_PERIOD := 42.0
const BOB_PERIOD := 7.0
var _elapsed := 0.0
var _origins: Dictionary = {}

func _ready() -> void:
	for boat in get_children():
		if boat is Sprite2D:
			_origins[boat] = boat.position

func _process(delta: float) -> void:
	_elapsed += delta
	var index := 0
	for boat: Sprite2D in _origins:
		# One shared wind gently pushes the empty boats in the same direction.
		var drift := sin(_elapsed * TAU / DRIFT_PERIOD) * 20.0
		var phase := float(index) * 0.85
		var bob := sin(_elapsed * TAU / (BOB_PERIOD + index * 0.4) + phase) - sin(phase)
		boat.position = (_origins[boat] as Vector2) + Vector2(drift, bob * 1.4)
		boat.rotation = deg_to_rad(0.65) * sin(_elapsed * TAU / (BOB_PERIOD + index * 0.4) + phase)
		index += 1
