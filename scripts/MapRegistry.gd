extends RefCounted
class_name MapRegistry

const MAPS: Dictionary = {
	"dique_do_tororo": {
		"act_id": "act_1",
		"act_label": "ATO I",
		"display_name": "Dique do Tororó",
		"scene_path": "res://scenes/FishingSpot.tscn"
	},
	"itacimirim": {
		"act_id": "act_2",
		"act_label": "ATO II",
		"display_name": "Itacimirim",
		"scene_path": "res://scenes/Itacimirim.tscn"
	},
	"pituacu": {
		"act_id": "act_3",
		"act_label": "ATO III",
		"display_name": "Pituaçu",
		"player_age": 12,
		"scene_path": "res://scenes/Pituacu.tscn"
	}
}

const MAP_DISPLAY_ORDER: Array[String] = [
	"dique_do_tororo",
	"itacimirim",
	"pituacu"
]

static func is_registered(map_id: String) -> bool:
	return not map_id.is_empty() and MAPS.has(map_id)

static func get_map_metadata(map_id: String) -> Dictionary:
	if not is_registered(map_id):
		return {}
	var metadata: Variant = MAPS.get(map_id)
	if not metadata is Dictionary:
		return {}
	return metadata.duplicate(true)

static func get_all_map_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for map_id: String in MAP_DISPLAY_ORDER:
		var entry: Dictionary = get_map_metadata(map_id)
		if entry.is_empty():
			continue
		entry["map_id"] = map_id
		entries.append(entry)
	return entries

static func get_act_id(map_id: String) -> String:
	var metadata: Dictionary = get_map_metadata(map_id)
	var act_id: Variant = metadata.get("act_id")
	if not act_id is String:
		return ""
	return act_id

static func get_scene_path(map_id: String) -> String:
	var metadata: Dictionary = get_map_metadata(map_id)
	var scene_path: Variant = metadata.get("scene_path")
	if not scene_path is String or scene_path.is_empty():
		return ""
	return scene_path

static func has_routable_scene(map_id: String) -> bool:
	var scene_path: String = get_scene_path(map_id)
	return not scene_path.is_empty() and ResourceLoader.exists(scene_path, "PackedScene")

# With SceneTransition present, OK means the request was accepted. Completion
# is signalled by the service; late load failures restore the source callback.
static func route_to_map(tree: SceneTree, map_id: String, on_failure: Callable = Callable()) -> Error:
	if tree == null:
		return _routing_failure(map_id, "scene_tree", ERR_INVALID_PARAMETER)
	if map_id.is_empty():
		return _routing_failure(map_id, "map_id", ERR_INVALID_PARAMETER)
	if not is_registered(map_id):
		return _routing_failure(map_id, "registration", ERR_DOES_NOT_EXIST)
	var metadata: Dictionary = get_map_metadata(map_id)
	var act_id: Variant = metadata.get("act_id")
	var scene_path: String = get_scene_path(map_id)
	if not act_id is String or act_id.is_empty():
		return _routing_failure(map_id, "metadata", ERR_INVALID_DATA)
	if scene_path.is_empty():
		return _routing_failure(map_id, "routable_scene", ERR_UNAVAILABLE)
	if not ResourceLoader.exists(scene_path, "PackedScene"):
		return _routing_failure(map_id, "resource_exists", ERR_FILE_NOT_FOUND)
	var transition := tree.root.get_node_or_null("SceneTransition")
	if transition != null:
		return transition.change_to(scene_path, on_failure)
	var scene_resource: Resource = ResourceLoader.load(scene_path)
	if scene_resource == null:
		return _routing_failure(map_id, "resource_load", ERR_CANT_OPEN)
	if not scene_resource is PackedScene:
		return _routing_failure(map_id, "resource_type", ERR_INVALID_DATA)
	var transition_error: Error = tree.change_scene_to_packed(scene_resource as PackedScene)
	if transition_error != OK:
		return _routing_failure(map_id, "transition", transition_error)
	return OK

static func _routing_failure(map_id: String, stage: String, error: Error) -> Error:
	push_error(
		"[MapRegistry] map_id='%s' stage=%s error=%s"
		% [map_id, stage, error_string(error)]
	)
	return error
