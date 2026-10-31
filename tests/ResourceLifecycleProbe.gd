extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	if not ".validation" in OS.get_user_data_dir():
		get_tree().quit(1)
		return
	get_tree().current_scene = null
	var threaded := "--threaded" in OS.get_cmdline_user_args()
	for i in range(6):
		var path := "res://scenes/Main.tscn" if i % 2 == 0 else "res://scenes/Intro.tscn"
		if threaded:
			SceneTransition.change_to(path)
			while SceneTransition.busy:
				await get_tree().process_frame
		elif "--swap" in OS.get_cmdline_user_args():
			get_tree().change_scene_to_file(path)
			await get_tree().scene_changed
		else:
			var packed: PackedScene
			if "--worker" in OS.get_cmdline_user_args():
				var worker := Thread.new()
				worker.start(func() -> PackedScene: return ResourceLoader.load(path, "PackedScene"))
				while worker.is_alive():
					await get_tree().process_frame
				packed = worker.wait_to_finish()
			elif "--threaded-direct" in OS.get_cmdline_user_args():
				print("RESOURCE_CACHED ", i, " ", ResourceLoader.has_cached(path))
				if ResourceLoader.has_cached(path):
					packed = load(path)
				else:
					ResourceLoader.load_threaded_request(path, "PackedScene")
					while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
						await get_tree().process_frame
					packed = ResourceLoader.load_threaded_get(path)
			else:
				packed = load(path)
			var scene: Node = packed.instantiate()
			get_tree().root.add_child(scene)
			await get_tree().process_frame
			scene.queue_free()
			await get_tree().process_frame
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		await get_tree().process_frame
	print("RESOURCE_LIFECYCLE_OK threaded=", threaded)
	get_tree().quit()
