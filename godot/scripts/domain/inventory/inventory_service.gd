extends RefCounted

## Engine-independent item-count store; item behavior lives in the application layer.

var catalog: Dictionary = {}
var quantities: Dictionary = {}


func configure(item_definitions: Dictionary) -> void:
	catalog = item_definitions.duplicate(true)


func load_data(data: Dictionary) -> void:
	quantities.clear()
	for item_id_variant in data.keys():
		var item_id: String = str(item_id_variant)
		var amount: int = maxi(0, int(data[item_id_variant]))
		if catalog.has(item_id) and amount > 0:
			var maximum: int = maxi(1, int(catalog[item_id].get("max_stack", 99)))
			quantities[item_id] = mini(amount, maximum)


func count(item_id: String) -> int:
	return maxi(0, int(quantities.get(item_id, 0)))


func add(item_id: String, amount: int = 1) -> bool:
	if not catalog.has(item_id) or amount <= 0:
		return false
	var maximum: int = maxi(1, int(catalog[item_id].get("max_stack", 99)))
	var updated: int = count(item_id) + amount
	if updated > maximum:
		return false
	quantities[item_id] = updated
	return true


func consume(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or count(item_id) < amount:
		return false
	var remaining: int = count(item_id) - amount
	if remaining == 0:
		quantities.erase(item_id)
	else:
		quantities[item_id] = remaining
	return true


func get_definition(item_id: String) -> Dictionary:
	return catalog.get(item_id, {}).duplicate(true)


func to_dict() -> Dictionary:
	return quantities.duplicate(true)
