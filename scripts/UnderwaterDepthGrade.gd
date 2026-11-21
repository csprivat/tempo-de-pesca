class_name UnderwaterDepthGrade
extends RefCounted

const SHADER := preload("res://shaders/underwater_depth_grade.gdshader")


static func apply(
	surface_y: float,
	water_tint: Color,
	lines: Array[CanvasItem],
	tackle: Array[CanvasItem],
	ornamental_shoals: Array[Node],
	fish_container: Node,
	fish_strength: float = 0.30
) -> void:
	var line_grade := _make_material(surface_y, water_tint, 0.85, 0.38)
	var tackle_grade := _make_material(surface_y, water_tint, 0.57, 0.10)
	var fish_grade := _make_material(surface_y, water_tint, fish_strength, 0.0)
	for item: CanvasItem in lines:
		item.material = line_grade
	for item: CanvasItem in tackle:
		item.material = tackle_grade
	for school: CanvasItem in ornamental_shoals:
		school.material = fish_grade
	for child: Node in fish_container.get_children():
		_apply_fish_material(child, fish_grade)
	fish_container.child_entered_tree.connect(_apply_fish_material.bind(fish_grade))


static func _make_material(
	surface_y: float, water_tint: Color, strength: float, opacity_loss: float
) -> ShaderMaterial:
	var grade := ShaderMaterial.new()
	grade.shader = SHADER
	grade.set_shader_parameter("surface_y", surface_y)
	grade.set_shader_parameter("water_tint", water_tint)
	grade.set_shader_parameter("strength", strength)
	grade.set_shader_parameter("opacity_loss", opacity_loss)
	return grade


static func _apply_fish_material(child: Node, grade: ShaderMaterial) -> void:
	if child is FishAI:
		# The entry signal can run before the fish's @onready variables are set.
		(child.get_node("Sprite2D") as AnimatedSprite2D).material = grade
