class_name FishingJumpAudio
extends Node

const SPLASH: AudioStream = preload("res://assets/audio/sfx/fish_jump_splash.wav")
const VOLUME_DB := -14.0
var _player: AudioStreamPlayer

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "FishJumpSplash"
	_player.stream = SPLASH
	_player.bus = "Water"
	_player.volume_db = VOLUME_DB
	add_child(_player)

func play_splash() -> void:
	_player.play()

func stop() -> void:
	_player.stop()

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
