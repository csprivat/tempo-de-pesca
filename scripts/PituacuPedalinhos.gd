extends Sprite2D

const DRIFT_PERIOD := 42.0
const BOB_PERIOD := 7.0
const REFLECTION_SHADER := preload("res://shaders/pituacu_pedalinho_reflection.gdshader")
const WATERLINE_UV := 0.94
const REFLECTION_HEIGHT := 0.56
var _elapsed := 0.0
var _origins: Dictionary = {}
var _ripples: Array[Node2D] = []
var _reflection_material := ShaderMaterial.new()

func _ready() -> void:
	_reflection_material.shader = REFLECTION_SHADER
	_reflection_material.set_shader_parameter("waterline_uv", WATERLINE_UV)
	for boat in get_children():
		if boat is Sprite2D:
			_origins[boat] = boat.position
			_add_water_contact(boat)

func _add_water_contact(boat: Sprite2D) -> void:
	# The painted hull base sits at 94% of the texture height on both variants.
	var waterline := boat.texture.get_height() * (WATERLINE_UV - 0.5)
	var reflection := Sprite2D.new()
	reflection.name = "Reflexo"
	reflection.texture = boat.texture
	reflection.flip_v = true
	reflection.scale.y = REFLECTION_HEIGHT
	reflection.position.y = waterline * (1.0 + REFLECTION_HEIGHT)
	reflection.show_behind_parent = true
	reflection.material = _reflection_material
	boat.add_child(reflection)

	var ripple := Node2D.new()
	ripple.name = "Ondulacoes"
	ripple.position.y = waterline
	ripple.show_behind_parent = true
	ripple.draw.connect(_draw_ripples.bind(ripple, boat.texture.get_width() * 0.43, _ripples.size() * 0.4))
	boat.add_child(ripple)
	_ripples.append(ripple)

func _draw_ripples(ripple: Node2D, half_width: float, phase: float) -> void:
	# Two open arcs on the near side of the hull, fading as they spread.
	for ring in range(2):
		var travel := fposmod(_elapsed / 3.8 + phase + ring * 0.5, 1.0)
		var alpha := sin(travel * PI) * 0.19
		var radius := Vector2(half_width * (0.92 + travel * 0.30), 24.0 + travel * 76.0)
		_draw_ripple_arc(ripple, radius, alpha)

func _draw_ripple_arc(ripple: Node2D, radius: Vector2, alpha: float) -> void:
	var points := PackedVector2Array()
	for segment in range(23):
		var angle := lerpf(0.18, PI - 0.18, segment / 22.0)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	ripple.draw_polyline(points, Color(0.77, 0.90, 0.92, alpha), 17.0, true)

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
	_reflection_material.set_shader_parameter("water_clock", _elapsed)
	for ripple in _ripples:
		ripple.queue_redraw()
