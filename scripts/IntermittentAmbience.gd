class_name IntermittentAmbience
extends Node

const ACTIVE_SECONDS := Vector2(30.0, 60.0)
const SILENCE_SECONDS := Vector2(45.0, 75.0)
const FADE_IN := 3.0
const FADE_OUT := 4.0

var source: AudioStream
var volume_db := -8.0
var _player: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
var _elapsed := 0.0
var _duration := 0.0
var _silence_remaining := 0.0
var _cursor := 0.0
var _waiting := false

func _ready() -> void:
	assert(source != null)
	_rng.randomize()
	_player = AudioStreamPlayer.new()
	_player.name = "Ambience"
	_player.stream = source
	_player.bus = "SFX"
	_player.volume_linear = 0.0
	add_child(_player)
	_begin_segment()

func _begin_segment() -> void:
	var length := source.get_length()
	# Advance through the long recording instead of repeating a short preview.
	if length - _cursor < ACTIVE_SECONDS.x:
		_cursor = 0.0
	_duration = minf(_rng.randf_range(ACTIVE_SECONDS.x, ACTIVE_SECONDS.y), length - _cursor)
	_elapsed = 0.0
	_waiting = false
	_player.volume_linear = 0.0
	_player.play(_cursor)

func _process(delta: float) -> void:
	if _waiting:
		_silence_remaining = maxf(0.0, _silence_remaining - delta)
		if _silence_remaining <= 0.0:
			_begin_segment()
		return
	_elapsed = minf(_elapsed + delta, _duration)
	var gain := minf(clampf(_elapsed / FADE_IN, 0.0, 1.0), clampf((_duration - _elapsed) / FADE_OUT, 0.0, 1.0))
	_player.volume_linear = db_to_linear(volume_db) * gain
	if _elapsed >= _duration:
		_player.stop()
		_cursor += _duration
		_waiting = true
		_silence_remaining = _rng.randf_range(SILENCE_SECONDS.x, SILENCE_SECONDS.y)

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
