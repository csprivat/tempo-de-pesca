extends RefCounted
class_name EquipmentRegistry

const BAIT_ARTIFICIAL_ID: String = "artificial"
const BAIT_COASTAL_PLUG_ID: String = "plug_costeiro"
const BOTTOM_LURE_ART := "res://assets/acts/act_3/equipment/bottom_jig_v1.svg"
const BAIT_BOTTOM_LURE_ID: String = "isca_fundo"
const REGIONAL_BAIT_IDS: Array[String] = [BAIT_COASTAL_PLUG_ID, BAIT_BOTTOM_LURE_ID]

const RODS: Array[Dictionary] = [
	{
		"id": "rod_fabio",
		"slot_index": 0,
		"display_name": "Maré Mansa",
		"role": "gifted",
		"level": 1,
		"source": "Presente de Fábio",
		"classification": "rod_with_reel",
		"visual_path": "res://assets/acts/act_2/equipment/mare_mansa/rod_fabio_mare_mansa_v1.png"
	},
	{
		"id": "rod_purchasable_1",
		"slot_index": 1,
		"display_name": "Brisa",
		"role": "purchasable_1",
		"level": 2,
		"price": 600,
		"visual_path": "res://assets/acts/act_2/equipment/fishing/rod_act2_slot_02_right_v1.png"
	},
	{
		"id": "rod_purchasable_2",
		"slot_index": 2,
		"display_name": "Correnteza",
		"role": "purchasable_2",
		"level": 3,
		"price": 1800,
		"visual_path": "res://assets/acts/act_2/equipment/fishing/rod_act2_slot_03_right_v1.png"
	}
]

const BAITS: Array[Dictionary] = [
	{
		"id": "minhoca",
		"slot_index": 0,
		"display_name": "Minhoca",
		"origin_act_id": "act_1"
	},
	{
		"id": "massa",
		"slot_index": 1,
		"display_name": "Massa",
		"origin_act_id": "act_1"
	},
	{
		"id": BAIT_ARTIFICIAL_ID,
		"slot_index": 2,
		"display_name": "Plug de meia-água",
		"origin_act_id": "act_1"
	},
	{
		"id": "camarao",
		"slot_index": 3,
		"display_name": "Camarão",
		"origin_act_id": "act_2",
		"required_map_id": "itacimirim"
	},
	{
		"id": "sardinha",
		"slot_index": 4,
		"display_name": "Sardinha",
		"origin_act_id": "act_2",
		"required_map_id": "itacimirim"
	},
	{
		"id": BAIT_COASTAL_PLUG_ID,
		"slot_index": 5,
		"display_name": "Plug costeiro",
		"origin_act_id": "act_2",
		"required_map_id": "itacimirim",
		"tint": Color("81d6ed")
	},
	{
		"id": BAIT_BOTTOM_LURE_ID,
		"slot_index": 6,
		"display_name": "Isca de fundo",
		"origin_act_id": "act_3",
		"required_map_id": "pituacu",
		"tint": Color.WHITE
	}
]

static func is_artificial_bait(bait_id: String) -> bool:
	return bait_id == BAIT_ARTIFICIAL_ID or bait_id in REGIONAL_BAIT_IDS

static func get_bait_tint(bait_id: String) -> Color:
	return get_bait_entry(bait_id).get("tint", Color.WHITE)

static func get_all_rods() -> Array[Dictionary]:
	return RODS.duplicate(true)

static func get_all_baits() -> Array[Dictionary]:
	return BAITS.duplicate(true)

static func is_known_rod(rod_id: String) -> bool:
	return not get_rod_entry(rod_id).is_empty()

static func is_known_bait(bait_id: String) -> bool:
	return not get_bait_entry(bait_id).is_empty()

static func get_rod_entry(rod_id: String) -> Dictionary:
	return _get_entry_by_id(RODS, rod_id)

static func get_bait_entry(bait_id: String) -> Dictionary:
	return _get_entry_by_id(BAITS, bait_id)

static func _get_entry_by_id(entries: Array[Dictionary], entry_id: String) -> Dictionary:
	if entry_id.is_empty():
		return {}
	for entry: Dictionary in entries:
		if entry.get("id") == entry_id:
			return entry.duplicate(true)
	return {}
