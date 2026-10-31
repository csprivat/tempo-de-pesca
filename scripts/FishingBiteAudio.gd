extends Node
class_name FishingBiteAudio

const NORMAL_BITE: AudioStream = preload("res://assets/audio/sfx/fish_bite_uhoh_01.wav")
const TROPHY_BITE: AudioStream = preload("res://assets/audio/sfx/fish_bite_trophy.wav")

var _player: AudioStreamPlayer
var _active := false
var _fade: Tween

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "BiteNotice"
	_player.bus = "Fish"
	add_child(_player)

func begin_bite(fish: FishAI) -> void:
	if _active or not is_instance_valid(fish):
		return
	_cancel_fade()
	_active = true
	var trophy := fish.is_trophy_specimen()
	_player.stream = TROPHY_BITE if trophy else NORMAL_BITE
	_player.volume_db = -16.0 if trophy else -10.0
	_player.play()

func end_bite() -> void:
	if not _active:
		return
	_active = false
	_cancel_fade()
	if _player.playing:
		_fade = create_tween()
		_fade.tween_property(_player, "volume_db", -60.0, 0.05)
		_fade.tween_callback(_player.stop)

func _cancel_fade() -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = null

func _exit_tree() -> void:
	_cancel_fade()
	if is_instance_valid(_player):
		_player.stop()
		_player.stream = null
