class_name PituacuEnvironment
extends Node2D

@export var far_parallax: float = 0.012
@export var sky_camera_follow: float = 0.55
@export var buildings_camera_follow: float = 0.25
@export var mid_parallax: float = 0.026
@export var underwater_far_parallax: float = 0.008
@export var underwater_bed_parallax: float = 0.034

@onready var player: ArthurGroundController = $Arthur
@onready var fishing: ArthurFishingFoundation = $Arthur/FishingAdapter
@onready var encounter: ShoreFishingEncounter = $Underwater/Encounter
@onready var father: CristianFishingNPC = $Cristian
@onready var camera: Camera2D = $Arthur/CameraRig/Camera2D
@onready var far_lagoon: Sprite2D = $SurfaceArt/FarLagoon
@onready var sky: Sprite2D = $SurfaceArt/Sky
@onready var buildings: Sprite2D = $SurfaceArt/Buildings
@onready var mid_opposite_shore: Sprite2D = $SurfaceArt/MidOppositeShore
@onready var playable_bank_tree: Sprite2D = $SurfaceArt/PlayableBankTree
@onready var underwater_far: Sprite2D = $Underwater/FarWater
@onready var underwater_bed: Sprite2D = $Underwater/NearBed
var _modal_locked: bool = false
var celebration_active: bool = false
var celebration_elapsed: float = 0.0
var _saved_zoom := Vector2.ONE
var _camera_tween: Tween
var _parallax_base_positions: Dictionary = {}
var _reward_effect: AnimatedSprite2D
var _celebration_title: Label
var _ending_cutscene: CanvasLayer

func _ready() -> void:
	var equipment := fishing.equipment_rig
	UnderwaterDepthGrade.apply(
		to_global(Vector2(0.0, fishing.water_surface_y)).y,
		Color(0.19, 0.56, 0.57),
		[fishing.fishing_line, equipment.leader],
		[equipment.sinker, equipment.hook, equipment.natural_bait_sprite, equipment.plug_sprite],
		$Underwater/CardumesOrnamentais.get_children(),
		encounter
	)
	var ambience := IntermittentAmbience.new()
	ambience.name = "LagoonAmbience"
	ambience.source = preload("res://assets/audio/ambience/pituacu_water_wind.ogg")
	ambience.volume_db = -6.0
	add_child(ambience)
	var panel := $Celebration/Panel as Panel
	panel.theme = UISkin.menu_theme()
	panel.add_theme_stylebox_override("panel", UISkin.menu_panel())
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -832
	panel.offset_right = 832
	panel.offset_top = -290
	panel.offset_bottom = -40
	_reward_effect = UISkin.reward_effect(panel, Vector2(80, 105))
	_celebration_title = Label.new()
	_celebration_title.text = tr("ui_act3_complete")
	UISkin.menu_title(_celebration_title, 36)
	panel.add_child(_celebration_title)
	UISkin.place(_celebration_title, Rect2(160, 16, 1340, 48))
	var text := $Celebration/Panel/Text as Label
	UISkin.place(text, Rect2(160, 72, 1340, 92))
	text.add_theme_font_size_override("font_size", 28)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var button := $Celebration/Panel/Continue as Button
	button.text = tr("continue")
	UISkin.menu_icon(button, UISkin.MENU_PLAY_ICON)
	UISkin.place(button, Rect2(1280, 180, 340, 56))
	for layer: Sprite2D in [
		sky,
		buildings,
		far_lagoon,
		mid_opposite_shore,
		playable_bank_tree,
		underwater_far,
		underwater_bed,
	]:
		_parallax_base_positions[layer] = layer.position
	encounter.capture_progression = _apply_capture_progression
	encounter.catch_committed.connect(_on_catch_committed)
	fishing.phase_changed.connect(_on_phase_changed)
	$Celebration/Panel/Continue.pressed.connect(_start_ending_cutscene)
	call_deferred("_resume_celebration")

func _process(delta: float) -> void:
	_update_parallax()
	var world_view := Rect2(camera.get_screen_center_position() - get_viewport_rect().size / camera.zoom * 0.5, get_viewport_rect().size / camera.zoom)
	father.eligible = not _modal_locked and not celebration_active and world_view.has_point(father.global_position) and fishing.current_phase in [ArthurFishingFoundation.Phase.NAVIGATE, ArthurFishingFoundation.Phase.WAIT]
	if celebration_active:
		celebration_elapsed += delta
		if celebration_elapsed >= 4.0 and not is_instance_valid(_ending_cutscene):
			_start_ending_cutscene()

func _update_parallax() -> void:
	var camera_offset_x := camera.get_screen_center_position().x - 2040.0
	sky.position.x = (_parallax_base_positions[sky] as Vector2).x + camera_offset_x * sky_camera_follow
	buildings.position.x = (_parallax_base_positions[buildings] as Vector2).x + camera_offset_x * buildings_camera_follow
	far_lagoon.position.x = (
		(_parallax_base_positions[far_lagoon] as Vector2).x
		- camera_offset_x * far_parallax
	)
	mid_opposite_shore.position.x = (
		(_parallax_base_positions[mid_opposite_shore] as Vector2).x
		- camera_offset_x * mid_parallax
	)
	# The authored bank owns gameplay contact and must not slide under feet.
	playable_bank_tree.position.x = (
		_parallax_base_positions[playable_bank_tree] as Vector2
	).x
	underwater_far.position.x = (
		(_parallax_base_positions[underwater_far] as Vector2).x
		- camera_offset_x * underwater_far_parallax
	)
	underwater_bed.position.x = (
		(_parallax_base_positions[underwater_bed] as Vector2).x
		- camera_offset_x * underwater_bed_parallax
	)

func _apply_capture_progression(species_id: String, size_class: int, narrative: bool) -> void:
	if species_id != "traira" or size_class != FishAI.SizeClass.TROPHY or not narrative:
		return
	if GameState.complete_act("act_3"):
		GameState.pending_pituacu_celebration = true

func _on_catch_committed(_context: Dictionary) -> void:
	if GameState.pending_pituacu_celebration:
		call_deferred("_resume_celebration")

func _resume_celebration() -> void:
	_refresh_objective()
	if not GameState.pending_pituacu_celebration or celebration_active:
		return
	celebration_active = true
	celebration_elapsed = 0.0
	runtime_ui_set_modal_lock(true)
	fishing.set_physics_process(false)
	encounter.set_physics_process(false)
	father.reset_presentation()
	father.suspended = true
	father.set_celebrating(true)
	player.arthur_visual.play_state(ArthurAct2Visual.State.CATCH)
	if player.arthur_visual.sprite.sprite_frames.has_animation(&"victory"):
		player.arthur_visual.sprite.play(&"victory")
	$UI.visible = false
	$SharedRuntimeUI/ActionUI.visible = false
	$Celebration.visible = true
	UISkin.play_reward(_reward_effect)
	$Celebration/Panel/Continue.grab_focus()
	$Celebration/Panel/Text.text = tr("ui_cristian_celebration")
	_saved_zoom = camera.zoom
	_camera_tween = create_tween()
	_camera_tween.tween_property(camera, "zoom", _saved_zoom * 1.06, 0.8)

func _start_ending_cutscene() -> void:
	if not celebration_active or is_instance_valid(_ending_cutscene):
		return
	$Celebration.visible = false
	_ending_cutscene = preload("res://scenes/PituacuCutscene.tscn").instantiate()
	_ending_cutscene.completed.connect(_start_final_credits)
	add_child(_ending_cutscene)

func _start_final_credits() -> void:
	var credits := preload("res://scenes/FinalCredits.tscn").instantiate()
	credits.completed.connect(_finish_final_credits)
	add_child.call_deferred(credits)

func _finish_final_credits() -> void:
	finish_celebration()
	SceneTransition.change_to("res://scenes/Main.tscn")

func finish_celebration() -> void:
	if not celebration_active:
		return
	GameState.pending_pituacu_celebration = false
	if not SaveManager.save_game():
		# Keep the pending presentation recoverable without duplicating the catch.
		GameState.pending_pituacu_celebration = true
	celebration_active = false
	if is_instance_valid(_ending_cutscene):
		_ending_cutscene.queue_free()
	if _camera_tween != null:
		_camera_tween.kill()
	camera.zoom = _saved_zoom
	$Celebration.visible = false
	$UI.visible = true
	$SharedRuntimeUI/ActionUI.visible = true
	fishing.set_physics_process(true)
	encounter.set_physics_process(true)
	father.suspended = false
	father.set_celebrating(false)
	player.arthur_visual.play_state(ArthurAct2Visual.State.IDLE)
	runtime_ui_set_modal_lock(false)
	_refresh_objective()

func _refresh_objective() -> void:
	$UI/ObjectiveLabel.text = "ATO III concluído · próxima fase liberada" if "act_3" in GameState.completed_act_ids else "Objetivo: capture a traíra troféu."

func _on_phase_changed(_phase: int) -> void:
	$Underwater.visible = player.get_node("CameraRig").has_started_fishing
	runtime_ui_set_modal_lock(_modal_locked)

func runtime_ui_can_use_navigation_actions() -> bool:
	return not celebration_active and fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE

func runtime_ui_has_exclusive_modal() -> bool:
	return celebration_active

func runtime_ui_set_modal_lock(locked: bool) -> void:
	_modal_locked = locked
	player.velocity = Vector2.ZERO
	player.movement_locked = locked or celebration_active or fishing.current_phase != ArthurFishingFoundation.Phase.NAVIGATE
	father.suspended = locked or celebration_active

func runtime_ui_permanent_equipment_changed() -> void:
	fishing.equipment_rig.configure_rod_level(GameState.rod_level)
