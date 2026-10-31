extends Node
class_name FishingCastAudio

const CAST_SWISH: AudioStream = preload("res://assets/audio/sfx/fishing_cast_swish.wav")
const CAST_REEL: AudioStream = preload("res://assets/audio/sfx/fishing_cast_reel.wav")
const WATER_ENTRY: AudioStream = preload("res://assets/audio/sfx/lure_water_entry.wav")

var _launch: AudioStreamPlayer
var _entry: AudioStreamPlayer

func _ready() -> void:
	_launch = _make_player("CastRelease", "SFX", -14.0)
	_entry = _make_player("LureWaterEntry", "Water", -14.0)
	_entry.stream = WATER_ENTRY

func _make_player(player_name: String, bus: String, level_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	player.bus = bus
	player.volume_db = level_db
	add_child(player)
	return player

func play_launch(with_reel: bool = false) -> void:
	_entry.stop()
	_launch.stream = CAST_REEL if with_reel else CAST_SWISH
	_launch.volume_db = -14.0 if with_reel else -24.0
	_launch.play()

func play_water_entry() -> void:
	_entry.play()

func _exit_tree() -> void:
	for player: AudioStreamPlayer in [_launch, _entry]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
