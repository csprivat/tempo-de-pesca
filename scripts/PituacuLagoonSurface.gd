class_name PituacuLagoonSurface
extends Sprite2D

## Presentation on the approved far lagoon plate, with a pausable clock.
@export var enabled := true
@export_range(0.0, 4.0) var amplitude_pixels := 1.8
@export_range(0.0, 0.05) var shimmer_strength := 0.015
const SURFACE_SHADER := preload("res://shaders/pituacu_lagoon_surface.gdshader")
var water_clock := 0.0
var surface_material: ShaderMaterial

func _ready() -> void:
	surface_material = ShaderMaterial.new()
	surface_material.shader = SURFACE_SHADER
	material = surface_material
	_sync_material()

func _process(delta: float) -> void:
	if enabled:
		water_clock += delta
	_sync_material()

func _sync_material() -> void:
	surface_material.set_shader_parameter("water_clock", water_clock)
	surface_material.set_shader_parameter("effect_strength", 1.0 if enabled else 0.0)
	surface_material.set_shader_parameter("amplitude_pixels", amplitude_pixels)
	surface_material.set_shader_parameter("shimmer_strength", shimmer_strength)
