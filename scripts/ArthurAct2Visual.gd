extends Node2D
class_name ArthurAct2Visual

signal presentation_frame_changed(state: int, frame: int)
signal presentation_event(event_name: StringName, state: int, frame: int)

## Reusable Act II Arthur visual component (Tempo de Pesca).
##
## Visual-only: this node holds NO gameplay, physics, collision or input
## handling. It mirrors the Act I "boat_boy" convention:
##   - a rig Node2D (like PullRig) that leaves room for future pull poses;
##   - an AnimatedSprite2D renderer whose `flip_h` is the ONLY thing mirrored
##     for facing (no gameplay/collision/physics node is ever negated);
##   - fishing equipment stays external to the authored character sprites.
##
## Act II gameplay states do not exist yet, so this exposes a small, clean
## visual animation interface plus a standalone-only test selector. It does
## NOT implement movement, casting physics, fish combat, inventory,
## progression or gameplay input.

# ---------------------------------------------------------------------------
# Canonical visual states (one per approved Act II sprite pose/set).
# ---------------------------------------------------------------------------
enum State { IDLE, WALK, AIM, CAST, WAIT, HOOK, FIGHT, CATCH }

const STATE_NAMES: Array[StringName] = [
	&"idle", &"walk", &"aim", &"cast", &"wait", &"hook", &"fight", &"catch"
]

# ---------------------------------------------------------------------------
# Shared visual scale (centralized, runtime-calibratable).
# ---------------------------------------------------------------------------
# World size is shared across states. Native texture resolution is normalized
# with state_texture_scale_factors before applying this uniform world scale.
@export_range(0.01, 4.0, 0.001) var visual_scale_factor: float = 0.2

# ---------------------------------------------------------------------------
# Walk timing (centralized; SpriteFrames structure-independent).
# ---------------------------------------------------------------------------
# Legacy default; each scene can override cadence for its authored sequence.
# Change this value or call set_walk_fps() without changing SpriteFrames.
@export var walk_fps: float = 8.0
@export_range(0.05, 1.0, 0.01) var minimum_walk_speed_scale: float = 0.15

# ---------------------------------------------------------------------------
# Initial standalone state (for visual validation only).
# ---------------------------------------------------------------------------
@export var initial_state: State = State.IDLE
@export var initial_facing_left: bool = false

# ---------------------------------------------------------------------------
# Debug test cycle (standalone only; does NOT modify the Input Map).
# ---------------------------------------------------------------------------
# When this scene is run as the main scene, keys 1..8 select the canonical
# states and F toggles facing, so every animation can be selected for testing.
# It is inert when this component is instantiated under another scene (because
# get_tree().current_scene != self).
@export var debug_test_cycle: bool = true

# ---------------------------------------------------------------------------
# Ground-baseline compensation (source-image space).
# ---------------------------------------------------------------------------
# The approved sprite set deliberately uses TWO internal ground lines:
#   * walk frames         -> source ground line at y = 1340
#   * idle / action poses -> source ground line at y = 1380
# That is a 40 px difference in source-image space. Uncompensated, Arthur
# would jump vertically by (40 * visual_scale_factor) px when switching between
# walk and the idle/action poses.
#
# Compensation is done ONLY through the renderer's vertical `offset`, expressed
# in source-image pixels. Because `offset` is scaled by the sprite scale, the
# world-space correction automatically tracks `visual_scale_factor` and stays
# exact at any scale: no per-state scaling, no PNG edits, no magic numbers
# scattered per state. The reference baseline is the action-pose ground line
# (1380); walk is shifted down by the 40 px difference so its feet land on the
# same world ground line as every idle/action pose.
const SOURCE_IMAGE_HEIGHT: float = 1536.0
const SOURCE_IMAGE_CENTER_Y: float = SOURCE_IMAGE_HEIGHT / 2.0  # 768
const SOURCE_GROUND_LINE_WALK: float = 1340.0
const SOURCE_GROUND_LINE_ACTION: float = 1380.0
const SOURCE_GROUND_BASELINE_DIFFERENCE: float = SOURCE_GROUND_LINE_ACTION - SOURCE_GROUND_LINE_WALK  # 40 px

# Per-state offsets are measured in each texture's native pixels. Imported
# Act II sheets and later acts override the legacy baselines above here.
@export var state_ground_offsets_source_px := PackedFloat32Array()

# Imported sheets can use a smaller native cell than the legacy fishing poses.
# Factors are uniform on both axes; empty defaults keep other acts unchanged.
@export var state_texture_scale_factors := PackedFloat32Array()
@export var catch_hides_rod: bool = false
@export var cast_release_frame: int = -1

@onready var visual_rig: Node2D = $VisualRig
@onready var sprite: AnimatedSprite2D = $VisualRig/Sprite
@onready var test_camera: Camera2D = $TestCamera

var _current_state: State = State.IDLE
var _facing_left: bool = false
var _walk_speed_ratio: float = 0.0
var _last_event_key: String = ""

func _ready() -> void:
	_apply_visual_scale()
	_apply_walk_fps()
	set_facing_left(initial_facing_left)
	play_state(initial_state)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_sprite_frame_changed)
	_maybe_enable_test_camera()

func _apply_visual_scale() -> void:
	# Normalize native resolution, then apply the shared world scale uniformly.
	var texture_factor := 1.0
	if _current_state < state_texture_scale_factors.size():
		texture_factor = state_texture_scale_factors[_current_state]
	sprite.scale = Vector2.ONE * visual_scale_factor * texture_factor

func _apply_walk_fps() -> void:
	if sprite.sprite_frames != null:
		sprite.sprite_frames.set_animation_speed(&"walk", walk_fps)

func play_state(state: State) -> void:
	var previous_state := _current_state
	_current_state = state
	_apply_visual_scale()
	var name: StringName = STATE_NAMES[state]
	# Offset uses native texture pixels, so compensation tracks sprite scale.
	sprite.offset = Vector2(0.0, _get_ground_offset_for_state(state))
	sprite.speed_scale = _get_playback_speed_scale(state)
	sprite.play(name)
	if state == State.WALK and previous_state != State.WALK:
		# Always enter locomotion on the authored contact pose. Starting on an
		# arbitrary passing frame is perceived as a foot pop even at high FPS.
		sprite.frame = 0
	_last_event_key = ""
	_emit_presentation_event_for_frame(state, sprite.frame)

func _get_ground_offset_for_state(state: State) -> float:
	if state >= 0 and state < state_ground_offsets_source_px.size():
		return state_ground_offsets_source_px[state]
	# Reference baseline = action ground line (1380). Walk (1340) is shifted
	# down by the 40 px source difference so feet share one world ground line.
	if state == State.WALK:
		return SOURCE_GROUND_BASELINE_DIFFERENCE
	return 0.0

func set_facing_left(left: bool) -> void:
	_facing_left = left
	# ONLY the visual renderer is mirrored. Gameplay, collision, physics and
	# the world-space origin are never touched; Arthur's world position is
	# unchanged. Source assets are right-facing; left-facing is presentation
	# only (no left PNG duplicates, no reversed walk chronology).
	sprite.flip_h = left

func set_visual_scale_factor(factor: float) -> void:
	visual_scale_factor = factor
	_apply_visual_scale()

func set_walk_fps(fps: float) -> void:
	walk_fps = fps
	_apply_walk_fps()

func set_walk_speed_ratio(ratio: float) -> void:
	_walk_speed_ratio = clampf(ratio, 0.0, 1.0)
	if _current_state == State.WALK:
		sprite.speed_scale = _get_playback_speed_scale(State.WALK)

func get_walk_speed_ratio() -> float:
	return _walk_speed_ratio

func get_current_frame() -> int:
	return sprite.frame

func _get_playback_speed_scale(state: State) -> float:
	if state != State.WALK:
		return 1.0
	return maxf(minimum_walk_speed_scale, _walk_speed_ratio)

func get_current_state() -> State:
	return _current_state

func is_facing_left() -> bool:
	return _facing_left

func _on_animation_finished() -> void:
	# Non-looping poses (aim/cast/hook/catch) hold their final frame. No
	# automatic state transition is performed: this is a visual component,
	# not a gameplay state machine. Gameplay wiring is out of scope here.
	pass

func _on_sprite_frame_changed() -> void:
	presentation_frame_changed.emit(_current_state, sprite.frame)
	_emit_presentation_event_for_frame(_current_state, sprite.frame)

func _emit_presentation_event_for_frame(state: State, frame: int) -> void:
	if sprite.sprite_frames == null:
		return
	var frame_count := sprite.sprite_frames.get_frame_count(STATE_NAMES[state])
	if frame_count <= 0:
		return
	var event_name := StringName()
	match state:
		State.CAST:
			var release_frame := cast_release_frame if cast_release_frame >= 0 else roundi((frame_count - 1) * 0.4)
			if frame == clampi(release_frame, 0, frame_count - 1):
				event_name = &"cast_release"
		State.HOOK:
			if frame == clampi(roundi((frame_count - 1) * 0.5), 0, frame_count - 1):
				event_name = &"hook_pull"
		State.FIGHT:
			if frame == 0:
				event_name = &"fight_contact"
		State.CATCH:
			if frame == frame_count - 1:
				event_name = &"catch_hold"
	if event_name.is_empty():
		return
	var event_key := "%d:%d:%s" % [state, frame, event_name]
	if event_key == _last_event_key:
		return
	_last_event_key = event_key
	presentation_event.emit(event_name, state, frame)

func _maybe_enable_test_camera() -> void:
	if not debug_test_cycle:
		return
	if get_tree() == null or get_tree().current_scene != self:
		return
	if test_camera != null:
		test_camera.enabled = true

func _unhandled_input(event: InputEvent) -> void:
	if not debug_test_cycle:
		return
	if get_tree() == null or get_tree().current_scene != self:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_1: play_state(State.IDLE)
		KEY_2: play_state(State.WALK)
		KEY_3: play_state(State.AIM)
		KEY_4: play_state(State.CAST)
		KEY_5: play_state(State.WAIT)
		KEY_6: play_state(State.HOOK)
		KEY_7: play_state(State.FIGHT)
		KEY_8: play_state(State.CATCH)
		KEY_F: set_facing_left(not _facing_left)
