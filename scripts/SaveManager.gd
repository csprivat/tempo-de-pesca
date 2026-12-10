extends Node

const SAVE_SCHEMA_VERSION: int = 2
const LEGACY_SAVE_SCHEMA_VERSION: int = 1
const WINDOWS_PROFILE_PATH := "res://windows_save_profile.id"

var _save_dir := "user://"
var _save_path := "user://act_1_save.json"
var _temp_save_path := "user://act_1_save.tmp"
var _backup_save_path := "user://act_1_save.backup.json"
var _save_profile_valid := true

var _initial_load_complete: bool = false
var save_request_count: int = 0

func _ready() -> void:
	_configure_save_profile()
	call_deferred("_load_initial_state")

func _configure_save_profile() -> void:
	if not OS.has_feature("windows_distribution"):
		return
	# Failing closed prevents an export without a profile from loading or overwriting an older game.
	var profile_id := FileAccess.get_file_as_string(WINDOWS_PROFILE_PATH).strip_edges()
	_save_profile_valid = profile_id.length() == 32 and profile_id.is_valid_hex_number(false)
	if not _save_profile_valid:
		push_error("[SaveManager] Windows export is missing a valid save profile. Re-export with Windows Save Profile enabled.")
		return
	_save_dir = "user://partidas".path_join(profile_id)
	_save_path = _save_dir.path_join(_save_path.get_file())
	_temp_save_path = _save_dir.path_join(_temp_save_path.get_file())
	_backup_save_path = _save_dir.path_join(_backup_save_path.get_file())

func _load_initial_state() -> void:
	if _initial_load_complete:
		return
	_initial_load_complete = true
	_ensure_species_registry_loaded()
	if not load_game():
		print("[SaveManager] LOAD_SOURCE defaults")
		GameState.reset_new_game()

func save_game() -> bool:
	save_request_count += 1
	if not _save_profile_valid:
		_save_failed("missing_export_profile")
		return false
	if DirAccess.make_dir_recursive_absolute(_save_dir) != OK:
		_save_failed("profile_directory")
		return false
	var data: Dictionary = _build_save_data()
	var snapshot_coins: int = int(data["coins"])
	print("[SaveManager] SAVE_BEGIN coins=%d" % snapshot_coins)
	var serialized_data: String = JSON.stringify(data, "\t")
	if not _write_text_file(_temp_save_path, serialized_data):
		_save_failed("temporary_write")
		return false
	if _read_valid_save(_temp_save_path).is_empty():
		_save_failed("temporary_validation")
		return false
	if not _preserve_active_save_backup():
		_save_failed("active_backup")
		return false
	if not _promote_temp_save():
		_save_failed("active_promotion")
		return false
	if not _verify_active_save(data):
		_save_failed("active_readback")
		return false
	return true

func load_game() -> bool:
	if not _save_profile_valid:
		return false
	_ensure_species_registry_loaded()
	var result: Dictionary = _read_save_result(_save_path)
	var source: String = "active"
	if result.is_empty():
		result = _read_save_result(_backup_save_path)
		source = "backup"
	if result.is_empty():
		return false
	print("[SaveManager] LOAD_SOURCE %s" % source)
	var data: Dictionary = result["data"]
	_apply_save_data(data)
	if bool(result["migrated"]):
		if not save_game():
			push_warning("[SaveManager] Migração v1 para v2 carregada, mas não foi possível promovê-la com segurança")
	elif bool(result.get("promoted", false)):
		if not save_game():
			push_warning("[SaveManager] Conclusão de legado promovida, mas não foi possível persisti-la com segurança")
	return true

func has_save() -> bool:
	if not _save_profile_valid:
		return false
	_ensure_species_registry_loaded()
	return not _read_save_result(_save_path).is_empty() or not _read_save_result(_backup_save_path).is_empty()

func delete_save() -> void:
	if not _save_profile_valid:
		return
	_remove_if_present(_save_path)
	_remove_if_present(_temp_save_path)
	_remove_if_present(_backup_save_path)

func _build_save_data() -> Dictionary:
	GameState.normalize_act_1_completion()
	return {
		"schema_version": SAVE_SCHEMA_VERSION,
		"coins": GameState.money,
		"fish_inventory": GameState.fish_inventory.duplicate(true),
		"next_catch_id": GameState.next_catch_id,
		"current_bait": GameState.current_bait,
		"unlocked_baits": GameState.unlocked_baits.duplicate(),
		"caught_fish": GameState.caught_fish.duplicate(true),
		"act_1_completed": GameState.act_1_completed,
		"current_act": GameState.current_act,
		"current_map_id": GameState.current_map_id,
		"unlocked_map_ids": GameState.unlocked_map_ids.duplicate(),
		"completed_act_ids": GameState.completed_act_ids.duplicate(),
		"rod_level": GameState.rod_level,
		"hook_level": GameState.hook_level,
		"unlocked_rod_ids": GameState.unlocked_rod_ids.duplicate(),
		"equipped_rod_id": GameState.equipped_rod_id,
		"act2_plug_retrieval_tutorial_seen": GameState.act2_plug_retrieval_tutorial_seen,
		"pending_mare_mansa_cutscene": GameState.pending_mare_mansa_cutscene,
		"pending_pituacu_celebration": GameState.pending_pituacu_celebration
	}

func _write_text_file(path: String, content: String) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(content)
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	return write_error == OK

func _read_valid_save(path: String) -> Dictionary:
	var result: Dictionary = _read_save_result(path)
	return result.get("data", {})

func _read_save_result(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_warning("[SaveManager] Não foi possível abrir %s" % path)
		return {}
	var serialized_data: String = file.get_as_text()
	file.close()
	var json: JSON = JSON.new()
	if json.parse(serialized_data) != OK:
		push_warning("[SaveManager] JSON inválido em %s" % path)
		return {}
	var validated_data: Dictionary = _validate_save_data(json.data)
	if validated_data.is_empty():
		return {}
	var raw_completion: Variant = json.data.get("act_1_completed", false)
	var was_stored_false: bool = raw_completion == null or (raw_completion is bool and not raw_completion)
	var promoted: bool = was_stored_false and bool(validated_data.get("act_1_completed", false))
	return {
		"data": validated_data,
		"migrated": int(json.data["schema_version"]) == LEGACY_SAVE_SCHEMA_VERSION,
		"promoted": promoted
	}

func _validate_save_data(raw_data: Variant) -> Dictionary:
	if not raw_data is Dictionary:
		push_warning("[SaveManager] Raiz do save inválida")
		return {}
	var data: Dictionary = raw_data
	var schema_version: Variant = data.get("schema_version")
	if not _is_integer(schema_version) or int(schema_version) not in [LEGACY_SAVE_SCHEMA_VERSION, SAVE_SCHEMA_VERSION]:
		push_warning("[SaveManager] Schema do save não é suportado")
		return {}
	var normalized_schema_version: int = int(schema_version)
	var coins: Variant = data.get("coins")
	if not _is_non_negative_integer(coins):
		push_warning("[SaveManager] Campo coins inválido")
		return {}
	var inventory: Array[Dictionary] = _validate_inventory(data.get("fish_inventory"))
	if inventory.is_empty() and not (data.get("fish_inventory") is Array and data["fish_inventory"].is_empty()):
		return {}
	var unlocked_baits: Array[String] = _validate_unlocked_baits(data.get("unlocked_baits"))
	if unlocked_baits.is_empty():
		return {}
	var current_bait: Variant = data.get("current_bait")
	if not current_bait is String or not EquipmentRegistry.is_known_bait(current_bait) or current_bait not in unlocked_baits:
		push_warning("[SaveManager] Isca selecionada inválida")
		return {}
	var caught_fish: Dictionary = _validate_caught_fish(data.get("caught_fish"))
	if caught_fish.is_empty() and not (data.get("caught_fish") is Dictionary and data["caught_fish"].is_empty()):
		return {}
	var completion_flag: Variant = data.get("act_1_completed", false)
	if completion_flag != null and not (completion_flag is bool):
		push_warning("[SaveManager] Flag de conclusão inválida")
		return {}
	var saved_next_catch_id: Variant = data.get("next_catch_id")
	if not _is_positive_integer(saved_next_catch_id):
		push_warning("[SaveManager] next_catch_id inválido")
		return {}
	var highest_catch_id: int = 0
	for fish: Dictionary in inventory:
		highest_catch_id = max(highest_catch_id, int(fish["catch_id"]))
	var repaired_next_catch_id: int = max(int(saved_next_catch_id), highest_catch_id + 1, 1)
	var normalized_data: Dictionary = {
		"schema_version": SAVE_SCHEMA_VERSION,
		"coins": int(coins),
		"fish_inventory": inventory,
		"next_catch_id": repaired_next_catch_id,
		"current_bait": current_bait,
		"unlocked_baits": unlocked_baits,
		"caught_fish": caught_fish,
		"act_1_completed": bool(completion_flag) or _has_all_act_1_species(caught_fish)
	}
	if normalized_schema_version == LEGACY_SAVE_SCHEMA_VERSION:
		return _add_v2_defaults(normalized_data)
	var rod_state: Dictionary = _normalize_rod_state(data)
	if rod_state.is_empty():
		return {}
	normalized_data.merge(rod_state)
	var progression: Dictionary = _validate_v2_progression(
		data, bool(normalized_data["act_1_completed"])
	)
	if progression.is_empty():
		return {}
	normalized_data.merge(progression)
	var tutorial_seen: Variant = data.get("act2_plug_retrieval_tutorial_seen", false)
	if not tutorial_seen is bool:
		push_warning("[SaveManager] Flag de tutorial do plug inválida")
		return {}
	normalized_data["act2_plug_retrieval_tutorial_seen"] = bool(tutorial_seen)
	var pending_cutscene: Variant = data.get("pending_mare_mansa_cutscene", false)
	if not pending_cutscene is bool:
		push_warning("[SaveManager] Flag pendente da Maré Mansa inválida")
		return {}
	normalized_data["pending_mare_mansa_cutscene"] = (
		bool(pending_cutscene)
		and "act_2" not in normalized_data["completed_act_ids"]
	)
	_normalize_act_1_completion(normalized_data)
	var pituacu_pending: Variant = data.get("pending_pituacu_celebration", false)
	if not pituacu_pending is bool:
		return {}
	normalized_data["pending_pituacu_celebration"] = bool(pituacu_pending) and "act_3" in normalized_data["completed_act_ids"]
	return normalized_data

func _validate_inventory(raw_inventory: Variant) -> Array[Dictionary]:
	var inventory: Array[Dictionary] = []
	if not raw_inventory is Array:
		push_warning("[SaveManager] Inventário inválido")
		return inventory
	var seen_catch_ids: Dictionary = {}
	for raw_fish: Variant in raw_inventory:
		if not raw_fish is Dictionary:
			push_warning("[SaveManager] Entrada de inventário inválida")
			return []
		var fish: Dictionary = raw_fish
		var catch_id: Variant = fish.get("catch_id")
		var species_id: Variant = fish.get("species_id")
		var weight: Variant = fish.get("weight")
		if not _is_positive_integer(catch_id) or not species_id is String or not _is_valid_species_id(species_id) or not _is_positive_number(weight):
			push_warning("[SaveManager] Entrada de inventário inválida")
			return []
		var canonical_catch_id: int = int(catch_id)
		if seen_catch_ids.has(canonical_catch_id):
			push_warning("[SaveManager] IDs de espécime duplicados")
			return []
		seen_catch_ids[canonical_catch_id] = true
		inventory.append({
			"catch_id": canonical_catch_id,
			"species_id": species_id,
			"weight": float(weight)
		})
	return inventory

func _validate_unlocked_baits(raw_baits: Variant) -> Array[String]:
	var validated_baits: Array = []
	if not raw_baits is Array:
		push_warning("[SaveManager] Lista de iscas inválida")
		return _to_typed_string_array(validated_baits)
	for bait_id: Variant in raw_baits:
		if not bait_id is String or not EquipmentRegistry.is_known_bait(bait_id):
			push_warning("[SaveManager] Isca desbloqueada inválida")
			validated_baits.clear()
			return _to_typed_string_array(validated_baits)
		validated_baits.append(bait_id)
	if "minhoca" not in validated_baits:
		push_warning("[SaveManager] Isca inicial ausente")
		validated_baits.clear()
		return _to_typed_string_array(validated_baits)
	return _normalize_bait_order(validated_baits)

func _validate_caught_fish(raw_caught_fish: Variant) -> Dictionary:
	var caught_fish: Dictionary = {}
	if not raw_caught_fish is Dictionary:
		push_warning("[SaveManager] Progresso de espécies inválido")
		return caught_fish
	for raw_species_id: Variant in raw_caught_fish:
		if not raw_species_id is String or not _is_valid_species_id(raw_species_id):
			push_warning("[SaveManager] Espécie capturada inválida")
			return {}
		var raw_catch_data: Variant = raw_caught_fish[raw_species_id]
		if not raw_catch_data is Dictionary:
			push_warning("[SaveManager] Dados de espécie capturada inválidos")
			return {}
		var catch_data: Dictionary = raw_catch_data
		var count: Variant = catch_data.get("count")
		var biggest_weight: Variant = catch_data.get("biggest_weight")
		if not _is_positive_integer(count) or not _is_positive_number(biggest_weight):
			push_warning("[SaveManager] Dados de espécie capturada inválidos")
			return {}
		var map_ids: Array[String] = []
		var saved_locations: Variant = catch_data.get("map_ids")
		if saved_locations is Array:
			for map_id: String in MapRegistry.MAP_DISPLAY_ORDER:
				if saved_locations.has(map_id):
					map_ids.append(map_id)
		var smallest_weight: Variant = catch_data.get("smallest_weight")
		var known_minimum: float = float(biggest_weight) if int(count) == 1 else 0.0
		if _is_positive_number(smallest_weight) and float(smallest_weight) <= float(biggest_weight):
			known_minimum = float(smallest_weight)
		var first_catch_id: Variant = catch_data.get("first_catch_id")
		caught_fish[raw_species_id] = {
			"first_catch_id": int(first_catch_id) if _is_positive_integer(first_catch_id) else 0,
			"count": int(count),
			"biggest_weight": float(biggest_weight),
			"smallest_weight": known_minimum,
			"map_ids": map_ids
		}
	return caught_fish

func _apply_save_data(data: Dictionary) -> void:
	GameState.money = int(data["coins"])
	GameState.fish_inventory = data["fish_inventory"]
	GameState.next_catch_id = int(data["next_catch_id"])
	GameState.unlocked_baits = _to_typed_string_array(data["unlocked_baits"])
	GameState.current_bait = data["current_bait"]
	GameState.caught_fish = data["caught_fish"]
	GameState.current_act = int(data["current_act"])
	GameState.player_age = int(MapRegistry.get_map_metadata(data["current_map_id"]).get("player_age", GameState.player_age))
	GameState.current_map_id = data["current_map_id"]
	GameState.unlocked_map_ids = _to_typed_string_array(data["unlocked_map_ids"])
	GameState.completed_act_ids = _to_typed_string_array(data["completed_act_ids"])
	GameState.rod_level = int(data["rod_level"])
	GameState.hook_level = int(data["hook_level"])
	GameState.unlocked_rod_ids = _to_typed_string_array(data["unlocked_rod_ids"])
	GameState.equipped_rod_id = data["equipped_rod_id"]
	GameState.act2_plug_retrieval_tutorial_seen = bool(
		data.get("act2_plug_retrieval_tutorial_seen", false)
	)
	GameState.pending_mare_mansa_cutscene = bool(
		data.get("pending_mare_mansa_cutscene", false)
	)
	GameState.pending_pituacu_celebration = bool(data.get("pending_pituacu_celebration", false))
	GameState.act_1_completed = GameState.act_1_completed or bool(data["act_1_completed"])
	GameState.normalize_act_1_completion()
	print("[SaveManager] LOAD_APPLY coins=%d" % GameState.money)

func _add_v2_defaults(core_data: Dictionary) -> Dictionary:
	var normalized_data: Dictionary = core_data.duplicate(true)
	normalized_data.merge({
		"current_act": GameState.DEFAULT_CURRENT_ACT,
		"current_map_id": GameState.DIQUE_DO_TORORO_MAP_ID,
		"unlocked_map_ids": _to_typed_string_array([GameState.DIQUE_DO_TORORO_MAP_ID]),
		"completed_act_ids": _to_typed_string_array([]),
		"rod_level": GameState.DEFAULT_ROD_LEVEL,
		"hook_level": GameState.DEFAULT_HOOK_LEVEL,
		"unlocked_rod_ids": _to_typed_string_array([]),
		"equipped_rod_id": "",
		"act2_plug_retrieval_tutorial_seen": false,
		"pending_mare_mansa_cutscene": false,
		"pending_pituacu_celebration": false
	})
	_normalize_act_1_completion(normalized_data)
	return normalized_data

func _validate_v2_progression(
	data: Dictionary, act_1_completed: bool
) -> Dictionary:
	var raw_completed_act_ids: Variant = data.get("completed_act_ids", [])
	if not raw_completed_act_ids is Array:
		push_warning("[SaveManager] completed_act_ids inválido")
		return {}
	var completed_act_ids: Array[String] = _validate_id_array(raw_completed_act_ids, "completed_act_ids")
	if completed_act_ids.is_empty() and not raw_completed_act_ids.is_empty():
		return {}
	var current_map_id: Variant = data.get("current_map_id", GameState.DIQUE_DO_TORORO_MAP_ID)
	if not current_map_id is String or current_map_id.is_empty():
		current_map_id = GameState.DIQUE_DO_TORORO_MAP_ID
	var requested_unlocked_map_ids: Array[String] = _validate_id_array(
		data.get("unlocked_map_ids", [GameState.DIQUE_DO_TORORO_MAP_ID]),
		"unlocked_map_ids"
	)
	if requested_unlocked_map_ids.is_empty():
		return {}
	var unlocked_map_ids: Array[String] = [GameState.DIQUE_DO_TORORO_MAP_ID]
	for map_id: String in requested_unlocked_map_ids:
		if (
			map_id == GameState.DIQUE_DO_TORORO_MAP_ID
			or not MapRegistry.is_registered(map_id)
			or not MapRegistry.has_routable_scene(map_id)
		):
			continue
		if MapRegistry.get_act_id(map_id) == "act_3" and "act_2" not in completed_act_ids:
			continue
		if MapRegistry.get_act_id(map_id) == GameState.ACT_1_ID or act_1_completed:
			unlocked_map_ids.append(map_id)
	if (
		current_map_id not in unlocked_map_ids
		or not MapRegistry.is_registered(current_map_id)
		or not MapRegistry.has_routable_scene(current_map_id)
	):
		push_warning("[SaveManager] Mapa salvo indisponível; usando Dique do Tororó")
		current_map_id = GameState.DIQUE_DO_TORORO_MAP_ID
	var resolved_act_id: String = MapRegistry.get_act_id(current_map_id)
	var resolved_act_text: String = resolved_act_id.trim_prefix("act_")
	if (
		resolved_act_text == resolved_act_id
		or not resolved_act_text.is_valid_int()
		or resolved_act_text.to_int() <= 0
	):
		return {}
	var resolved_current_act: int = resolved_act_text.to_int()
	var rod_level: Variant = data.get("rod_level", GameState.DEFAULT_ROD_LEVEL)
	var hook_level: Variant = data.get("hook_level", GameState.DEFAULT_HOOK_LEVEL)
	if not _is_positive_integer(rod_level) or not _is_positive_integer(hook_level):
		push_warning("[SaveManager] Nível de equipamento inválido")
		return {}
	return {
		"current_act": resolved_current_act,
		"current_map_id": current_map_id,
		"unlocked_map_ids": unlocked_map_ids,
		"completed_act_ids": completed_act_ids,
		"rod_level": int(rod_level),
		"hook_level": int(hook_level)
	}

func _validate_id_array(raw_ids: Variant, field_name: String) -> Array[String]:
	var validated_ids: Array = []
	if not raw_ids is Array:
		push_warning("[SaveManager] %s inválido" % field_name)
		return _to_typed_string_array(validated_ids)
	for raw_id: Variant in raw_ids:
		if not raw_id is String or raw_id.is_empty() or raw_id in validated_ids:
			push_warning("[SaveManager] %s inválido" % field_name)
			validated_ids.clear()
			return _to_typed_string_array(validated_ids)
		validated_ids.append(raw_id)
	return _to_typed_string_array(validated_ids)

func _normalize_rod_state(data: Dictionary) -> Dictionary:
	var unlocked_rod_ids: Array[String] = []
	if data.has("unlocked_rod_ids"):
		var raw_rod_ids: Variant = data["unlocked_rod_ids"]
		if not raw_rod_ids is Array:
			push_warning("[SaveManager] unlocked_rod_ids inválido")
			return {}
		var requested_rod_ids: Dictionary = {}
		for rod_id: Variant in raw_rod_ids:
			if not rod_id is String or not EquipmentRegistry.is_known_rod(rod_id):
				push_warning("[SaveManager] unlocked_rod_ids inválido")
				return {}
			requested_rod_ids[rod_id] = true
		for entry: Dictionary in EquipmentRegistry.get_all_rods():
			var rod_id: String = entry.get("id", "")
			if requested_rod_ids.has(rod_id):
				unlocked_rod_ids.append(rod_id)
	var equipped_rod_id: String = ""
	if data.has("equipped_rod_id"):
		var raw_equipped_rod_id: Variant = data["equipped_rod_id"]
		if not raw_equipped_rod_id is String:
			push_warning("[SaveManager] equipped_rod_id inválido")
			return {}
		equipped_rod_id = raw_equipped_rod_id
	if not equipped_rod_id.is_empty() and (
		not EquipmentRegistry.is_known_rod(equipped_rod_id)
		or equipped_rod_id not in unlocked_rod_ids
	):
		push_warning("[SaveManager] Vara equipada inválida")
		return {}
	return {
		"unlocked_rod_ids": unlocked_rod_ids,
		"equipped_rod_id": equipped_rod_id
	}

func _normalize_bait_order(bait_ids: Array) -> Array[String]:
	var requested_bait_ids: Dictionary = {}
	for bait_id: Variant in bait_ids:
		requested_bait_ids[bait_id] = true
	var normalized_baits: Array[String] = []
	for entry: Dictionary in EquipmentRegistry.get_all_baits():
		var bait_id: String = entry.get("id", "")
		if requested_bait_ids.has(bait_id):
			normalized_baits.append(bait_id)
	return normalized_baits

func _normalize_act_1_completion(data: Dictionary) -> void:
	var completed_act_ids: Array[String] = _to_typed_string_array(data["completed_act_ids"])
	var act_1_completed: bool = bool(data["act_1_completed"])
	if act_1_completed and GameState.ACT_1_ID not in completed_act_ids:
		completed_act_ids.append(GameState.ACT_1_ID)
	if GameState.ACT_1_ID in completed_act_ids:
		act_1_completed = true
	data["completed_act_ids"] = completed_act_ids
	data["act_1_completed"] = act_1_completed

func _to_typed_string_array(validated_values: Array) -> Array[String]:
	var typed_values: Array[String] = []
	for value: Variant in validated_values:
		if not value is String:
			push_error("[SaveManager] Conversão interna recebeu valor não validado como String")
			typed_values.clear()
			return typed_values
		typed_values.append(value)
	return typed_values

func _preserve_active_save_backup() -> bool:
	var active_data: Dictionary = _read_valid_save(_save_path)
	if active_data.is_empty():
		return true
	var active_file: FileAccess = FileAccess.open(_save_path, FileAccess.READ)
	if not active_file:
		return false
	var active_contents: String = active_file.get_as_text()
	active_file.close()
	if not _write_text_file(_backup_save_path, active_contents):
		push_warning("[SaveManager] Falha ao atualizar o backup do save")
		return false
	return not _read_valid_save(_backup_save_path).is_empty()

func _promote_temp_save() -> bool:
	var rename_error: Error = DirAccess.rename_absolute(_temp_save_path, _save_path)
	if rename_error == OK:
		return true
	if not FileAccess.file_exists(_save_path):
		return false
	var remove_error: Error = DirAccess.remove_absolute(_save_path)
	if remove_error != OK:
		return false
	rename_error = DirAccess.rename_absolute(_temp_save_path, _save_path)
	if rename_error == OK:
		return true
	_restore_backup_after_failed_promotion()
	return false

func _restore_backup_after_failed_promotion() -> void:
	if _read_valid_save(_backup_save_path).is_empty():
		return
	var backup_file: FileAccess = FileAccess.open(_backup_save_path, FileAccess.READ)
	if not backup_file:
		return
	var backup_contents: String = backup_file.get_as_text()
	backup_file.close()
	if not _write_text_file(_save_path, backup_contents):
		push_error("[SaveManager] Falha ao restaurar o backup do save")

func _verify_active_save(expected_data: Dictionary) -> bool:
	var expected_json: JSON = JSON.new()
	if expected_json.parse(JSON.stringify(expected_data)) != OK:
		push_warning("[SaveManager] Readback falhou: payload esperado não serializou")
		return false
	var expected_canonical: Dictionary = _validate_save_data(expected_json.data)
	if expected_canonical.is_empty():
		push_warning("[SaveManager] Readback falhou: payload esperado não passou pela validação canônica")
		return false
	var active_result: Dictionary = _read_save_result(_save_path)
	if active_result.is_empty():
		push_warning("[SaveManager] Readback falhou: save ativo não pôde ser aberto, analisado ou validado")
		return false
	var active_canonical: Dictionary = active_result["data"]
	if active_canonical != expected_canonical:
		push_warning("[SaveManager] Readback falhou: divergência no payload canônico")
		return false
	print("[SaveManager] SAVE_ACTIVE_VERIFIED coins=%d" % int(expected_data["coins"]))
	return true

func _save_failed(operation: String) -> void:
	push_error("[SaveManager] SAVE_FAILED operation=%s" % operation)

func _remove_if_present(path: String) -> void:
	if FileAccess.file_exists(path):
		var remove_error: Error = DirAccess.remove_absolute(path)
		if remove_error != OK:
			push_warning("[SaveManager] Não foi possível remover %s" % path)

func _is_valid_species_id(species_id: String) -> bool:
	return not FishData.get_species(species_id).is_empty()

func _ensure_species_registry_loaded() -> void:
	if FishData.species.is_empty():
		FishData.load_data()

func _has_all_act_1_species(caught_fish: Dictionary) -> bool:
	for species_id: String in ["tilapia", "carpa", "tambaqui", "tucunare"]:
		var catch_data: Variant = caught_fish.get(species_id)
		if not catch_data is Dictionary or not _is_positive_integer(catch_data.get("count")):
			return false
	return true

func _is_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_equal_approx(float(value), floor(float(value)))

func _is_non_negative_integer(value: Variant) -> bool:
	return _is_integer(value) and int(value) >= 0

func _is_positive_integer(value: Variant) -> bool:
	return _is_integer(value) and int(value) > 0

func _is_positive_number(value: Variant) -> bool:
	return (value is int or value is float) and float(value) > 0.0
