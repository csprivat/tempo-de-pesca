class_name ArthurAct2EquipmentRig
extends Node2D

enum TerminalState { HIDDEN, SETTLED, HOOKED_TO_FISH }

## Phase 5B presentation component. Fishing state, lure movement and cleanup
## remain authoritative in ArthurFishingFoundation.

const ROD_SCALE: float = 0.2
const TERMINAL_SCALE: float = 0.16
const WORM_SCALE: float = 0.011
const DOUGH_SCALE: float = 0.014
const ROD_GRIP_PIVOT := Vector2(160.0, 256.0)
const ROD_TIP_PIVOT := Vector2(944.0, 256.0)
const ROD_REEL_AXIS_PIVOT := Vector2(256.0, 336.0)
const ROD_TIP_OFFSET := (ROD_TIP_PIVOT - ROD_GRIP_PIVOT) * ROD_SCALE
# The near hand covers a short length of cork ahead of the attachment point.
const ROD_FRONT_HAND_OVERLAP: float = 5.0
const MARE_MANSA_SCALE: float = 0.10889
# The approved Maré Mansa image has a different 1774x887 canvas and authored
# axis than the 1024x512 Phase 5B rods. These pivots sit on its rear cork grip
# and the final opaque tip respectively; keeping them resource-specific makes
# RodGrip the mirror/rotation authority without moving the shared hand anchors.
const MARE_MANSA_GRIP_PIVOT := Vector2(256.0, 400.0)
const MARE_MANSA_TIP_PIVOT := Vector2(1696.0, 405.0)
const HOOK_MOUTH_CONTACT_PIVOT := Vector2(78.0, 65.0)
const HOOK_CONNECTION_PIVOT := Vector2(64.0, 16.0)
const SINKER_LINE_PIVOT := Vector2(48.0, 16.0)
const PLUG_TOW_PIVOT := Vector2(224.0, 64.0)
const PLUG_BITE_OFFSET := (Vector2(156.0, 87.0) - PLUG_TOW_PIVOT) * TERMINAL_SCALE
const NATURAL_RIG_SPACING: float = 24.0
# Keep the main line at the sinker as the hook sprite scale changes.
const HOOK_LINE_ATTACHMENT_PIVOT := HOOK_CONNECTION_PIVOT - Vector2(0.0, NATURAL_RIG_SPACING) / TERMINAL_SCALE
# Visible extents from the source textures, measured from their attachment points.
const MAX_TERMINAL_HORIZONTAL_EXTENT: float = 162.0 * TERMINAL_SCALE
const MAX_NATURAL_TERMINAL_ABOVE_ENDPOINT: float = 16.0 * TERMINAL_SCALE
# Rounded up to include the bait fitted to the hook.
const MAX_NATURAL_TERMINAL_BELOW_ENDPOINT: float = 40.0
const MAX_PLUG_TERMINAL_ABOVE_ENDPOINT: float = 32.0 * TERMINAL_SCALE
const MAX_PLUG_TERMINAL_BELOW_ENDPOINT: float = 32.0 * TERMINAL_SCALE
const MAX_TERMINAL_ABOVE_ENDPOINT: float = MAX_PLUG_TERMINAL_ABOVE_ENDPOINT
const MAX_TERMINAL_BELOW_ENDPOINT: float = MAX_NATURAL_TERMINAL_BELOW_ENDPOINT
const PLUG_MOVING_WOBBLE_RADIANS: float = deg_to_rad(4.0)
const PLUG_PAUSED_BOB: float = 1.5

const ROD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/acts/act_2/equipment/fishing/rod_act2_slot_01_right_v1.png"),
	preload("res://assets/acts/act_2/equipment/fishing/rod_act2_slot_02_right_v1.png"),
	preload("res://assets/acts/act_2/equipment/fishing/rod_act2_slot_03_right_v1.png"),
]
const MARE_MANSA_TEXTURE: Texture2D = preload("res://assets/acts/act_2/equipment/mare_mansa/rod_fabio_mare_mansa_v1.png")
const ROD_HAND_DEPTH_SHADER: Shader = preload("res://shaders/rod_hand_depth.gdshader")
const HOOK_TEXTURE: Texture2D = preload(
	"res://assets/acts/act_2/equipment/fishing/universal_hook_v1.png"
)
const SINKER_TEXTURE: Texture2D = preload(
	"res://assets/acts/act_2/equipment/fishing/sinker_v1.png"
)
const PLUG_TEXTURE: Texture2D = preload(
	"res://assets/acts/act_2/equipment/fishing/midwater_plug_right_v1.png"
)
const WORM_TEXTURE: Texture2D = preload("res://assets/acts/act_1/equipment/baits/worm_bait_v1.png")
const DOUGH_TEXTURE: Texture2D = preload("res://assets/acts/act_1/equipment/baits/dough_bait_v1.png")

# Calibrated from the approved 1024x1536 action poses at Arthur's existing
# 0.2 visual scale. These positions are relative to ArthurVisual's origin;
# they do not reapply the scene's approved +24 px grounding displacement.
const AIM_GRIP_RIGHT := Vector2(-38.0, -86.0)
const CAST_GRIP_RIGHT := Vector2(64.0, -79.0)
const WAIT_GRIP_RIGHT := Vector2(29.0, -14.0)
const HOOK_GRIP_RIGHT := Vector2(24.0, -47.0)
const FIGHT_GRIP_RIGHT := Vector2(8.0, -52.0)
const WAIT_ROD_ANGLE: float = deg_to_rad(-12.0)
const HOOK_ROD_ANGLE: float = deg_to_rad(-55.0)
const FIGHT_ROD_ANGLE: float = deg_to_rad(-38.0)

@export var rod_grip_path: NodePath
@export var use_custom_grip_positions: bool = false
@export var custom_aim_grip_right := AIM_GRIP_RIGHT
@export var custom_cast_grip_right := CAST_GRIP_RIGHT
@export var custom_wait_grip_right := WAIT_GRIP_RIGHT
@export var custom_hook_grip_right := HOOK_GRIP_RIGHT
@export var custom_fight_grip_right := FIGHT_GRIP_RIGHT

@onready var rod_grip: Node2D = get_node(rod_grip_path)
@onready var rod_sprite: Sprite2D = rod_grip.get_node("RodSprite")
@onready var rod_handle_behind_hands: Sprite2D = rod_grip.get_node("RodHandleBehindHands")
@onready var rod_tip: Marker2D = rod_grip.get_node("RodTip")
@onready var rod_attachment: Node2D = rod_grip.get_parent() as Node2D
@onready var terminal_rig: Node2D = $TerminalRig
@onready var leader: Line2D = $TerminalRig/Leader
@onready var sinker: Sprite2D = $TerminalRig/Sinker
@onready var hook: Sprite2D = $TerminalRig/Hook
@onready var hook_mouth_attachment: Marker2D = (
	$TerminalRig/Hook/HookMouthAttachment
)
@onready var hook_line_attachment: Marker2D = (
	$TerminalRig/Hook/HookLineAttachment
)
@onready var plug_visual: Node2D = $TerminalRig/PlugVisual
@onready var plug_sprite: Sprite2D = $TerminalRig/PlugVisual/PlugSprite

var visual: ArthurAct2Visual
var facing_left: bool = false
var active_rod_slot: int = 0
var active_state: int = ArthurAct2Visual.State.IDLE
var active_angle: float = WAIT_ROD_ANGLE
var active_bait_id: String = ""
var terminal_session_id: int = 0
var terminal_state: TerminalState = TerminalState.HIDDEN
var hooked_fish: FishAI = null
var _presentation_time: float = 0.0
var _hooked_endpoint_diagnostic_reported: bool = false
var natural_bait_sprite: Sprite2D

# Optional frame-specific hand anchors for multi-frame action animation. Empty
# arrays preserve every approved Act II/III state anchor exactly.
@export var aim_grips_by_frame := PackedVector2Array()
@export var cast_grips_by_frame := PackedVector2Array()
@export var wait_grips_by_frame := PackedVector2Array()
@export var hook_grips_by_frame := PackedVector2Array()
@export var fight_grips_by_frame := PackedVector2Array()
@export var cast_angle_offsets_by_frame := PackedFloat32Array()

func _ready() -> void:
	assert(not rod_grip_path.is_empty())
	assert(rod_attachment != null)
	assert(not rod_grip.top_level)
	terminal_rig.top_level = true
	_configure_rod_layer(rod_handle_behind_hands, false)
	_configure_rod_layer(rod_sprite, true)
	_apply_active_rod_visual()
	sinker.texture = SINKER_TEXTURE
	sinker.centered = false
	sinker.position = -SINKER_LINE_PIVOT * TERMINAL_SCALE
	sinker.scale = Vector2.ONE * TERMINAL_SCALE
	hook.texture = HOOK_TEXTURE
	hook.centered = false
	hook.position = Vector2(0.0, NATURAL_RIG_SPACING) - HOOK_CONNECTION_PIVOT * TERMINAL_SCALE
	hook.scale = Vector2.ONE * TERMINAL_SCALE
	hook_mouth_attachment.position = HOOK_MOUTH_CONTACT_PIVOT
	hook_line_attachment.position = HOOK_LINE_ATTACHMENT_PIVOT
	natural_bait_sprite = Sprite2D.new()
	natural_bait_sprite.name = "NaturalBait"
	natural_bait_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	natural_bait_sprite.position = hook.position + HOOK_MOUTH_CONTACT_PIVOT * TERMINAL_SCALE
	natural_bait_sprite.z_index = 1
	terminal_rig.add_child(natural_bait_sprite)
	plug_sprite.texture = PLUG_TEXTURE
	plug_sprite.centered = false
	plug_sprite.position = -PLUG_TOW_PIVOT * TERMINAL_SCALE
	plug_sprite.scale = Vector2.ONE * TERMINAL_SCALE
	leader.width = 1.25
	leader.default_color = Color(0.94, 0.94, 0.94, 0.8)
	leader.antialiased = true
	leader.clear_points()
	leader.add_point(Vector2.ZERO)
	leader.add_point(Vector2(0.0, NATURAL_RIG_SPACING))
	rod_grip.visible = false
	terminal_rig.visible = false

static func rod_slot_for_level(rod_level: int) -> int:
	if rod_level == 2:
		return 1
	if rod_level >= 3:
		return 2
	return 0

func bind_visual(arthur_visual: ArthurAct2Visual) -> void:
	visual = arthur_visual
	if not visual.presentation_frame_changed.is_connected(_on_visual_frame_changed):
		visual.presentation_frame_changed.connect(_on_visual_frame_changed)
	_refresh_rod_transform()

func configure_rod_level(rod_level: int) -> void:
	active_rod_slot = rod_slot_for_level(rod_level)
	_apply_active_rod_visual()

func get_active_rod_id() -> String:
	return GameState.equipped_rod_id

func is_mare_mansa_active() -> bool:
	return get_active_rod_id() == "rod_fabio"

func has_active_reel() -> bool:
	# The default rods shown before the gift also have reels. An empty
	# equipment ID uses ROD_TEXTURES[active_rod_slot], not the ACT I rod.
	return is_mare_mansa_active() or (active_rod_slot >= 0 and active_rod_slot < ROD_TEXTURES.size())

func set_facing_left(value: bool) -> void:
	facing_left = value
	_refresh_rod_transform()

func apply_rod_state(state: int, aim_or_cast_angle: float = WAIT_ROD_ANGLE) -> void:
	active_state = state
	match state:
		ArthurAct2Visual.State.AIM, ArthurAct2Visual.State.CAST:
			active_angle = aim_or_cast_angle
			rod_grip.visible = true
		ArthurAct2Visual.State.WAIT:
			active_angle = WAIT_ROD_ANGLE
			rod_grip.visible = true
		ArthurAct2Visual.State.HOOK:
			active_angle = HOOK_ROD_ANGLE
			rod_grip.visible = true
		ArthurAct2Visual.State.FIGHT:
			active_angle = FIGHT_ROD_ANGLE
			rod_grip.visible = true
		_:
			rod_grip.visible = false
	_refresh_rod_transform()

func get_rod_tip() -> Marker2D:
	return rod_tip

func get_projected_cast_tip_global_position(frame: int, cast_angle: float) -> Vector2:
	var grip := get_grip_position_for_state(ArthurAct2Visual.State.CAST, frame)
	var tip_offset := _get_rod_tip_offset()
	cast_angle = _get_cast_rod_angle(frame, cast_angle)
	if facing_left:
		grip.x = -grip.x
		tip_offset.x = -tip_offset.x
		cast_angle = -cast_angle
	return visual.to_global(grip) + rod_attachment.global_transform.basis_xform(tip_offset.rotated(cast_angle))

func _get_cast_rod_angle(frame: int, aim_angle: float) -> float:
	if frame >= 0 and frame < cast_angle_offsets_by_frame.size():
		return aim_angle + cast_angle_offsets_by_frame[frame]
	return aim_angle

func get_grip_position_for_state(state: int, frame: int = -1) -> Vector2:
	var frame_grips := _get_frame_grips_for_state(state)
	if frame >= 0 and frame < frame_grips.size():
		return frame_grips[frame]
	match state:
		ArthurAct2Visual.State.AIM:
			return custom_aim_grip_right if use_custom_grip_positions else AIM_GRIP_RIGHT
		ArthurAct2Visual.State.CAST:
			return custom_cast_grip_right if use_custom_grip_positions else CAST_GRIP_RIGHT
		ArthurAct2Visual.State.WAIT:
			return custom_wait_grip_right if use_custom_grip_positions else WAIT_GRIP_RIGHT
		ArthurAct2Visual.State.HOOK:
			return custom_hook_grip_right if use_custom_grip_positions else HOOK_GRIP_RIGHT
		ArthurAct2Visual.State.FIGHT:
			return custom_fight_grip_right if use_custom_grip_positions else FIGHT_GRIP_RIGHT
		_:
			return Vector2.ZERO

func _get_frame_grips_for_state(state: int) -> PackedVector2Array:
	match state:
		ArthurAct2Visual.State.AIM:
			return aim_grips_by_frame
		ArthurAct2Visual.State.CAST:
			return cast_grips_by_frame
		ArthurAct2Visual.State.WAIT:
			return wait_grips_by_frame
		ArthurAct2Visual.State.HOOK:
			return hook_grips_by_frame
		ArthurAct2Visual.State.FIGHT:
			return fight_grips_by_frame
	return PackedVector2Array()

func has_explicit_transform_for_state(state: int) -> bool:
	return state in [
		ArthurAct2Visual.State.AIM,
		ArthurAct2Visual.State.CAST,
		ArthurAct2Visual.State.WAIT,
		ArthurAct2Visual.State.HOOK,
		ArthurAct2Visual.State.FIGHT,
	]

func configure_terminal(bait_id: String, terminal_global_position: Vector2) -> void:
	active_bait_id = bait_id
	hooked_fish = null
	terminal_state = TerminalState.SETTLED
	_hooked_endpoint_diagnostic_reported = false
	terminal_session_id += 1
	_presentation_time = 0.0
	terminal_rig.global_position = terminal_global_position
	terminal_rig.visible = true
	var uses_plug := EquipmentRegistry.is_artificial_bait(bait_id)
	plug_sprite.texture = preload(EquipmentRegistry.BOTTOM_LURE_ART) if bait_id == EquipmentRegistry.BAIT_BOTTOM_LURE_ID else PLUG_TEXTURE
	plug_sprite.self_modulate = EquipmentRegistry.get_bait_tint(bait_id)
	plug_visual.visible = uses_plug
	sinker.visible = not uses_plug
	hook.visible = not uses_plug
	leader.visible = not uses_plug
	natural_bait_sprite.visible = bait_id in ["minhoca", "massa"]
	if bait_id == "minhoca":
		natural_bait_sprite.texture = WORM_TEXTURE
		natural_bait_sprite.scale = Vector2.ONE * WORM_SCALE
	elif bait_id == "massa":
		natural_bait_sprite.texture = DOUGH_TEXTURE
		natural_bait_sprite.scale = Vector2.ONE * DOUGH_SCALE
	plug_visual.position = Vector2.ZERO
	plug_visual.rotation = 0.0

func update_terminal(
	terminal_global_position: Vector2,
	delta: float,
	is_retrieving: bool,
	travel_direction: float
) -> void:
	if not terminal_rig.visible:
		return
	if terminal_state == TerminalState.HOOKED_TO_FISH:
		synchronize_hooked_terminal()
		return
	terminal_rig.global_position = terminal_global_position
	if not EquipmentRegistry.is_artificial_bait(active_bait_id):
		return
	_presentation_time += maxf(delta, 0.0)
	plug_visual.scale.x = -1.0 if travel_direction < 0.0 else 1.0
	if is_retrieving:
		plug_visual.position = Vector2.ZERO
		plug_visual.rotation = sin(_presentation_time * 8.0) * PLUG_MOVING_WOBBLE_RADIANS
	else:
		plug_visual.position = Vector2(0.0, sin(_presentation_time * 2.5) * PLUG_PAUSED_BOB)
		plug_visual.rotation = 0.0

func get_terminal_line_point() -> Vector2:
	return terminal_rig.global_position

func enter_hooked_mode(fish: FishAI) -> void:
	assert(fish != null and is_instance_valid(fish))
	assert(fish.has_authoritative_mouth_anchor())
	hooked_fish = fish
	terminal_state = TerminalState.HOOKED_TO_FISH
	_hooked_endpoint_diagnostic_reported = false
	if EquipmentRegistry.is_artificial_bait(active_bait_id):
		plug_visual.position = Vector2.ZERO
		plug_visual.rotation = 0.0
	synchronize_hooked_terminal()

func synchronize_hooked_terminal() -> void:
	if (
		terminal_state != TerminalState.HOOKED_TO_FISH
		or hooked_fish == null
		or not is_instance_valid(hooked_fish)
		or not hooked_fish.has_authoritative_mouth_anchor()
	):
		_report_invalid_hooked_endpoint_once()
		return
	if EquipmentRegistry.is_artificial_bait(active_bait_id):
		plug_visual.scale.x = -1.0 if hooked_fish.sprite.flip_h else 1.0
	var mouth_position := hooked_fish.get_mouth_anchor_global_position()
	terminal_rig.global_position += (
		mouth_position - get_bait_contact_global_position()
	)

func get_bait_contact_global_position() -> Vector2:
	if EquipmentRegistry.is_artificial_bait(active_bait_id):
		return plug_visual.to_global(PLUG_BITE_OFFSET)
	return hook_mouth_attachment.global_position

func get_hook_mouth_attachment_global_position() -> Vector2:
	if terminal_state != TerminalState.HOOKED_TO_FISH:
		_report_invalid_hooked_endpoint_once()
		return terminal_rig.global_position
	return get_bait_contact_global_position()

func get_hook_line_attachment_global_position() -> Vector2:
	return hook_line_attachment.global_position

func get_line_terminal_attachment_global_position() -> Vector2:
	if EquipmentRegistry.is_artificial_bait(active_bait_id):
		return plug_visual.global_position
	return hook_line_attachment.global_position

func leave_hooked_mode() -> void:
	hooked_fish = null
	terminal_state = (
		TerminalState.SETTLED
		if terminal_rig.visible
		else TerminalState.HIDDEN
	)
	_hooked_endpoint_diagnostic_reported = false

func is_hooked_to_fish() -> bool:
	return terminal_state == TerminalState.HOOKED_TO_FISH

func is_plug_active() -> bool:
	return terminal_rig.visible and EquipmentRegistry.is_artificial_bait(active_bait_id)

func clear_terminal() -> void:
	active_bait_id = ""
	hooked_fish = null
	terminal_state = TerminalState.HIDDEN
	terminal_rig.visible = false
	plug_visual.position = Vector2.ZERO
	plug_visual.rotation = 0.0
	_presentation_time = 0.0
	_hooked_endpoint_diagnostic_reported = false

func _report_invalid_hooked_endpoint_once() -> void:
	if _hooked_endpoint_diagnostic_reported:
		return
	_hooked_endpoint_diagnostic_reported = true
	push_error("[ArthurAct2EquipmentRig] Invalid HOOKED_TO_FISH endpoint")

func _apply_active_rod_visual() -> void:
	if is_mare_mansa_active():
		_apply_rod_texture(MARE_MANSA_TEXTURE, MARE_MANSA_GRIP_PIVOT, MARE_MANSA_SCALE)
	else:
		_apply_rod_texture(ROD_TEXTURES[active_rod_slot], ROD_GRIP_PIVOT, ROD_SCALE)
	rod_tip.position = _get_rod_tip_offset()

func _get_rod_tip_offset() -> Vector2:
	if is_mare_mansa_active():
		return (MARE_MANSA_TIP_PIVOT - MARE_MANSA_GRIP_PIVOT) * MARE_MANSA_SCALE
	return ROD_TIP_OFFSET

func _configure_rod_layer(layer: Sprite2D, in_front: bool) -> void:
	layer.centered = false
	var depth_material := ShaderMaterial.new()
	depth_material.shader = ROD_HAND_DEPTH_SHADER
	depth_material.set_shader_parameter("in_front", in_front)
	layer.material = depth_material

func _apply_rod_texture(texture: Texture2D, pivot: Vector2, texture_scale: float) -> void:
	var grip_u := (pivot.x + ROD_FRONT_HAND_OVERLAP / texture_scale) / texture.get_width()
	for layer: Sprite2D in [rod_handle_behind_hands, rod_sprite]:
		layer.texture = texture
		layer.position = -pivot * texture_scale
		layer.scale = Vector2.ONE * texture_scale
		(layer.material as ShaderMaterial).set_shader_parameter("grip_u", grip_u)

func _refresh_rod_transform() -> void:
	if visual == null or not is_instance_valid(visual):
		return
	var frame := visual.get_current_frame()
	var grip := get_grip_position_for_state(active_state, frame)
	if facing_left:
		grip.x = -grip.x
	rod_grip.position = rod_attachment.to_local(visual.to_global(grip))
	rod_grip.scale = Vector2(-1.0 if facing_left else 1.0, 1.0)
	var angle := active_angle
	if active_state == ArthurAct2Visual.State.CAST:
		angle = _get_cast_rod_angle(frame, angle)
	rod_grip.rotation = -angle if facing_left else angle

func _on_visual_frame_changed(state: int, _frame: int) -> void:
	if state == active_state:
		_refresh_rod_transform()
