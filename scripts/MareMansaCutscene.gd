class_name MareMansaCutscene
extends CanvasLayer

signal completed
signal completion_failed(message: String)

const Motion = preload("res://scripts/UIMotion.gd")
const REFERENCE_SIZE := Vector2(1920.0, 1080.0)
const ADVANCE_DEBOUNCE_MSEC: int = 180
const ROD_ID: String = "rod_fabio"
const ACT_ID: String = "act_2"

@onready var reference_canvas: Control = $ReferenceCanvas
@onready var cloud_animation: AnimationPlayer = $ReferenceCanvas/CloudAnimationPlayer
@onready var ambient_animation: AnimationPlayer = $ReferenceCanvas/AmbientAnimationPlayer
@onready var shot_animation: AnimationPlayer = $ReferenceCanvas/ShotAnimationPlayer
@onready var shot_01_actor_plate: Sprite2D = $ReferenceCanvas/ActorPlates/Shot01ActorPlate
@onready var shot_02_actor_plate: Sprite2D = $ReferenceCanvas/ActorPlates/Shot02ActorPlate
@onready var shot_03_actor_plate: Sprite2D = $ReferenceCanvas/ActorPlates/Shot03ActorPlate
@onready var dialogue_panel: PanelContainer = $ReferenceCanvas/Presentation/DialoguePanel
@onready var speaker_label: Label = $ReferenceCanvas/Presentation/DialoguePanel/Margin/VBox/Speaker
@onready var dialogue_label: Label = $ReferenceCanvas/Presentation/DialoguePanel/Margin/VBox/Dialogue
@onready var reward_card: PanelContainer = $ReferenceCanvas/Presentation/RewardCard
@onready var save_error: Label = $ReferenceCanvas/Presentation/SaveError

var _shot_index: int = 0
var _transition_ready: bool = false
var _completion_started: bool = false
var _completion_emitted: bool = false
var _last_advance_msec: int = -ADVANCE_DEBOUNCE_MSEC
var _previous_tree_paused: bool = false
var _reward_effect: AnimatedSprite2D

func _ready() -> void:
	_apply_identity()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_tree_paused = get_tree().paused
	get_tree().paused = true
	get_viewport().size_changed.connect(_fit_reference_canvas)
	shot_animation.animation_finished.connect(_on_shot_animation_finished)
	_fit_reference_canvas()
	cloud_animation.play(&"cloud_drift")
	ambient_animation.play(&"ambient_motion")
	_show_shot(0)

func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = _previous_tree_paused

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	var confirm_pressed := event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton:
		confirm_pressed = (
			event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT
		)
	if confirm_pressed:
		get_viewport().set_input_as_handled()
		request_advance()

func request_advance() -> bool:
	var now := Time.get_ticks_msec()
	if (
		not _transition_ready
		or _completion_started
		or now - _last_advance_msec < ADVANCE_DEBOUNCE_MSEC
	):
		return false
	_last_advance_msec = now
	if _shot_index < 2:
		_show_shot(_shot_index + 1)
		return true
	_complete_reward()
	return true

func get_shot_index() -> int:
	return _shot_index

func is_transition_ready() -> bool:
	return _transition_ready

func _show_shot(index: int) -> void:
	assert(index >= 0 and index <= 2)
	_shot_index = index
	_transition_ready = false
	save_error.visible = false
	match index:
		0:
			shot_01_actor_plate.visible = true
			dialogue_panel.visible = true
			speaker_label.text = "FÁBIO"
			dialogue_label.text = tr("ui_fabio_gift")
			Motion.reveal_text(speaker_label)
			Motion.reveal_text(dialogue_label, Motion.TEXT_STAGGER_SECONDS)
			shot_animation.play(&"shot_1")
		1:
			shot_02_actor_plate.visible = true
			speaker_label.text = "ARTHUR"
			dialogue_label.text = tr("ui_arthur_thanks")
			Motion.reveal_text(speaker_label)
			Motion.reveal_text(dialogue_label, Motion.TEXT_STAGGER_SECONDS)
			shot_animation.play(&"shot_2")
		2:
			shot_03_actor_plate.visible = true
			reward_card.visible = true
			UISkin.play_reward(_reward_effect)
			shot_animation.play(&"shot_3")

func _on_shot_animation_finished(animation_name: StringName) -> void:
	if animation_name in [&"shot_1", &"shot_2", &"shot_3"]:
		_transition_ready = true

func _fit_reference_canvas() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var safe_scale := minf(
		viewport_size.x / REFERENCE_SIZE.x,
		viewport_size.y / REFERENCE_SIZE.y
	)
	reference_canvas.scale = Vector2.ONE * safe_scale
	reference_canvas.position = (viewport_size - REFERENCE_SIZE * safe_scale) * 0.5

func _complete_reward() -> void:
	_completion_started = true
	if not GameState.pending_mare_mansa_cutscene:
		_fail_completion("A recompensa pendente não está disponível.")
		return
	var previous_unlocked: Array[String] = GameState.unlocked_rod_ids.duplicate()
	var previous_equipped: String = GameState.equipped_rod_id
	var previous_completed: Array[String] = GameState.completed_act_ids.duplicate()
	var previous_pending: bool = GameState.pending_mare_mansa_cutscene
	GameState.unlock_rod(ROD_ID)
	# Receiving the gift must not replace a stronger purchased setup.
	var should_equip_gift := GameState.rod_level <= int(EquipmentRegistry.get_rod_entry(ROD_ID).get("level", 1))
	var equipment_ready := not should_equip_gift or GameState.equip_rod(ROD_ID)
	if not GameState.has_rod(ROD_ID) or not equipment_ready:
		_restore_progression(
			previous_unlocked,
			previous_equipped,
			previous_completed,
			previous_pending
		)
		_fail_completion("Não foi possível conceder a Maré Mansa.")
		return
	GameState.complete_act(ACT_ID)
	GameState.pending_mare_mansa_cutscene = false
	if not SaveManager.save_game():
		_restore_progression(
			previous_unlocked,
			previous_equipped,
			previous_completed,
			previous_pending
		)
		_fail_completion("Não foi possível salvar. Pressione confirmar para tentar novamente.")
		return
	if not _completion_emitted:
		_completion_emitted = true
		completed.emit()
	get_tree().paused = _previous_tree_paused
	queue_free()

func _restore_progression(
	previous_unlocked: Array[String],
	previous_equipped: String,
	previous_completed: Array[String],
	previous_pending: bool
) -> void:
	GameState.unlocked_rod_ids = previous_unlocked
	GameState.equipped_rod_id = previous_equipped
	GameState.completed_act_ids = previous_completed
	GameState.pending_mare_mansa_cutscene = previous_pending

func _fail_completion(message: String) -> void:
	_completion_started = false
	save_error.text = message
	save_error.visible = true
	completion_failed.emit(message)

func _apply_identity() -> void:
	reference_canvas.theme = UISkin.THEME
	dialogue_panel.add_theme_stylebox_override("panel", UISkin.box(0.82))
	reward_card.add_theme_stylebox_override("panel", UISkin.box(0.82))
	UISkin.title(speaker_label, 30)
	speaker_label.add_theme_color_override("font_color", UISkin.GOLD)
	dialogue_label.add_theme_color_override("font_color", UISkin.SAND)
	dialogue_label.add_theme_font_size_override("font_size", 30)
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UISkin.place(reward_card, Rect2(70, 80, 550, 205))
	UISkin.title($ReferenceCanvas/Presentation/RewardCard/Margin/VBox/Title, 42)
	var message := $ReferenceCanvas/Presentation/RewardCard/Margin/VBox/Message as Label
	message.text = tr("ui_fabio_present")
	message.add_theme_color_override("font_color", UISkin.MUTED)
	message.add_theme_font_size_override("font_size", 24)
	_reward_effect = UISkin.reward_effect(reward_card, Vector2(490, 40), 0.28)
	var hint := Label.new()
	hint.text = tr("ui_dialogue_advance")
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", UISkin.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$ReferenceCanvas/Presentation.add_child(hint)
	UISkin.place(hint, Rect2(1000, 1020, 650, 36))
