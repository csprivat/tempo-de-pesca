extends Node

const REQUIRED_SPECIES_FIELDS: Array[String] = [
	"id", "name_pt", "name_en", "rarity",
	"length_range_cm", "length_weight_a", "length_weight_b", "sale_price_per_kg",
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
const DEFAULT_FULL_PRICE_KG: float = 1.0
const RARITY_SALE_MULTIPLIER := {
	"common": 1.0,
	"uncommon": 1.15,
	"rare": 1.30,
	"legendary": 1.50,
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
	var length_range: Variant = record.length_range_cm
	if not length_range is Array or length_range.size() != 2:
		return false
	for value: Variant in [
		length_range[0], length_range[1],
		record.length_weight_a, record.length_weight_b, record.sale_price_per_kg,
		record.get("sale_full_price_kg", DEFAULT_FULL_PRICE_KG),
	]:
		if not (value is float or value is int) or not is_finite(float(value)) or float(value) <= 0.0:
			return false
	return float(length_range[0]) < float(length_range[1])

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
	var full_price_kg := float(s.get("sale_full_price_kg", DEFAULT_FULL_PRICE_KG))
	# Extra weight gradually earns less per kg after the species' reference size.
	var valued_weight := weight
	if weight > full_price_kg:
		valued_weight = full_price_kg * (1.0 + log(weight) - log(full_price_kg))
	var rate := float(s.sale_price_per_kg) * float(RARITY_SALE_MULTIPLIER[s.rarity])
	return maxi(1, roundi(valued_weight * rate))
