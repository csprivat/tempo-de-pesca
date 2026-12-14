extends Node

## Test-only, frozen navigation fixtures. Never open this with a personal profile.
const SEED := 20261118
const MAPS := {"dique": "FishingSpot", "itacimirim": "Itacimirim", "pituacu": "Pituacu"}
var output := ""
var records: Array[Dictionary] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func settle() -> void:
	for i in range(8):
		await get_tree().process_frame

func freeze(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	if node is AnimatedSprite2D:
		node.stop()
		node.frame = 0
		node.frame_progress = 0.0
	if node is AnimationPlayer:
		node.stop(true)
	if node is CanvasItem and node.material is ShaderMaterial:
		var mat := node.material.duplicate() as ShaderMaterial
		# TIME-based ambient shaders otherwise drift with process startup time.
		# This material copy belongs only to the fixture, never to production.
		if "TIME" in mat.shader.code:
			var shader_copy := Shader.new()
			shader_copy.code = mat.shader.code.replace("TIME", "0.0")
			mat.shader = shader_copy
		node.material = mat
	for child: Node in node.get_children():
		freeze(child)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not "visual-reference" in OS.get_user_data_dir() or args.size() != 3:
		push_error("VISUAL_REFERENCE_FAILED: isolated visual-reference profile and width height label required")
		get_tree().quit(1)
		return
	var size := Vector2i(int(args[0]), int(args[1]))
	if size not in [Vector2i(1920, 1080), Vector2i(1280, 720)] or not String(args[2]).is_valid_identifier():
		get_tree().quit(1)
		return
	if DisplayServer.get_name() != "headless":
		get_tree().root.mode = Window.MODE_WINDOWED
		await settle()
	get_tree().root.size = size
	get_viewport().gui_disable_input = true
	output = "res://.validation/visual-reference/%s/%dx%d" % [args[2], size.x, size.y]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	await settle() # Let autoload save loading finish before resetting fixtures.
	for map_id: String in MAPS:
		seed(SEED)
		GameState.reset_new_game()
		GameState.complete_act("act_1")
		GameState.complete_act("act_2")
		GameState.money = 850
		GameState.select_map_destination(map_id)
		var scene := (load("res://scenes/%s.tscn" % MAPS[map_id]) as PackedScene).instantiate()
		get_tree().root.add_child(scene)
		get_tree().current_scene = scene
		freeze(scene) # Before the first physics/process tick: fixed poses and clocks.
		var actor := scene.get_node("Boat" if map_id == "dique" else "Arthur") as Node2D
		# Pin the authored navigation start, independent of input or saved progress.
		actor.position = {"dique": Vector2(1920, 530), "itacimirim": Vector2(1920, 953), "pituacu": Vector2(2040, 1015)}[map_id]
		var camera: Camera2D = scene.camera
		camera.position_smoothing_enabled = false
		camera.force_update_scroll()
		camera.reset_smoothing()
		if scene.has_method("_update_parallax"):
			scene._update_parallax()
		if map_id == "dique":
			scene.get_node("StableBackground")._update_depth()
		await settle()
		freeze(scene) # Also freeze nodes installed by deferred startup work.
		await capture(map_id, scene, camera, size)
		if map_id == "itacimirim":
			var ui := scene.get_node("SharedRuntimeUI") as SharedRuntimeUI
			ui.toggle_shop()
			ui._gerson_shop.select_tab(1)
			await settle()
			freeze(scene)
			await capture("loja_varas", scene, camera, size)
			get_tree().paused = false
		scene.queue_free()
		await settle()
	var file := FileAccess.open(output + "/manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"fixture_seed": SEED, "engine": Engine.get_version_info().string,
		"display": DisplayServer.get_name(), "profile": OS.get_user_data_dir(), "resolution": [size.x, size.y],
		"mode": "frozen authored navigation; animation frame 0; shader TIME=0; no personal saves", "captures": records}, "\t"))
	file.close()
	print("VISUAL_REFERENCE_OK %dx%d %s" % [size.x, size.y, args[2]])
	get_tree().quit(0)

func capture(id: String, scene: Node, camera: Camera2D, size: Vector2i) -> void:
	var actors: Dictionary = {}
	for path: String in ["Boat", "Arthur", "Fabio", "Cristian"]:
		var actor := scene.get_node_or_null(path) as Node2D
		if actor != null:
			actors[path] = [actor.global_position.x, actor.global_position.y]
	var record := {"id": id, "camera_center": [camera.get_screen_center_position().x, camera.get_screen_center_position().y],
		"camera_position": [camera.global_position.x, camera.global_position.y], "zoom": [camera.zoom.x, camera.zoom.y], "actors": actors}
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		if image.get_size() != size or image.save_png(output + "/" + id + ".png") != OK:
			push_error("VISUAL_REFERENCE_FAILED: expected %s, got %s, output %s" % [size, image.get_size(), output])
			get_tree().quit(1)
			return
		record["png_size"] = [image.get_width(), image.get_height()]
	records.append(record)
