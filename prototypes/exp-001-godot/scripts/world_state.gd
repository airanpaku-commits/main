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
	for change in result["changes"]:
		if not change is Dictionary:
			return false
		var object_id := str(change.get("object_id", ""))
		var property_name := str(change.get("property", ""))
		if not objects.has(object_id) or property_name == "":
			return false
		if not objects[object_id].has(property_name):
			return false
	# Validate all changes before applying any of them.
	for change in result["changes"]:
		objects[str(change["object_id"])][str(change["property"])] = change.get("value")
	history.append({
		"action": str(result.get("action", "")),
		"explanation": str(result.get("explanation", "")),
		"changes": result["changes"].duplicate(true)
	})
	return true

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
