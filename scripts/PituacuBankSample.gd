extends Node2D

## Reversible visual sample for the existing shore; no gameplay or collisions.
@export var enabled := true
const SOIL := preload("res://assets/acts/act_3/landscape/pituacu/parallax/pituacu_solo_amostra_v1.png")
const BLEND := preload("res://shaders/pituacu_bank_sample_blend.gdshader")
const SOIL_REGION := Rect2(25, 340, 2120, 215)

func _ready() -> void:
	visible = enabled
	if not enabled:
		set_process(false)
		return
	# Two independent small portions: Arthur's route and Cristian's position.
	_add_soil(Vector2(1950, 1000), Vector2(0.35, 0.30))
	_add_soil(Vector2(1510, 911), Vector2(0.15, 0.23))

func _add_soil(at: Vector2, factor: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = SOIL
	sprite.region_enabled = true
	sprite.region_rect = SOIL_REGION
	sprite.position = at
	sprite.scale = factor
	sprite.z_index = -1
	sprite.modulate.a = 0.68
	var material := ShaderMaterial.new()
	material.shader = BLEND
	sprite.material = material
	add_child(sprite)
