extends Sprite2D

func _ready() -> void:
	var detail := ShaderMaterial.new()
	detail.shader = preload("res://shaders/pituacu_shore_detail.gdshader")
	detail.set_shader_parameter("shore_left", preload("res://assets/acts/act_3/landscape/pituacu/parallax/pituacu_vegetacao_esquerda_v1.png"))
	detail.set_shader_parameter("shore_center", preload("res://assets/acts/act_3/landscape/pituacu/parallax/pituacu_vegetacao_centro_v1.png"))
	detail.set_shader_parameter("shore_right", preload("res://assets/acts/act_3/landscape/pituacu/parallax/pituacu_vegetacao_direita_v1.png"))
	material = detail
