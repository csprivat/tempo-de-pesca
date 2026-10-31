class_name GroundFootstepAudio
extends Node

const VOLUME_DB := -10.0
const GRASS_CONTACT_OFFSETS := [0.035, 0.052, 0.112]
const SAND: Array[AudioStream] = [
	preload("res://assets/audio/sfx/footsteps/step_sand_01.wav"),
	preload("res://assets/audio/sfx/footsteps/step_sand_02.wav"),
	preload("res://assets/audio/sfx/footsteps/step_sand_03.wav"),
	preload("res://assets/audio/sfx/footsteps/step_sand_04.wav"),
	preload("res://assets/audio/sfx/footsteps/step_sand_05.wav"),
	preload("res://assets/audio/sfx/footsteps/step_sand_06.wav"),
]
const GRASS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/footsteps/step_grass_01.wav"),
	preload("res://assets/audio/sfx/footsteps/step_grass_02.wav"),
	preload("res://assets/audio/sfx/footsteps/step_grass_03.wav"),
]

var surface := "sand"
var _controller: ArthurGroundController
var _player: AudioStreamPlayer
var _last_x := 0.0
var _moving := false
var _last_variant := -1
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_physics_priority = 100
	_controller = get_parent() as ArthurGroundController
	_last_x = _controller.global_position.x
	_rng.randomize()
	_player = AudioStreamPlayer.new()
	_player.name = "Footstep"
	_player.bus = "SFX"
	_player.volume_db = VOLUME_DB
	add_child(_player)
	_controller.arthur_visual.presentation_frame_changed.connect(_on_frame)

func _physics_process(delta: float) -> void:
	var distance := absf(_controller.global_position.x - _last_x)
	_last_x = _controller.global_position.x
	_moving = (
		distance > 0.05 and distance <= (_controller.movement_speed + 5.0) * delta
		and _can_walk()
	)
	if not _moving:
		_player.stop()

func _can_walk() -> bool:
	return (
		not _controller.movement_locked
		and _controller.fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE
		and (_controller.navigation_baseline_y >= 0.0 or _controller.is_on_floor())
	)

func _on_frame(state: int, frame: int) -> void:
	if not _moving or not _can_walk() or not can_process() or state != ArthurAct2Visual.State.WALK:
		return
	var frames := _controller.arthur_visual.sprite.sprite_frames.get_frame_count(&"walk")
	var contacts := _controller.footstep_contact_frames
	if not contacts.is_empty():
		if not contacts.has(frame):
			return
	elif frame != 0 and frame != frames / 2:
		return
	var variants := GRASS if surface == "grass" else SAND
	var index := _rng.randi_range(0, variants.size() - 1) if _last_variant < 0 else (_last_variant + _rng.randi_range(1, variants.size() - 1)) % variants.size()
	_last_variant = index
	_player.stream = variants[index]
	# Grass recordings include a quiet lead-in before the foot impact.
	# Keep the approved gain while aligning that impact with the authored pose.
	_player.play(GRASS_CONTACT_OFFSETS[index] if surface == "grass" else 0.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_instance_valid(_player):
		_moving = false
		_player.stop()
	elif what == NOTIFICATION_UNPAUSED and is_instance_valid(_controller):
		_last_x = _controller.global_position.x

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
