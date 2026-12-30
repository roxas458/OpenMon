extends RefCounted

## Reads portable JSON content into plain dictionaries.
## No gameplay decisions or engine objects are stored in the returned data.

var creatures: Dictionary = {}
var moves: Dictionary = {}
var encounter_tables: Dictionary = {}


func load_all() -> Dictionary:
	creatures.clear()
	moves.clear()
	encounter_tables.clear()

	var errors: Array[String] = []
	_load_directory("res://data/creatures", creatures, errors)
	_load_directory("res://data/moves", moves, errors)
	_load_directory("res://data/encounters", encounter_tables, errors)

	if not errors.is_empty():
		return {"ok": false, "errors": errors}

	if creatures.is_empty():
		return {"ok": false, "errors": ["No creature definitions were loaded."]}
	if moves.is_empty():
		return {"ok": false, "errors": ["No move definitions were loaded."]}

	for species_id in creatures:
		var species: Dictionary = creatures[species_id]
		for learn_entry in species.get("learnset", []):
			var move_id: String = str(learn_entry.get("move_id", ""))
			if not moves.has(move_id):
				errors.append("%s references missing move %s." % [species_id, move_id])

	for table_id in encounter_tables:
		var table: Dictionary = encounter_tables[table_id]
		var entries: Array = table.get("entries", [])
		if entries.is_empty():
			errors.append("%s has no encounter entries." % table_id)
		for entry in entries:
			var species_id: String = str(entry.get("species_id", ""))
			var weight: int = int(entry.get("weight", 0))
			var minimum_level: int = int(entry.get("min_level", 0))
			var maximum_level: int = int(entry.get("max_level", 0))
			if not creatures.has(species_id):
				errors.append("%s references missing creature %s." % [table_id, species_id])
			if weight <= 0:
				errors.append("%s has a non-positive encounter weight." % table_id)
			if minimum_level < 1 or maximum_level < minimum_level or maximum_level > 100:
				errors.append("%s has an invalid level range for %s." % [table_id, species_id])

	if not errors.is_empty():
		return {"ok": false, "errors": errors}

	return {
		"ok": true,
		"creature_count": creatures.size(),
		"move_count": moves.size(),
		"encounter_table_count": encounter_tables.size()
	}


func _load_directory(directory_path: String, destination: Dictionary, errors: Array[String]) -> void:
	var file_names: PackedStringArray = DirAccess.get_files_at(directory_path)
	if file_names.is_empty():
		errors.append("No JSON files found in %s." % directory_path)
		return

	file_names.sort()
	for file_name in file_names:
		if not file_name.ends_with(".json"):
			continue
		var full_path: String = directory_path.path_join(file_name)
		var file: FileAccess = FileAccess.open(full_path, FileAccess.READ)
		if file == null:
			errors.append("Could not open %s." % full_path)
			continue

		var parser := JSON.new()
		var parse_error: Error = parser.parse(file.get_as_text())
		file.close()
		if parse_error != OK:
			errors.append("%s:%d: %s" % [full_path, parser.get_error_line(), parser.get_error_message()])
			continue

		var parsed: Variant = parser.data
		if not parsed is Dictionary:
			errors.append("%s must contain a JSON object." % full_path)
			continue
		if int(parsed.get("schema_version", 0)) != 1:
			errors.append("%s has an unsupported schema_version." % full_path)
			continue

		var record_id: String = str(parsed.get("id", ""))
		if record_id.is_empty():
			errors.append("%s has no id." % full_path)
			continue
		if destination.has(record_id):
			errors.append("Duplicate content id: %s." % record_id)
			continue

		destination[record_id] = parsed


func get_creature(species_id: String) -> Dictionary:
	if not creatures.has(species_id):
		return {}
	return creatures[species_id].duplicate(true)


func get_move(move_id: String) -> Dictionary:
	if not moves.has(move_id):
		return {}
	return moves[move_id].duplicate(true)


func get_encounter_table(table_id: String) -> Dictionary:
	if not encounter_tables.has(table_id):
		return {}
	return encounter_tables[table_id].duplicate(true)
