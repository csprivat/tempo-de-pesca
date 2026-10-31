extends AnimatedSprite2D

## Presentation follows the NPC's world movement; this node never moves him.
@export var idle_native_scale: float = 4.5188
@export var walk_native_scale: float = 5.0382023
@export var idle_ground_y: float = 500.0
@export var walk_ground_y: float = 486.0
@export var nominal_walk_speed: float = 100.0
@export var follow_parent_movement: bool = true

var _previous_parent_position := Vector2.ZERO

func _ready() -> void:
	_previous_parent_position = get_parent().global_position
	_apply_animation(false, 1.0)

func _process(delta: float) -> void:
	var current_position: Vector2 = get_parent().global_position
	var displacement := current_position - _previous_parent_position
	_previous_parent_position = current_position
	if not follow_parent_movement:
		return
	var walking := absf(displacement.x) > 0.01
	if walking:
		flip_h = displacement.x < 0.0
	var speed := absf(displacement.x) / maxf(delta, 0.0001)
	_apply_animation(walking, speed / maxf(nominal_walk_speed, 0.001))

func _apply_animation(walking: bool, speed_ratio: float) -> void:
	var next_animation: StringName = &"walk" if walking else &"idle"
	var native_scale := walk_native_scale if walking else idle_native_scale
	scale = Vector2.ONE * native_scale
	offset = Vector2(-256.0, -(walk_ground_y if walking else idle_ground_y))
	speed_scale = clampf(speed_ratio, 0.15, 1.6) if walking else 1.0
	if animation != next_animation or not is_playing():
		play(next_animation)
