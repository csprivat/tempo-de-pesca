extends Node

const REQUIRED_SPECIES_FIELDS: Array[String] = [
	"id", "name_pt", "name_en", "rarity", "min_weight", "max_weight",
	"fight_strength", "fight_stamina", "bite_speed", "bite_window_ms",
	"bait_preference", "description_pt", "description_en", "sprite"
]
const RARITY_WEIGHTS: Dictionary = {
	"common": 100,
	"uncommon": 30,
	"rare": 8,
	"legendary": 2
}

var species: Array = []
var rarity_multipliers: Dictionary = {}

# A small catch remains useful toward permanent bait unlocks.
# Weight is in kilograms; rarity adds a fixed premium to the sale value.
const BASE_CATCH_VALUE: float = 5.0
const COINS_PER_KG: float = 20.0
const RARITY_SALE_BONUS := {
	"common": 0.0,
	"uncommon": 5.0,
	"rare": 12.0,
	"legendary": 25.0,
}

func _ready() -> void:
	load_data()

func load_data() -> void:
	var file = FileAccess.open("res://assets/data/fish.json", FileAccess.READ)
	if not file:
		push_error("[FishData] Não foi possível abrir fish.json")
		return
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if not data is Dictionary:
		push_error("[FishData] fish.json inválido")
		return
	species = []
	var loaded_species = data.get("species", [])
	if not loaded_species is Array:
		push_warning("[FishData] O campo species deve ser um Array")
		return
	for record in loaded_species:
		if _is_valid_species(record):
			species.append(record)
		else:
			push_warning("[FishData] Registro de espécie inválido ignorado")
	var loaded_multipliers = data.get("rarity_multipliers", {})
	rarity_multipliers = loaded_multipliers if loaded_multipliers is Dictionary else {}

func _is_valid_species(record: Variant) -> bool:
	if not record is Dictionary:
		return false
	for field in REQUIRED_SPECIES_FIELDS:
		if not record.has(field):
			return false
	if not record["id"] is String or String(record["id"]).is_empty():
		return false
	if not record["bait_preference"] is Array:
		return false
	if record["rarity"] not in RARITY_WEIGHTS:
		return false
	return true

func get_species(species_id: String) -> Dictionary:
	for s in species:
		if s.get("id", "") == species_id:
			return s
	return {}

func get_species_by_rarity(rarity: String) -> Array:
	var result: Array = []
	for s in species:
		if s.get("rarity", "") == rarity:
			result.append(s)
	return result

func get_random_species(bait_type: String) -> Dictionary:
	var eligible: Array = []
	for s in species:
		var bait_preference = s.get("bait_preference", [])
		if not bait_preference is Array:
			push_warning("[FishData] bait_preference inválido em %s" % s.get("id", "<sem id>"))
			continue
		if bait_type in bait_preference:
			eligible.append(s)
	if eligible.is_empty():
		return {}
	var weights: Array = []
	for s in eligible:
		weights.append(int(RARITY_WEIGHTS.get(s.get("rarity", ""), 0)))
	var total: int = 0
	for w in weights:
		total += w
	if total <= 0:
		push_warning("[FishData] Sorteio ignorado: peso total das espécies é zero")
		return {}
	var roll: int = randi() % total
	var cumulative: int = 0
	for i in range(eligible.size()):
		cumulative += weights[i]
		if roll < cumulative:
			return eligible[i]
	return eligible[0]

func calculate_price(species_id: String, weight: float) -> int:
	var s = get_species(species_id)
	if s.is_empty() or not is_finite(weight) or weight <= 0.0:
		return 0
	# Diminishing returns above 1 kg prevent heavy legendary catches from
	# bypassing the permanent equipment progression in a single sale.
	var valued_weight := weight if weight <= 1.0 else 1.0 + log(weight)
	var rarity_bonus := float(RARITY_SALE_BONUS.get(s["rarity"], 0.0))
	return maxi(1, roundi(BASE_CATCH_VALUE + valued_weight * COINS_PER_KG + rarity_bonus))
