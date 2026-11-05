extends Node2D

const GRASS := preload("res://assets/acts/act_3/landscape/pituacu/ambiente/tufos_margem_v1.png")
const CLOUDS := preload("res://assets/acts/act_3/landscape/pituacu/ambiente/nuvens_dia_v1.png")
const WIND := preload("res://shaders/pituacu_grass_wind.gdshader")
var elapsed := 0.0
var clouds: Array[Dictionary] = []
var cloud_layers: Array[Node2D] = []
const CLOUD_FOLLOW := [0.72, 0.46, 0.18]
var cloud_coverage_ratio := 1.0
var tufts: Array[Sprite2D] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 31057
	_add_clouds()
	_add_grass()
	var birds := Node2D.new()
	birds.name = "Birds"
	birds.z_index = -2
	birds.set_script(preload("res://scripts/PituacuBirds.gd"))
	add_child(birds)

func _atlas_used(texture: Texture2D, region: Rect2i) -> AtlasTexture:
	var used := texture.get_image().get_region(region).get_used_rect()
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(region.position + used.position, used.size)
	return atlas

func _add_clouds() -> void:
	var surface := get_parent().get_node("SurfaceArt")
	for depth in range(3):
		var layer := Node2D.new()
		layer.name = ["CloudsFar", "CloudsMiddle", "CloudsNear"][depth]
		layer.position = Vector2(1920, 540)
		layer.scale = Vector2(2.2, 1.5)
		surface.add_child(layer)
		# Keep every cloud layer behind buildings, distant forest and lagoon.
		surface.move_child(layer, surface.get_node("Sky").get_index() + 1 + depth)
		cloud_layers.append(layer)
	var cell := CLOUDS.get_width() / 3
	var baseline_area := 0.0
	var new_area := 0.0
	var extra_rng := RandomNumberGenerator.new()
	extra_rng.seed = 31901
	for i in range(9):
		# Retain the original seven random samples so grass placement stays stable.
		var source_rng := rng if i < 7 else extra_rng
		var cloud := Sprite2D.new()
		cloud.texture = _atlas_used(CLOUDS, Rect2i((i % 3) * cell, 0, cell, CLOUDS.get_height()))
		var feather := ShaderMaterial.new()
		feather.shader = preload("res://shaders/pituacu_cloud_feather.gdshader")
		var region := (cloud.texture as AtlasTexture).region
		feather.set_shader_parameter("region_start", region.position / CLOUDS.get_size())
		feather.set_shader_parameter("region_extent", region.size / CLOUDS.get_size())
		cloud.material = feather
		cloud.position = Vector2(-1050.0 + i * 260.0, -225.0 + float(i % 3) * 87.0)
		cloud.scale = Vector2.ONE * source_rng.randf_range(0.23, 0.38)
		cloud.modulate.a = source_rng.randf_range(0.48, 0.72)
		var speed := source_rng.randf_range(0.65, 1.3)
		var area := cloud.texture.get_width() * cloud.texture.get_height() * cloud.scale.x * cloud.scale.y * cloud.modulate.a
		if i < 7:
			baseline_area += area
		var depth := i % 3
		cloud.scale *= [0.88, 1.0, 1.08][depth]
		cloud.modulate.a *= [0.84, 0.94, 1.0][depth]
		new_area += cloud.texture.get_width() * cloud.texture.get_height() * cloud.scale.x * cloud.scale.y * cloud.modulate.a
		cloud_layers[depth].add_child(cloud)
		clouds.append({"node": cloud, "origin": cloud.position, "speed": speed * [0.65, 1.0, 1.25][depth]})
	# Add formations while targeting +20% projected, opacity-weighted coverage.
	# Individual cloud sizes remain close to the previously approved small scale.
	var factor := sqrt(baseline_area * 1.20 / new_area)
	for entry in clouds:
		(entry.node as Sprite2D).scale *= factor
	cloud_coverage_ratio = new_area * factor * factor / baseline_area

func _add_grass() -> void:
	var cell := GRASS.get_width() / 3
	var textures: Array[AtlasTexture] = []
	for i in range(3):
		textures.append(_atlas_used(GRASS, Rect2i(i * cell, 0, cell, GRASS.get_height())))
	# Clusters bordering open fishing spots; never follow the camera or shift the bank.
	for cluster in [880.0, 1110.0, 1400.0, 1790.0, 2200.0, 2580.0, 2990.0, 3220.0]:
		for i in range(rng.randi_range(2, 4)):
			var tuft := Sprite2D.new()
			tuft.texture = textures[rng.randi_range(0, 2)]
			tuft.centered = false
			tuft.offset = Vector2(-tuft.texture.get_width() * 0.5, -tuft.texture.get_height())
			tuft.position = Vector2(cluster + rng.randf_range(-60, 60), rng.randf_range(1029, 1043))
			var factor := rng.randf_range(21.0, 44.0) / tuft.texture.get_height()
			tuft.scale = Vector2(factor * rng.randf_range(0.85, 1.2), factor)
			tuft.flip_h = rng.randf() > 0.5
			var material := ShaderMaterial.new()
			material.shader = WIND
			material.set_shader_parameter("phase", rng.randf_range(0, TAU))
			material.set_shader_parameter("amplitude", rng.randf_range(9, 18))
			material.set_shader_parameter("plant_height", float(tuft.texture.get_height()))
			tuft.material = material
			add_child(tuft)
			tufts.append(tuft)

func _process(delta: float) -> void:
	elapsed += delta
	var camera := get_parent().get_node("Arthur/CameraRig/Camera2D") as Camera2D
	var camera_delta := camera.get_screen_center_position().x - 2040.0
	for depth in range(cloud_layers.size()):
		cloud_layers[depth].position.x = 1920.0 + camera_delta * CLOUD_FOLLOW[depth]
	for entry in clouds:
		var cloud := entry.node as Sprite2D
		var origin: Vector2 = entry.origin
		cloud.position.x = wrapf(origin.x + elapsed * float(entry.speed), -1400, 1400)
	queue_redraw()

func _draw() -> void:
	# Short, muted freshwater ripples below the bank, never white surf or bite rings.
	for i in range(17):
		var cycle := fmod(elapsed * 0.13 + i * 0.37, 1.0)
		var x := 750.0 + i * 144.0 + sin(i * 4.3) * 40.0
		var y := 1062.0 + sin(x * 0.014) * 4.0 + cycle * 12.0
		var alpha := sin(cycle * PI) * 0.17
		var line := PackedVector2Array()
		for p in range(13):
			line.append(Vector2(x + p * 5.0, y + sin(p * 0.35 + i) * 1.5))
		draw_polyline(line, Color(0.36, 0.58, 0.52, alpha), 1.4, true)
	# A few tiny wind-driven leaves, with no circular splashes or gameplay signals.
	for i in range(4):
		var x := 1190.0 + i * 470.0 + sin(elapsed * 0.09 + i) * 17.0
		var y := 1072.0 + sin(elapsed * 0.24 + i * 2.3) * 2.0
		var leaf := PackedVector2Array([Vector2(x - 4, y), Vector2(x, y - 1.8),
			Vector2(x + 4, y + 0.4), Vector2(x, y + 1.7)])
		draw_colored_polygon(leaf, Color(0.35, 0.35, 0.18, 0.6))
