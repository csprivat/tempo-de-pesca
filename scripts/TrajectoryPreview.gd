class_name TrajectoryPreview
extends Node2D

const DOT_RADIUS: float = 3.75
const START_ALPHA: float = 0.68
const END_ALPHA: float = 0.18
const DOT_COLOR := Color(1.0, 1.0, 1.0, 1.0)

var preview_points: PackedVector2Array = PackedVector2Array()

func set_preview_points(points: PackedVector2Array) -> void:
	preview_points = points
	queue_redraw()

func clear_preview() -> void:
	preview_points.clear()
	queue_redraw()

func _draw() -> void:
	var point_count := preview_points.size()
	if point_count == 0:
		return
	for point_index in range(point_count):
		var ratio := float(point_index) / float(max(point_count - 1, 1))
		var color := DOT_COLOR
		color.a = lerp(START_ALPHA, END_ALPHA, ratio)
		draw_circle(to_local(preview_points[point_index]), DOT_RADIUS, color)
