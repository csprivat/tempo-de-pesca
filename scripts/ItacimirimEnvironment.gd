class_name ItacimirimEnvironment
extends Node2D

const MARE_MANSA_CUTSCENE_SCENE: PackedScene = preload(
	"res://scenes/MareMansaCutscene.tscn"
)

@export var foam_fps: float = 3.5
@export var far_parallax: float = 0.10
@export var ocean_parallax: float = 0.30
@export var coast_parallax: float = 0.55
@export var foreground_parallax: float = 1.0
@export var moonlight_alpha: float = 0.22
@export var particle_alpha: float = 0.18
@export var environment_transition_duration: float = 0.65

@onready var player: ArthurGroundController = $Arthur
@onready var fishing: ArthurFishingFoundation = player.fishing
@onready var runtime_ui: SharedRuntimeUI = $SharedRuntimeUI
@onready var camera: Camera2D = $Arthur/CameraRig/Camera2D
@onready var far_sky: Sprite2D = $Surface/FarSkyOcean
@onready var far_ocean: Sprite2D = $Surface/FarOcean
@onready var mid_coast: Sprite2D = $Surface/MidCoast
@onready var static_foam: Sprite2D = $Surface/StaticFoam
@onready var foreground: Sprite2D = $ForegroundAtmosphere
@onready var foam_left: Sprite2D = $Surface/FoamAnimatedLeft
@onready var foam_right: Sprite2D = $Surface/FoamAnimatedRight
@onready var underwater: Node2D = $Underwater
@onready var moonlight: Sprite2D = $Underwater/Moonlight
@onready var particles: Node2D = $Underwater/Particles
@onready var encounter: ItacimirimCarapicuEncounter = $Underwater/CarapicuEncounter
@onready var fabio: Sprite2D = $Fabio
@onready var fabio_idle: AnimatedSprite2D = $Fabio/Idle

var _base_positions: Dictionary = {}
var _elapsed: float = 0.0
var _water_tween: Tween
var _runtime_ui_modal_locked: bool = false
var _mare_mansa_cutscene: MareMansaCutscene = null
var _gameplay_ui_was_visible: bool = true
var _runtime_ui_layer_visibility: Dictionary = {}

func _ready() -> void:
	var ocean := IntermittentAmbience.new()
	ocean.name = "OceanAmbience"
	ocean.source = preload("res://assets/audio/ambience/itacimirim_calm_ocean.ogg")
	add_child(ocean)
	for layer: Sprite2D in [far_sky, far_ocean, mid_coast, static_foam, foreground, foam_left, foam_right]:
		_base_positions[layer] = layer.position
	fishing.phase_changed.connect(_on_fishing_phase_changed)
	encounter.catch_committed.connect(_on_catch_committed)
	underwater.modulate.a = 0.0
	underwater.hide()
	moonlight.modulate.a = moonlight_alpha
	particles.modulate.a = particle_alpha
	fabio.visible = true
	fabio.texture = null
	fabio_idle.visible = true
	fabio_idle.play(&"idle")
	call_deferred("_resume_pending_mare_mansa_cutscene")

func _process(delta: float) -> void:
	_elapsed += delta
	foam_left.frame = int(floor(_elapsed * foam_fps)) % 8
	foam_right.frame = (int(floor(_elapsed * foam_fps)) + 3) % 8
	# The effects fade with the surface view, but have independent wave cycles.
	for index in range(2):
		var foam: Sprite2D = foam_left if index == 0 else foam_right
		var phase := _elapsed * foam_fps / 8.0 + float(index) * 3.0 / 8.0
		foam.modulate.a = static_foam.modulate.a * (0.55 - 0.25 * cos(phase * TAU))
	_update_parallax()
	_update_particles()

func _on_catch_committed(catch_context: Dictionary) -> void:
	if (
		String(catch_context.get("species_id", "")) == "bagre_bandeira"
		and int(catch_context.get("size_class", -1)) == FishAI.SizeClass.TROPHY
		and bool(catch_context.get("narrative_encounter", false))
		and bool(catch_context.get("specimen_committed", false))
		and bool(catch_context.get("catch_save_succeeded", false))
		and _mare_mansa_cutscene == null
		and "act_2" not in GameState.completed_act_ids
	):
		GameState.pending_mare_mansa_cutscene = true
		if not SaveManager.save_game():
			GameState.pending_mare_mansa_cutscene = false
			push_error("[Itacimirim] Não foi possível persistir a cinemática Maré Mansa pendente")
			return
		call_deferred("_launch_mare_mansa_cutscene")

func _resume_pending_mare_mansa_cutscene() -> void:
	if (
		GameState.pending_mare_mansa_cutscene
		and "act_2" not in GameState.completed_act_ids
	):
		_launch_mare_mansa_cutscene()

func _launch_mare_mansa_cutscene() -> void:
	if (
		_mare_mansa_cutscene != null
		or "act_2" in GameState.completed_act_ids
		or not GameState.pending_mare_mansa_cutscene
	):
		return
	var cinematic := MARE_MANSA_CUTSCENE_SCENE.instantiate() as MareMansaCutscene
	assert(cinematic != null)
	_mare_mansa_cutscene = cinematic
	_gameplay_ui_was_visible = $UI.visible
	$UI.visible = false
	_runtime_ui_layer_visibility.clear()
	for child: Node in runtime_ui.get_children():
		if child is CanvasLayer:
			_runtime_ui_layer_visibility[child] = child.visible
			child.visible = false
	runtime_ui_set_modal_lock(true)
	cinematic.completed.connect(_on_mare_mansa_cutscene_completed, CONNECT_ONE_SHOT)
	add_child(cinematic)

func _on_mare_mansa_cutscene_completed() -> void:
	runtime_ui_permanent_equipment_changed()
	$UI.visible = _gameplay_ui_was_visible
	for layer: CanvasLayer in _runtime_ui_layer_visibility:
		if is_instance_valid(layer):
			layer.visible = bool(_runtime_ui_layer_visibility[layer])
	_runtime_ui_layer_visibility.clear()
	runtime_ui_set_modal_lock(false)
	_mare_mansa_cutscene = null

func _on_fishing_phase_changed(phase: int) -> void:
	var underwater_visible := phase in [
		ArthurFishingFoundation.Phase.CAST,
		ArthurFishingFoundation.Phase.WAIT,
		ArthurFishingFoundation.Phase.HOOK,
		ArthurFishingFoundation.Phase.FIGHT,
		ArthurFishingFoundation.Phase.LANDING_VISUAL,
		ArthurFishingFoundation.Phase.CATCH
	]
	if _water_tween != null and _water_tween.is_valid():
		_water_tween.kill()
	# Solid coastal rocks must occlude water even during the fishing transition.
	mid_coast.modulate.a = 1.0
	# Visibility also gates fish descendants, including on return from fishing.
	var interacted: bool = player.get_node("CameraRig").has_started_fishing
	underwater.visible = interacted
	# The surface panorama must end at the shoreline once the fishing view is active.
	for layer: Sprite2D in [far_sky, far_ocean]:
		(layer.material as ShaderMaterial).set_shader_parameter("lower_clip_strength", 1.0 if interacted else 0.0)
	if not interacted:
		underwater.modulate.a = 0.0
	if not underwater_visible:
		far_sky.modulate.a = 1.0
		far_ocean.modulate.a = 1.0
		mid_coast.modulate.a = 1.0
		static_foam.modulate.a = 1.0
	_water_tween = create_tween().set_parallel(true)
	_water_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_water_tween.tween_property(underwater, "modulate:a", 0.88 if interacted else 0.0, environment_transition_duration)
	_water_tween.tween_property(far_sky, "modulate:a", 0.30 if underwater_visible else 1.0, environment_transition_duration)
	_water_tween.tween_property(far_ocean, "modulate:a", 0.30 if underwater_visible else 1.0, environment_transition_duration)
	_water_tween.tween_property(static_foam, "modulate:a", 0.55 if underwater_visible else 1.0, environment_transition_duration)
	player.movement_locked = (
		_runtime_ui_modal_locked
		or phase != ArthurFishingFoundation.Phase.NAVIGATE
	)

func _update_parallax() -> void:
	var offset_x := camera.get_screen_center_position().x - 1920.0
	var far_base: Vector2 = _base_positions[far_sky]
	var ocean_base: Vector2 = _base_positions[far_ocean]
	var coast_base: Vector2 = _base_positions[mid_coast]
	var foam_base: Vector2 = _base_positions[static_foam]
	var foreground_base: Vector2 = _base_positions[foreground]
	far_sky.position.x = far_base.x + offset_x * (1.0 - far_parallax)
	far_ocean.position.x = ocean_base.x + offset_x * (1.0 - ocean_parallax)
	mid_coast.position.x = coast_base.x + offset_x * (1.0 - coast_parallax)
	# Contact foam must stay attached to its rocks, not its own depth plane.
	var coast_offset := offset_x * (1.0 - coast_parallax)
	static_foam.position.x = foam_base.x + coast_offset
	for foam: Sprite2D in [foam_left, foam_right]:
		var base: Vector2 = _base_positions[foam]
		foam.position.x = base.x + coast_offset
	foreground.position.x = foreground_base.x + offset_x * (1.0 - foreground_parallax)

func _update_particles() -> void:
	# Atlas cells are sparse independent groups, not a rapid animation.
	for index in particles.get_child_count():
		var particle := particles.get_child(index) as Sprite2D
		if particle == null:
			continue
		var base: Vector2 = [
			Vector2(1120, 1000), Vector2(2240, 1120), Vector2(3040, 980)
		][index]
		particle.position = base + Vector2(
			sin(_elapsed * (0.13 + index * 0.02) + index) * 10.0,
			cos(_elapsed * (0.19 + index * 0.03) + index) * 8.0
		)

func runtime_ui_can_use_navigation_actions() -> bool:
	return _mare_mansa_cutscene == null and fishing.current_phase == ArthurFishingFoundation.Phase.NAVIGATE

func runtime_ui_has_exclusive_modal() -> bool:
	return _mare_mansa_cutscene != null

func runtime_ui_set_modal_lock(locked: bool) -> void:
	_runtime_ui_modal_locked = locked
	player.velocity.x = 0.0
	player.movement_locked = (
		locked
		or fishing.current_phase != ArthurFishingFoundation.Phase.NAVIGATE
	)

func runtime_ui_permanent_equipment_changed() -> void:
	fishing.equipment_rig.configure_rod_level(fishing.game_state.rod_level)
