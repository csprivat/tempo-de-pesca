extends Node2D

## Visual only; disable this node to restore the original presentation.
@export var enabled := true:
	set(value):
		enabled = value
		queue_redraw()
@export_range(0.0, 1.0, 0.01) var strength := 0.90:
	set(value):
		strength = value
		queue_redraw()
@export var radius := Vector2(96.0, 12.0)
@export var shadow_color := Color(0.08, 0.10, 0.12):
	set(value):
		shadow_color = value
		queue_redraw()
@onready var arthur: CharacterBody2D = get_parent().get_parent() as CharacterBody2D

func _process(delta: float) -> void:
	if not enabled or not is_instance_valid(arthur):
		return
	# A very small stretch eases in as the character starts walking.
	var movement := clampf(absf(arthur.velocity.x) / 260.0, 0.0, 1.0)
	scale.x = lerpf(scale.x, 1.0 + movement * 0.05, minf(delta * 6.0, 1.0))

func _draw() -> void:
	if not enabled:
		return
	# Layered translucent ellipses give the contact a soft falloff.
	for layer in range(12, 0, -1):
		var fraction := float(layer) / 12.0
		var points := PackedVector2Array()
		for segment in range(48):
			var angle := TAU * float(segment) / 48.0
			points.append(Vector2(cos(angle) * radius.x * fraction, sin(angle) * radius.y * fraction))
		draw_colored_polygon(points, Color(shadow_color, strength * 0.075))
