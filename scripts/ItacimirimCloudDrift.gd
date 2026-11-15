extends Sprite2D

## One painted layer, bounded drift: no wrap, texture warp or moving moon.
## Inherits the sky's parallax, fishing fade and normal SceneTree pause.
@export var amplitude_pixels: float = 14.0
@export var period_seconds: float = 180.0
var cloud_clock: float = 0.0

func _process(delta: float) -> void:
	cloud_clock = fmod(cloud_clock + delta, period_seconds)
	position.x = sin(cloud_clock * TAU / period_seconds) * amplitude_pixels
