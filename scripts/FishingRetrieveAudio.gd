extends Node
class_name FishingRetrieveAudio

const REEL: AudioStreamOggVorbis = preload("res://assets/audio/sfx/fishing_retrieve_reel_loop.ogg")
const VOLUME_DB := -10.0
const FADE_IN_SECONDS := 0.08
const FADE_OUT_SECONDS := 0.12

var _player: AudioStreamPlayer
var _requested := false
var _gain := 0.0
var _resume_position := 0.0

func _ready() -> void:
	process_physics_priority = 100
	_player = AudioStreamPlayer.new()
	_player.name = "RetrieveReel"
	var loop := REEL.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	_player.stream = loop
	_player.bus = "SFX"
	_player.volume_linear = 0.0
	add_child(_player)

func set_retrieving(active: bool) -> void:
	_requested = active

func _physics_process(delta: float) -> void:
	var target := 1.0 if _requested else 0.0
	var fade := FADE_IN_SECONDS if _requested else FADE_OUT_SECONDS
	_gain = move_toward(_gain, target, delta / fade)
	if _requested and not _player.playing:
		_player.play(_resume_position)
	_player.volume_linear = db_to_linear(VOLUME_DB) * _gain
	if _gain <= 0.0 and _player.playing:
		_stop()

func _stop() -> void:
	if _player.playing:
		_resume_position = fposmod(_player.get_playback_position(), _player.stream.get_length())
		_player.stop()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_instance_valid(_player):
		_requested = false
		_gain = 0.0
		_player.volume_linear = 0.0
		_stop()

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
