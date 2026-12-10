extends Node

signal equipped_bait_changed

const ACT_1_ID: String = "act_1"
const DIQUE_DO_TORORO_MAP_ID: String = "dique_do_tororo"
const DEFAULT_CURRENT_ACT: int = 1
const DEFAULT_ROD_LEVEL: int = 1
const DEFAULT_HOOK_LEVEL: int = 1

# Progressão do jogador
var player_age: int = 8
var current_act: int = DEFAULT_CURRENT_ACT
var act_1_completed: bool = false
var current_map_id: String = DIQUE_DO_TORORO_MAP_ID
var unlocked_map_ids: Array[String] = [DIQUE_DO_TORORO_MAP_ID]
var completed_act_ids: Array[String] = []

# Economia
var money: int = 0

# Equipamento
const BAIT_PRICES: Dictionary = {
	# Permanent unlocks: entry-level variety, then rare/legendary access.
	"massa": 60,
	"artificial": 300,
	"camarao": 90,
	"sardinha": 120,
	EquipmentRegistry.BAIT_COASTAL_PLUG_ID: 350,
	EquipmentRegistry.BAIT_BOTTOM_LURE_ID: 450,
}

var rod_level: int = DEFAULT_ROD_LEVEL:
	get:
		# Equipment identity is authoritative; the backing value supports old saves.
		var rod := EquipmentRegistry.get_rod_entry(equipped_rod_id)
		return int(rod.get("level", rod_level))
var hook_level: int = DEFAULT_HOOK_LEVEL
var unlocked_rod_ids: Array[String] = []
var equipped_rod_id: String = ""
var unlocked_baits: Array[String] = ["minhoca"]
var current_bait: String = "minhoca":
	set(value):
		if current_bait == value:
			return
		current_bait = value
		equipped_bait_changed.emit()
var act2_plug_retrieval_tutorial_seen: bool = false
var pending_mare_mansa_cutscene: bool = false
var pending_pituacu_celebration: bool = false

# Log de peixes capturados
var caught_fish: Dictionary = {}
var fish_inventory: Array[Dictionary] = []
var next_catch_id: int = 1

# Cena anterior (para fluxo entre cenas)
var last_scene: String = ""

func add_money(amount: int) -> bool:
	if amount <= 0:
		push_error("[GameState] add_money: amount deve ser positivo, recebeu %d" % amount)
		return false
	money += amount
	return true

func spend_money(amount: int) -> bool:
	if amount <= 0:
		push_error("[GameState] spend_money: amount deve ser positivo, recebeu %d" % amount)
		return false
	if money >= amount:
		money -= amount
		return true
	return false

func has_bait(bait_id: String) -> bool:
	return EquipmentRegistry.is_known_bait(bait_id) and bait_id in unlocked_baits

func is_bait_offered(bait_id: String) -> bool:
	if not BAIT_PRICES.has(bait_id):
		return false
	var map_id := String(EquipmentRegistry.get_bait_entry(bait_id).get("required_map_id", ""))
	return map_id.is_empty() or is_map_available(map_id)

func unlock_bait(bait_id: String) -> bool:
	if not EquipmentRegistry.is_known_bait(bait_id) or has_bait(bait_id):
		return false
	unlocked_baits.append(bait_id)
	return true

func select_bait(bait_id: String) -> bool:
	if not has_bait(bait_id):
		return false
	current_bait = bait_id
	return true

func has_rod(rod_id: String) -> bool:
	return EquipmentRegistry.is_known_rod(rod_id) and rod_id in unlocked_rod_ids

func unlock_rod(rod_id: String) -> bool:
	if not EquipmentRegistry.is_known_rod(rod_id) or has_rod(rod_id):
		return false
	unlocked_rod_ids.append(rod_id)
	_normalize_unlocked_rod_ids()
	return true

func equip_rod(rod_id: String) -> bool:
	if not has_rod(rod_id):
		return false
	equipped_rod_id = rod_id
	return true

func purchase_rod(rod_id: String, equip_now: bool = true) -> bool:
	var rod := EquipmentRegistry.get_rod_entry(rod_id)
	var price := int(rod.get("price", 0))
	if price <= 0 or has_rod(rod_id) or money < price:
		return false
	if not unlock_rod(rod_id):
		return false
	money -= price
	return not equip_now or equip_rod(rod_id)

func complete_act(act_id: String) -> bool:
	if act_id.is_empty() or act_id in completed_act_ids:
		return false
	completed_act_ids.append(act_id)
	if act_id == ACT_1_ID:
		act_1_completed = true
	return true

func reset_new_game() -> void:
	player_age = 8
	current_act = DEFAULT_CURRENT_ACT
	act_1_completed = false
	current_map_id = DIQUE_DO_TORORO_MAP_ID
	unlocked_map_ids.clear()
	unlocked_map_ids.append(DIQUE_DO_TORORO_MAP_ID)
	completed_act_ids.clear()
	money = 0
	rod_level = DEFAULT_ROD_LEVEL
	hook_level = DEFAULT_HOOK_LEVEL
	unlocked_rod_ids.clear()
	equipped_rod_id = ""
	unlocked_baits.clear()
	unlocked_baits.append("minhoca")
	current_bait = "minhoca"
	act2_plug_retrieval_tutorial_seen = false
	pending_mare_mansa_cutscene = false
	pending_pituacu_celebration = false
	caught_fish = {}
	fish_inventory = []
	next_catch_id = 1
	last_scene = ""

func normalize_act_1_completion() -> void:
	if act_1_completed and ACT_1_ID not in completed_act_ids:
		completed_act_ids.append(ACT_1_ID)
	if ACT_1_ID in completed_act_ids:
		act_1_completed = true

func is_map_available(map_id: String) -> bool:
	if map_id.is_empty():
		return false
	if map_id == current_map_id:
		return true
	var act_id: String = MapRegistry.get_act_id(map_id)
	if act_id.is_empty():
		return map_id in unlocked_map_ids
	if act_id == ACT_1_ID:
		return true
	if act_id == "act_3":
		return "act_2" in completed_act_ids
	return act_1_completed

func is_act_unlocked(act_id: String) -> bool:
	var number_text := act_id.trim_prefix("act_")
	if number_text == act_id or not number_text.is_valid_int():
		return false
	var number := number_text.to_int()
	if number <= 0:
		return false
	return number == 1 or "act_%d" % (number - 1) in completed_act_ids

func select_map_destination(map_id: String) -> bool:
	if (
		not MapRegistry.is_registered(map_id)
		or not MapRegistry.has_routable_scene(map_id)
		or not is_map_available(map_id)
	):
		return false
	var act_id: String = MapRegistry.get_act_id(map_id)
	var act_number_text: String = act_id.trim_prefix("act_")
	if act_number_text == act_id or not act_number_text.is_valid_int():
		return false
	var act_number: int = act_number_text.to_int()
	if act_number <= 0:
		return false
	current_map_id = map_id
	current_act = act_number
	player_age = int(MapRegistry.get_map_metadata(map_id).get("player_age", player_age))
	if map_id not in unlocked_map_ids:
		unlocked_map_ids.append(map_id)
	return true

func add_fish_to_inventory(species_id: String, weight: float) -> bool:
	if species_id.is_empty() or weight <= 0.0:
		return false
	fish_inventory.append({
		"catch_id": next_catch_id,
		"species_id": species_id,
		"weight": weight
	})
	var first_capture := not caught_fish.has(species_id)
	record_catch(species_id, weight)
	if first_capture:
		caught_fish[species_id]["first_catch_id"] = next_catch_id
	next_catch_id += 1
	if MapRegistry.is_registered(current_map_id):
		var locations: Array = caught_fish[species_id].get("map_ids", [])
		if not locations.has(current_map_id):
			locations.append(current_map_id)
		caught_fish[species_id]["map_ids"] = locations
	return true

func clear_fish_inventory() -> void:
	fish_inventory.clear()

func has_caught_all_dique_species() -> bool:
	for species_id in ["tilapia", "carpa", "tambaqui", "tucunare"]:
		var catch_data = caught_fish.get(species_id, {})
		if not catch_data is Dictionary:
			return false
		var count = catch_data.get("count", 0)
		if not (count is int or count is float) or count <= 0:
			return false
	return true

func record_catch(species_id: String, weight: float) -> void:
	if not caught_fish.has(species_id):
		caught_fish[species_id] = {"count": 0, "biggest_weight": 0.0}
	var catch_data: Dictionary = caught_fish[species_id]
	var smallest_weight: float = catch_data.get("smallest_weight", 0.0)
	if smallest_weight <= 0.0 or weight < smallest_weight:
		catch_data["smallest_weight"] = weight
	catch_data["count"] += 1
	if weight > caught_fish[species_id]["biggest_weight"]:
		caught_fish[species_id]["biggest_weight"] = weight

func get_rod_power() -> float:
	# The cast model normalizes this value. Named rods share the initial
	# charge time; increasing it would only make an upgrade slower to charge.
	if EquipmentRegistry.is_known_rod(equipped_rod_id):
		return 30.0
	match rod_level:
		1: return 30.0
		2: return 50.0
		3: return 80.0
		_: return 30.0

func get_line_strength() -> float:
	match rod_level:
		1: return 40.0
		2: return 65.0
		3: return 100.0
		_: return 40.0

func get_hook_window_ms() -> int:
	match hook_level:
		1: return 500
		2: return 700
		_: return 500

func _normalize_unlocked_rod_ids() -> void:
	var owned_ids: Dictionary = {}
	for rod_id: String in unlocked_rod_ids:
		if EquipmentRegistry.is_known_rod(rod_id):
			owned_ids[rod_id] = true
	unlocked_rod_ids.clear()
	for entry: Dictionary in EquipmentRegistry.get_all_rods():
		var rod_id: String = entry.get("id", "")
		if owned_ids.has(rod_id):
			unlocked_rod_ids.append(rod_id)
