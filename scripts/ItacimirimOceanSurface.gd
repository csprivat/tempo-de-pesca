class_name ItacimirimOceanSurface
extends Sprite2D

## Animate the water pixels in both copies of the approved panorama. The sky
## pixels are protected by the shader mask; gameplay layers are never sampled.
@export var enabled := true
@export_range(0.0, 4.0) var amplitude_pixels := 2.2
@export_range(0.0, 0.1) var shimmer_strength := 0.025
@export_range(3.0, 12.0) var swell_period := 6.0
var water_clock := 0.0
var ocean_material: ShaderMaterial
var panorama_material: ShaderMaterial

func _ready() -> void:
	# Isolate uniforms from other instances and preserve the existing phase
	# transition's lower_clip_strength on this very same material.
	material = material.duplicate()
	ocean_material = material as ShaderMaterial
	var panorama := get_node("../FarSkyOcean") as Sprite2D
	# FarSkyOcean also contains painted sea beneath FarOcean. During fades
	# that static sea used to show through and dilute the surface animation.
	# Retain its separate parallax/fade, but animate its water with the same clock.
	panorama_material = ocean_material.duplicate() as ShaderMaterial
	panorama_material.set_shader_parameter("panorama_base", true)
	panorama.material = panorama_material
	_sync_material()

func _process(delta: float) -> void:
	if enabled:
		water_clock += delta
	_sync_material()

func _sync_material() -> void:
	for surface_material: ShaderMaterial in [ocean_material, panorama_material]:
		surface_material.set_shader_parameter("water_clock", water_clock)
		surface_material.set_shader_parameter("effect_strength", 1.0 if enabled else 0.0)
		surface_material.set_shader_parameter("amplitude_pixels", amplitude_pixels)
		surface_material.set_shader_parameter("shimmer_strength", shimmer_strength)
		surface_material.set_shader_parameter("swell_period", swell_period)
