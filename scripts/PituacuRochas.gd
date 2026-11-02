extends Node2D

const ROCKS: Array[Texture2D] = [
	preload("res://assets/acts/act_3/landscape/pituacu/rochas/pedra_01.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/rochas/pedra_02.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/rochas/pedra_03.png"),
	preload("res://assets/acts/act_3/landscape/pituacu/rochas/pedra_04.png"),
]
# Visible bounds within each transparent image: width, bottom and image height.
const BOUNDS := [Vector3(1337, 847, 1024), Vector3(2084, 652, 724), Vector3(1425, 877, 1024), Vector3(1941, 671, 724)]

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var bed := get_parent() as Sprite2D
	var bed_image := bed.texture.get_image()
	for group_index in range(9):
		var center_x := -1450.0 + group_index * 350.0 + rng.randf_range(-140.0, 140.0)
		var count := 1 if group_index % 3 == 0 else rng.randi_range(2, 3)
		for member in range(count):
			var kind := rng.randi_range(0, ROCKS.size() - 1)
			var bounds: Vector3 = BOUNDS[kind]
			var size := rng.randf_range(35.0, 135.0) / bounds.x
			var rock := Sprite2D.new()
			rock.texture = ROCKS[kind]
			rock.scale = Vector2(size, size)
			rock.flip_h = rng.randi_range(0, 1) == 1
			var x := center_x + (member - (count - 1) * 0.5) * rng.randf_range(32.0, 54.0) + rng.randf_range(-12.0, 12.0)
			var ground_y := _ground_height(bed_image, x) + 12.0
			rock.position = Vector2(x, ground_y - (bounds.y - bounds.z * 0.5) * size)
			rock.modulate = Color(0.9, 0.95, 0.88, 1.0)
			add_child(rock)

func _ground_height(image: Image, local_x: float) -> float:
	# Sample several nearby pixels to ignore thin vegetation above the soil.
	var heights: Array[int] = []
	for offset in [-24, -12, 0, 12, 24]:
		var x := clampi(int(local_x + image.get_width() * 0.5) + offset, 0, image.get_width() - 1)
		for y in range(960, image.get_height()):
			if image.get_pixel(x, y).a >= 0.94:
				heights.append(y)
				break
	if heights.is_empty():
		return 450.0
	heights.sort()
	return float(heights[heights.size() / 2]) - image.get_height() * 0.5
