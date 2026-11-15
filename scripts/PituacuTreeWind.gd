extends Sprite2D

const LEAVES := preload("res://assets/acts/act_3/landscape/pituacu/ambiente/pau_brasil_folhas_camadas_v1.png")
const WIND := preload("res://shaders/pituacu_leaf_group_wind.gdshader")
static var _leaf_parts: Array[Dictionary] = []
var _elapsed := 0.0
var wind_groups: Array[Dictionary] = []
var leaf_pivots: Array[Dictionary] = []

func _ready() -> void:
	# Original backing art stays static; grouped leaf tips share vertex displacement.
	material = null
	if _leaf_parts.is_empty():
		_prepare_leaf_parts()
	_build_leaf_layers()
	_apply_wind()

func _prepare_leaf_parts() -> void:
	var image := LEAVES.get_image()
	var cell := image.get_width() / 3
	for i in range(3):
		var area := Rect2i(i * cell, 0, cell, image.get_height())
		var part := image.get_region(area)
		var bounds := part.get_used_rect()
		var atlas := AtlasTexture.new()
		atlas.atlas = LEAVES
		atlas.region = Rect2(area.position + bounds.position, bounds.size)
		var attachment := Vector2(bounds.size.x * 0.5, bounds.size.y)
		for y in range(bounds.end.y - 1, bounds.position.y, -1):
			var sum_x := 0.0
			var count := 0
			for x in range(bounds.position.x, bounds.end.x):
				if part.get_pixel(x, y).a > 0.75:
					sum_x += x
					count += 1
			if count > 0:
				attachment = Vector2(sum_x / count - bounds.position.x, y - bounds.position.y)
				break
		_leaf_parts.append({"texture": atlas, "attachment": attachment})

func _build_leaf_layers() -> void:
	var inner := Node2D.new()
	inner.name = "FolhagemInterna"
	add_child(inner)
	var front := Node2D.new()
	front.name = "FolhasFrontais"
	add_child(front)
	# Authored attachment points in the 1290x1219 source image, matched to the
	# user's red outlines. The long central outline contains three clusters.
	var attachments := [
		Vector2(95, 357), Vector2(305, 221), Vector2(427, 145),
		Vector2(596, 91), Vector2(639, 215),
		Vector2(330, 365), Vector2(460, 385), Vector2(625, 503),
		Vector2(942, 345), Vector2(850, 477),
		Vector2(1173, 481), Vector2(1210, 594),
		Vector2(1118, 771), Vector2(765, 835)]
	var offsets := [Vector2(-17, 6), Vector2(10, 12), Vector2(23, -5),
		Vector2(-5, -14), Vector2(-26, -9)]
	var angles := [-0.62, 0.38, 0.68, -0.12, -0.40]
	var lengths := [67.0, 72.0, 61.0, 77.0, 58.0]
	for group_index in range(attachments.size()):
		var center: Vector2 = attachments[group_index] - texture.get_size() * 0.5
		wind_groups.append({"delay": attachments[group_index].x / texture.get_width() * 2.4, "offset": Vector2.ZERO})
		for j in range(offsets.size()):
			var pivot := Node2D.new()
			pivot.name = "Grupo%dFolha%d" % [group_index, j]
			pivot.position = center + offsets[j]
			pivot.rotation = angles[j]
			(front if j > 1 else inner).add_child(pivot)
			var part := _leaf_parts[(j + group_index) % 3]
			var leaf := Sprite2D.new()
			leaf.name = "Folha"
			leaf.texture = part.texture
			leaf.centered = false
			leaf.offset = -part.attachment
			var factor: float = lengths[j] / leaf.texture.get_height()
			leaf.scale = Vector2.ONE * factor
			leaf.modulate = Color(0.95, 0.97, 0.88) if j > 1 else Color(0.79, 0.84, 0.72)
			leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var wind_material := ShaderMaterial.new()
			wind_material.shader = WIND
			wind_material.set_shader_parameter("leaf_height", float(part.attachment.y))
			leaf.material = wind_material
			pivot.add_child(leaf)
			leaf_pivots.append({"node": pivot, "sprite": leaf, "origin": pivot.position,
				"angle": pivot.rotation, "group": group_index, "material": wind_material,
				"scale": leaf.scale})

func _process(delta: float) -> void:
	_elapsed += delta
	_apply_wind()

func _apply_wind() -> void:
	var fade_in := smoothstep(0.0, 2.0, _elapsed)
	# One passing breeze. All leaves in a cluster share its direction and phase.
	# Broad positive pulses bend right, then relax smoothly; no independent flapping.
	for group in wind_groups:
		var t: float = _elapsed * 1.25 - float(group.delay)
		var pulse := 0.5 - 0.5 * cos(t * TAU / 9.0)
		var envelope := pulse * pulse
		var strength := 0.82 + 0.18 * sin(t * TAU / 27.0)
		group.offset = Vector2(11.0, -1.4) * envelope * strength * fade_in
	for entry in leaf_pivots:
		var displacement: Vector2 = wind_groups[int(entry.group)].offset
		# Convert the common tree-space direction into each sprite's local axes.
		displacement = displacement.rotated(-float(entry.angle)) / entry.scale
		(entry.material as ShaderMaterial).set_shader_parameter("wind_offset", displacement)
