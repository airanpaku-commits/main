class_name WorldState
extends RefCounted

var objects: Dictionary = {}
var history: Array[Dictionary] = []

func _init() -> void:
	objects = {
		"water": {"name": "水", "properties": ["liquid", "conductive"], "wet": false, "amount": 3},
		"metal_plate": {"name": "金属板", "properties": ["solid", "conductive"], "wet": false, "connected": false},
		"battery": {"name": "電池", "properties": ["power_source"], "charge": 2},
		"wood": {"name": "木材", "properties": ["solid", "flammable"], "wet": false},
		"rope": {"name": "ロープ", "properties": ["flexible", "tensile"], "tied_to": ""}
	}

func snapshot() -> Dictionary:
	return objects.duplicate(true)

func apply_result(result: Dictionary) -> bool:
	if not result.has("changes") or not result["changes"] is Array:
		return false

	# Validate the entire proposal before mutating state.
	var seen: Dictionary = {}
	for change in result["changes"]:
		if not change is Dictionary:
			return false
		var object_id := str(change.get("object_id", ""))
		var property_name := str(change.get("property", ""))
		if not objects.has(object_id) or property_name == "" or not change.has("value"):
			return false
		if not objects[object_id].has(property_name):
			return false
		var change_key := object_id + "." + property_name
		if seen.has(change_key):
			return false
		seen[change_key] = true
		if not _is_valid_value(object_id, property_name, change["value"]):
			return false

	for change in result["changes"]:
		objects[str(change["object_id"])][str(change["property"])] = change["value"]

	history.append({
		"action": str(result.get("action", "")),
		"explanation": str(result.get("explanation", "")),
		"changes": result["changes"].duplicate(true)
	})
	return true

func _is_valid_value(object_id: String, property_name: String, value: Variant) -> bool:
	match object_id + "." + property_name:
		"metal_plate.wet", "metal_plate.connected", "wood.wet":
			return typeof(value) == TYPE_BOOL
		"water.amount":
			return typeof(value) == TYPE_INT and value >= 0 and value <= 3
		"battery.charge":
			return typeof(value) == TYPE_INT and value >= 0 and value <= 2
		"rope.tied_to":
			return typeof(value) == TYPE_STRING and (value == "" or objects.has(value))
		_:
			return false

func describe() -> String:
	var lines: Array[String] = []
	for object_id in objects:
		var item: Dictionary = objects[object_id]
		var details: Array[String] = []
		for key in item:
			if key != "name" and key != "properties":
				details.append("%s=%s" % [key, str(item[key])])
		lines.append("%s (%s): %s" % [item["name"], ", ".join(item["properties"]), ", ".join(details)])
	return "\n".join(lines)
