extends Node2D

## Horizontal-only depth: vertical framing must preserve shoreline/water contact.
const REFERENCE_CAMERA_X := 1920.0
const SKY_SCROLL := 0.10
const CITY_SCROLL := 0.25
const SHORE_SCROLL := 0.50
const FOREGROUND_SCROLL := 1.0

@export var foreground_wind: ShaderMaterial
@onready var camera: Camera2D = get_node("../Boat/Camera2D")
var _layers: Array[Dictionary] = []
var _wind_clock := 0.0

func _ready() -> void:
	process_priority = 10
	for entry: Array in [
		["SkyLeft", SKY_SCROLL], ["SkyRight", SKY_SCROLL],
		["CityArtwork", CITY_SCROLL],
		["ShoreLeft", SHORE_SCROLL], ["ShoreRight", SHORE_SCROLL],
		["../CornerForeground", FOREGROUND_SCROLL],
	]:
		var layer := get_node(entry[0]) as Node2D
		_layers.append({"node": layer, "base_x": layer.position.x, "scroll": entry[1]})
	_update_depth()

func _process(delta: float) -> void:
	_update_depth()
	if foreground_wind != null:
		_wind_clock += delta
		foreground_wind.set_shader_parameter("wind_clock", _wind_clock)

func _update_depth() -> void:
	var camera_offset := camera.get_screen_center_position().x - REFERENCE_CAMERA_X
	for entry: Dictionary in _layers:
		var layer: Node2D = entry.node
		layer.position.x = float(entry.base_x) + camera_offset * (1.0 - float(entry.scroll))
