extends Node

const OUTPUT := "res://.validation/rod-map-matrix"
const SHORE_STATES: Array[ArthurAct2Visual.State] = [
	ArthurAct2Visual.State.AIM, ArthurAct2Visual.State.CAST, ArthurAct2Visual.State.WAIT,
	ArthurAct2Visual.State.HOOK, ArthurAct2Visual.State.FIGHT
]

var failures := 0
var frame_checks := 0
var capture_frames := false
var context := ""
var sheet_images: Dictionary = {}

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		push_error("Rod matrix requires an isolated .validation profile")
		get_tree().quit(1)
		return
	capture_frames = DisplayServer.get_name() != "headless" and "--capture" in OS.get_cmdline_user_args()
	if capture_frames:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var rods: Array[Dictionary] = [{"id": "", "level": GameState.DEFAULT_ROD_LEVEL}]
	rods.append_array(EquipmentRegistry.get_all_rods())
	var combination_count := 0
	for map_entry: Dictionary in MapRegistry.get_all_map_entries():
		var map_id: String = map_entry.map_id
		for rod: Dictionary in rods:
			var rod_id: String = rod.id
			context = "%s/%s" % [map_id, rod_id if not rod_id.is_empty() else "starter"]
			GameState.reset_new_game()
			GameState.complete_act("act_1")
			GameState.complete_act("act_2")
			GameState.pending_mare_mansa_cutscene = false
			GameState.pending_pituacu_celebration = false
			if not rod_id.is_empty():
				_check(GameState.unlock_rod(rod_id) and GameState.equip_rod(rod_id), "equip registered rod")
			_check(GameState.select_map_destination(map_id), "enter registered map")
			_check(GameState.equipped_rod_id == rod_id and GameState.rod_level == int(rod.level), "equipped rod survives map selection")
			var scene := (load(map_entry.scene_path) as PackedScene).instantiate()
			add_child(scene)
			if map_id == GameState.DIQUE_DO_TORORO_MAP_ID:
				await _check_dique(scene)
			else:
				await _check_shore(scene.fishing, rod, map_id == "pituacu")
			scene.queue_free()
			await get_tree().process_frame
			print("ROD_MAP_MATRIX_PAIR ", context)
			combination_count += 1
	print("ROD_MAP_MATRIX_%s combinations=%d frames=%d" % [
		"OK" if failures == 0 else "FAILED", combination_count, frame_checks
	])
	get_tree().quit(0 if failures == 0 else 1)

func _check_dique(scene: Node) -> void:
	scene.set_physics_process(false)
	scene._enter_phase(scene.Phase.AIM)
	if capture_frames:
		await get_tree().create_timer(0.5).timeout
	var tip: Marker2D = scene.rod_tip
	var line: Line2D = scene.fishing_line
	var sprite: AnimatedSprite2D = scene.boat_visual
	# The boat art includes its rod. Equipped items still provide their own stats.
	_check(GameState.get_line_strength() == [40.0, 65.0, 100.0][GameState.rod_level - 1], "boat uses equipped line strength")
	line.show()
	for animation: StringName in [&"idle", &"aim", &"cast", &"wait", &"hook"]:
		var frame_count := sprite.sprite_frames.get_frame_count(animation)
		for frame: int in range(frame_count):
			sprite.play(animation)
			sprite.pause()
			sprite.frame = frame
			sprite.flip_h = false
			scene._update_rod_tip()
			var right_tip := tip.position
			for left: bool in [false, true]:
				sprite.flip_h = left
				scene._update_rod_tip()
				_check(tip.position.is_equal_approx(Vector2(-right_tip.x if left else right_tip.x, right_tip.y)), "baked rod tip mirrors")
				scene.hook_sprite.global_position = tip.global_position + _water_offset(left)
				scene._update_fishing_line()
				_check_line_origin(line, tip)
				frame_checks += 1
				if capture_frames and frame == 0 and animation in [&"wait", &"hook"]:
					await _capture(animation, left, tip)

func _check_shore(fishing: ArthurFishingFoundation, rod: Dictionary, is_pituacu: bool) -> void:
	fishing.set_physics_process(false)
	fishing.request_aim()
	if capture_frames:
		await get_tree().create_timer(0.5).timeout
	var rig := fishing.equipment_rig
	var sprite := fishing.visual.sprite
	var expected_path: String = rod.get("visual_path", ArthurAct2EquipmentRig.ROD_TEXTURES[0].resource_path)
	_check(rig.rod_sprite.texture.resource_path == expected_path, "rig uses selected artwork")
	_check(rig.rod_tip.position.length() > 150.0, "rod tip has a usable offset from the grip")
	var rear := rig.rod_handle_behind_hands
	var front := rig.rod_sprite
	var rear_material := rear.material as ShaderMaterial
	var equipped_transform := front.transform
	var equipped_tip := rig.rod_tip.position
	var front_material := front.material as ShaderMaterial
	var grip_u := (ArthurAct2EquipmentRig.ROD_FRONT_HAND_OVERLAP - front.position.x) / (
		front.scale.x * front.texture.get_width()
	)
	_check(
		rear.texture == front.texture and rear.transform == front.transform
		and not rear.region_enabled and not front.region_enabled
		and rear.z_index < sprite.z_index and front.z_index > sprite.z_index
		and not rear_material.get_shader_parameter("in_front")
		and front_material.get_shader_parameter("in_front")
		and is_equal_approx(rear_material.get_shader_parameter("grip_u"), grip_u)
		and is_equal_approx(front_material.get_shader_parameter("grip_u"), grip_u),
		"the two draw layers meet at the grip using identical texture coordinates"
	)
	fishing.fishing_line.show()
	for left: bool in [false, true]:
		fishing.controller.set_facing_left(left)
		for state: ArthurAct2Visual.State in SHORE_STATES:
			fishing.visual.play_state(state)
			sprite.pause()
			rig.apply_rod_state(state, fishing.aim_angle)
			var animation := sprite.animation
			for frame: int in range(sprite.sprite_frames.get_frame_count(animation)):
				sprite.frame = frame
				_check(rear.visible and rear.texture.resource_path == expected_path and front.texture == rear.texture
					and rear.transform == equipped_transform and front.transform == equipped_transform
					and rig.rod_tip.position == equipped_tip and front.z_index > sprite.z_index,
					"equipped rod retains its handle, shaft, scale and tip on every frame")
				if not is_pituacu and state == ArthurAct2Visual.State.CAST:
					var body := sprite.sprite_frames.get_frame_texture(animation, frame) as AtlasTexture
					_check(not body.atlas.resource_path.ends_with("arthur_casting_sheet.png"), "cast body has no painted rod")
				var grip := rig.get_grip_position_for_state(state, frame)
				if left:
					grip.x = -grip.x
				_check(rig.rod_grip.global_position.is_equal_approx(fishing.visual.to_global(grip)), "animated grip tracks frame %s:%d" % [animation, frame])
				if is_pituacu or state == ArthurAct2Visual.State.CAST:
					_check_grip_artwork(sprite, rig, left)
				if state == ArthurAct2Visual.State.CAST:
					_check(rig.rod_tip.global_position.is_equal_approx(rig.get_projected_cast_tip_global_position(frame, fishing.aim_angle)), "cast projection matches rendered tip")
				fishing.lure_anchor.global_position = rig.rod_tip.global_position + _water_offset(left)
				fishing._update_line(0.0, &"FIGHT" if state == ArthurAct2Visual.State.FIGHT else &"WAIT")
				_check_line_origin(fishing.fishing_line, rig.rod_tip)
				frame_checks += 1
				if capture_frames and frame == 0 and state == ArthurAct2Visual.State.WAIT:
					await _capture(animation, left, rig.rod_grip)
				if capture_frames and frame in [0, 12] and state == ArthurAct2Visual.State.FIGHT:
					await _capture("%s-%02d" % [animation, frame], left, rig.rod_grip)
				if capture_frames and not is_pituacu and state == ArthurAct2Visual.State.CAST and frame in [0, 5, 8, 11, 12, 17, 24]:
					await _capture("%s-%02d" % [animation, frame], left, rig.rod_grip)

func _check_grip_artwork(sprite: AnimatedSprite2D, rig: ArthurAct2EquipmentRig, left: bool) -> void:
	var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame) as AtlasTexture
	if frame == null:
		_check(false, "hand artwork is available as an atlas")
		return
	if not sheet_images.has(frame.atlas.resource_path):
		sheet_images[frame.atlas.resource_path] = frame.atlas.get_image()
	var point := sprite.to_local(rig.rod_grip.global_position)
	if left:
		point.x = -point.x
	var pixel := Vector2i((frame.region.get_center() + point - sprite.offset).round())
	var image: Image = sheet_images[frame.atlas.resource_path]
	_check(
		Rect2i(frame.region).has_point(pixel) and image.get_pixelv(pixel).a > 0.6,
		"grip overlaps hand artwork for %s:%d left=%s" % [sprite.animation, sprite.frame, left]
	)

func _check_line_origin(line: Line2D, tip: Marker2D) -> void:
	_check(
		line.get_point_count() > 1 and line.to_global(line.get_point_position(0)).is_equal_approx(tip.global_position),
		"line starts at the rendered rod tip"
	)

func _water_offset(left: bool) -> Vector2:
	return Vector2(-220.0 if left else 220.0, 230.0)

func _capture(animation: StringName, left: bool, anchor: Node2D) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var scale := Vector2(image.get_size()) / get_viewport().get_visible_rect().size
	var center := Vector2i(anchor.get_global_transform_with_canvas().origin * scale)
	var crop := Rect2i(center - Vector2i(170, 100), Vector2i(340, 200)).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	_check(crop.has_area() and image.get_region(crop).save_png(
		OUTPUT.path_join("%s-%s-%s.png" % [context.replace("/", "-"), animation, "left" if left else "right"])
	) == OK, "save visual sample")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("ROD_MAP_MATRIX %s %s" % [context, message])
