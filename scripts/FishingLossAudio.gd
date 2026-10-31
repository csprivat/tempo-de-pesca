class_name FishingLossAudio
extends Node

# Approved preview already includes the 8 dB attenuation and softened edges.
const LOSS: AudioStream = preload("res://assets/audio/sfx/fish_lost.wav")
var _player: AudioStreamPlayer

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "FishLost"
	_player.stream = LOSS
	_player.bus = "SFX"
	add_child(_player)

func play_loss() -> void:
	_player.play()

func _exit_tree() -> void:
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
