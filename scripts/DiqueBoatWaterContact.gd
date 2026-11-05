extends Node2D

## Presentation only. Disable this node to restore the original water surface.
@export var enabled := true:
	set(value):
		enabled = value
		queue_redraw()
@export var contact_y := 53.0
@export_range(0.0, 1.0) var reflection_strength := 0.7
@export_range(0.0, 1.0) var shadow_strength := 0.30
const REFLECTION_SHADER := preload("res://shaders/dique_boat_reflection.gdshader")

@onready var source: AnimatedSprite2D = get_node("../PullRig/BoatVisual")
var reflection: Sprite2D

func _ready() -> void:
	z_index = -1
	reflection = Sprite2D.new()
	reflection.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var reflection_material := ShaderMaterial.new()
	reflection_material.shader = REFLECTION_SHADER
	reflection.material = reflection_material
	add_child(reflection)
	_sync_reflection()

func _process(_delta: float) -> void:
	_sync_reflection()

func _sync_reflection() -> void:
	if not is_instance_valid(reflection) or not is_instance_valid(source):
		return
	reflection.visible = enabled and source.visible
	if not reflection.visible:
		return
	var frames := source.sprite_frames
	if frames == null or not frames.has_animation(source.animation):
		reflection.visible = false
		return
	reflection.texture = frames.get_frame_texture(source.animation, source.frame)
	reflection.centered = source.centered
	reflection.offset = source.offset
	reflection.flip_h = source.flip_h
	reflection.flip_v = true
	reflection.scale = Vector2(source.scale.x, source.scale.y * 0.26)
	var source_origin: Vector2 = source.position + (source.get_parent() as Node2D).position
	reflection.position = Vector2(source_origin.x, contact_y + (contact_y - source_origin.y) * 0.26)
	# Sprite offsets also need reflecting around the contact line.
	reflection.offset.y = -source.offset.y
	reflection.modulate.a = reflection_strength

func _draw() -> void:
	if not enabled:
		return
	# Nested translucent ellipses yield a soft, asset-free contact shadow.
	for i in range(12, 0, -1):
		var t := float(i) / 12.0
		var points := PackedVector2Array()
		for segment in range(48):
			var angle := TAU * float(segment) / 48.0
			points.append(Vector2(cos(angle) * 128.0 * t, contact_y + sin(angle) * 8.0 * t))
		draw_colored_polygon(points, Color(0.08, 0.16, 0.13, shadow_strength * 0.035))
