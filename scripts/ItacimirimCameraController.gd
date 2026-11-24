class_name ItacimirimCameraController
extends Node

@export var navigation_offset := Vector2(0.0, -374.0)
@export var fishing_offset := Vector2(0.0, -50.0)
@export var navigation_zoom := Vector2(1.0, 1.0)
@export var fishing_zoom := Vector2(1.12, 1.12)
@export var transition_duration: float = 0.65
@export var smooth_navigation_transition: bool = false
## Optional surface boundary for navigation; zero preserves other acts' framing.
@export var navigation_bottom_y: float = 0.0
@export var interacted_navigation_bottom_y: float = 0.0

@onready var player: ArthurGroundController = get_parent()
@onready var fishing: ArthurFishingFoundation = player.get_node("FishingAdapter")
@onready var camera: Camera2D = $Camera2D

var _transition: Tween
var _fishing_limit_bottom: int
var _target_bottom: int
var has_started_fishing: bool = false

func _ready() -> void:
	_fishing_limit_bottom = camera.limit_bottom
	fishing.phase_changed.connect(_on_fishing_phase_changed)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_apply_navigation_immediately()

func _on_fishing_phase_changed(phase: int) -> void:
	if phase != ArthurFishingFoundation.Phase.NAVIGATE:
		has_started_fishing = true
	var fishing_view := phase in [
		ArthurFishingFoundation.Phase.CAST,
		ArthurFishingFoundation.Phase.WAIT,
		ArthurFishingFoundation.Phase.HOOK,
		ArthurFishingFoundation.Phase.FIGHT,
		ArthurFishingFoundation.Phase.LANDING_VISUAL,
		ArthurFishingFoundation.Phase.CATCH
	]
	if smooth_navigation_transition:
		var target_bottom := _fishing_limit_bottom if fishing_view else int(_navigation_bottom())
		if target_bottom == _target_bottom:
			return
		_target_bottom = target_bottom
		_transition_to(
			fishing_offset if fishing_view else _navigation_position(),
			fishing_zoom if fishing_view else _navigation_scale(),
			target_bottom
		)
		return
	if not fishing_view and navigation_bottom_y > float(camera.limit_top):
		if _transition != null and _transition.is_valid():
			_transition.kill()
		_apply_navigation_immediately()
		return
	camera.limit_bottom = _fishing_limit_bottom
	_transition_to(fishing_offset if fishing_view else _navigation_position(), fishing_zoom if fishing_view else _navigation_scale())

func _navigation_scale() -> Vector2:
	var bottom := _navigation_bottom()
	if bottom <= float(camera.limit_top):
		return navigation_zoom
	var available_height := bottom - float(camera.limit_top)
	var minimum_zoom := get_viewport().get_visible_rect().size.y / available_height
	return navigation_zoom * maxf(1.0, minimum_zoom / navigation_zoom.y)

func get_fishing_limit_bottom() -> int:
	return _fishing_limit_bottom

func _navigation_bottom() -> float:
	return interacted_navigation_bottom_y if has_started_fishing and interacted_navigation_bottom_y > 0.0 else navigation_bottom_y

func _navigation_position() -> Vector2:
	var offset := navigation_offset
	var bottom := _navigation_bottom()
	if bottom > float(camera.limit_top):
		var half_height := get_viewport().get_visible_rect().size.y / _navigation_scale().y * 0.5
		var boundary_offset := bottom - half_height - player.global_position.y
		offset.y = boundary_offset if has_started_fishing else minf(offset.y, boundary_offset)
	return offset

func _on_viewport_size_changed() -> void:
	if fishing.current_phase in [ArthurFishingFoundation.Phase.NAVIGATE, ArthurFishingFoundation.Phase.AIM]:
		if _transition != null and _transition.is_valid():
			_transition.kill()
		_apply_navigation_immediately()

func _apply_navigation_immediately() -> void:
	if _navigation_bottom() > float(camera.limit_top):
		camera.limit_bottom = int(_navigation_bottom())
	_target_bottom = camera.limit_bottom
	camera.position = _navigation_position()
	camera.zoom = _navigation_scale()
	camera.force_update_scroll()
	camera.reset_smoothing()
	camera.force_update_scroll()

func _transition_to(target_offset: Vector2, target_zoom: Vector2, bottom_limit: int = 0) -> void:
	if _transition != null and _transition.is_valid():
		_transition.kill()
	_transition = create_tween().set_parallel(true)
	_transition.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition.tween_property(camera, "position", target_offset, transition_duration)
	_transition.tween_property(camera, "zoom", target_zoom, transition_duration)
	if bottom_limit > camera.limit_top:
		_transition.tween_property(camera, "limit_bottom", bottom_limit, transition_duration)
