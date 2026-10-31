extends Node
class_name DiqueSoundscape

const NATURE: AudioStreamOggVorbis = preload("res://assets/audio/ambience/dique_nature_birds_water_loop.ogg")
const BOAT_WATER: AudioStreamOggVorbis = preload("res://assets/audio/ambience/dique_boat_water_loop.ogg")
const NATURE_VOLUME_DB := -14.0
const WATER_VOLUME_DB := -16.0
const MOVEMENT_THRESHOLD := 1.0
const FULL_MOVEMENT_SPEED := 200.0
const NATURE_SILENCE_SECONDS := Vector2(30.0, 50.0)
const NATURE_FADE_SECONDS := 2.0

var _boat: Node2D
var _nature: AudioStreamPlayer
var _water: AudioStreamPlayer
var _last_boat_x := 0.0
var _movement_gain := 0.0
var _nature_gain := 0.0
var _water_position := 0.0
var _nature_silence_remaining := 0.0
var _nature_waiting := false
var _nature_rng := RandomNumberGenerator.new()

func _ready() -> void:
	# Observe the existing controller after it moves. Audio never changes its inputs or physics.
	process_physics_priority = 100
	_boat = get_parent().get_node("Boat")
	_last_boat_x = _boat.global_position.x
	_nature = _make_player("NatureBackground", NATURE, "SFX")
	_water = _make_player("BoatMovementWater", BOAT_WATER, "Water")
	_nature.stream.loop = false
	_nature.finished.connect(_on_nature_finished)
	_nature_rng.randomize()
	_nature.play()

func _make_player(player_name: String, source: AudioStreamOggVorbis, bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	var stream := source.duplicate() as AudioStreamOggVorbis
	stream.loop = true
	player.stream = stream
	player.bus = bus
	player.volume_linear = 0.0
	add_child(player)
	return player

func _physics_process(delta: float) -> void:
	var displacement := absf(_boat.global_position.x - _last_boat_x)
	_last_boat_x = _boat.global_position.x
	var speed := displacement / maxf(delta, 0.0001)
	# Ignore scene placement/teleports and use actual displacement, including at world limits.
	var target := clampf(speed / FULL_MOVEMENT_SPEED, 0.0, 1.0) if speed > MOVEMENT_THRESHOLD and speed <= FULL_MOVEMENT_SPEED + 5.0 else 0.0
	var response_seconds := 0.12 if target > _movement_gain else 0.35
	_movement_gain = move_toward(_movement_gain, target, delta / response_seconds)
	if target > 0.0 and not _water.playing:
		_water.play(_water_position)
	_water.volume_linear = db_to_linear(WATER_VOLUME_DB) * _movement_gain
	if _movement_gain <= 0.0 and _water.playing:
		_stop_water()
	_update_nature(delta)

func _update_nature(delta: float) -> void:
	if _nature_waiting:
		_nature_silence_remaining = maxf(0.0, _nature_silence_remaining - delta)
		if _nature_silence_remaining > 0.0:
			return
		_nature_waiting = false
		_nature.play()
	var elapsed := _nature.get_playback_position()
	var remaining := maxf(0.0, _nature.stream.get_length() - elapsed)
	_nature_gain = minf(clampf(elapsed / NATURE_FADE_SECONDS, 0.0, 1.0), clampf(remaining / NATURE_FADE_SECONDS, 0.0, 1.0))
	_nature.volume_linear = db_to_linear(NATURE_VOLUME_DB) * _nature_gain

func _on_nature_finished() -> void:
	_nature_waiting = true
	_nature_gain = 0.0
	_nature.volume_linear = 0.0
	# Keep soundscape randomness independent of the fishing mechanics' random sequence.
	_nature_silence_remaining = _nature_rng.randf_range(NATURE_SILENCE_SECONDS.x, NATURE_SILENCE_SECONDS.y)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_instance_valid(_water):
		_movement_gain = 0.0
		_water.volume_linear = 0.0
		_stop_water()
	elif what == NOTIFICATION_UNPAUSED and is_instance_valid(_boat):
		_last_boat_x = _boat.global_position.x

func _stop_water() -> void:
	if _water.playing:
		_water_position = fposmod(_water.get_playback_position(), _water.stream.get_length())
		_water.stop()

func _exit_tree() -> void:
	for player: AudioStreamPlayer in [_nature, _water]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
