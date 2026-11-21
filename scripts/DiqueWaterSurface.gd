class_name DiqueWaterSurface
extends Node

## Presentation only: world-anchored texture ripples on the existing water tiles.
## Uses a pausable clock rather than shader TIME; never changes scene geometry.
@export var enabled := true
@export_range(0.0, 4.0) var amplitude_pixels := 1.6
@export var reflection_material: ShaderMaterial
const RIPPLE_SHADER := preload("res://shaders/dique_surface_ripple.gdshader")
const TILE_NAMES := ["WaterBaseLeft", "WaterBaseCenter", "WaterBaseRight"]

var water_clock := 0.0
var materials: Array[ShaderMaterial] = []

func _ready() -> void:
	for index in range(TILE_NAMES.size()):
		var tile := get_parent().get_node(TILE_NAMES[index]) as Sprite2D
		var material := ShaderMaterial.new()
		material.shader = RIPPLE_SHADER
		material.set_shader_parameter("edge_blend", 0.0 if index == 0 else 0.06)
		tile.material = material
		materials.append(material)
	_sync_materials()

func _process(delta: float) -> void:
	if enabled:
		water_clock += delta
	_sync_materials()

func _sync_materials() -> void:
	for material: ShaderMaterial in materials:
		material.set_shader_parameter("water_clock", water_clock)
		material.set_shader_parameter("amplitude_pixels", amplitude_pixels)
		material.set_shader_parameter("ripple_strength", 1.0 if enabled else 0.0)
	if reflection_material != null:
		reflection_material.set_shader_parameter("water_clock", water_clock)
		# The reflection sprites use smaller textures and a more readable distortion.
		reflection_material.set_shader_parameter("reflection_amplitude", amplitude_pixels * 5.0 if enabled else 0.0)
