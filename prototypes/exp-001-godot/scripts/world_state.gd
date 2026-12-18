class_name WorldState
extends RefCounted

const InteractionProposal = preload("res://scripts/interaction_proposal.gd")

var objects: Dictionary = {}
var history: Array[Dictionary] = []
var revision: int = 0

func _init() -> void:
	objects = {
		"water": {"name": "水", "properties": ["liquid", "conductive"], "wet": false, "amount": 3},
		"metal_plate": {"name": "金属板", "properties": ["solid", "conductive"], "wet": false, "connected": false},
		"battery": {"name": "電池", "properties": ["power_source"], "charge": 2},
		"wood": {"name": "木材", "properties": ["solid", "flammable"], "wet": false},
		"rope": {"name": "ロープ", "properties": ["flexible", "tensile"], "tied_to": ""}
	}

func snapshot() -> Dictionary:
	var result: Dictionary = objects.duplicate(true)
	result["__revision"] = revision
	return result

func apply_result(proposal: Variant) -> bool:
	var errors := InteractionProposal.validate_structure(proposal, snapshot(), revision)
	if not errors.is_empty():
		return false
	var accepted: Dictionary = proposal
	# Validate every value before mutating anything: application is atomic.
	for change in accepted["changes"]:
		if not _is_valid_value(change["object_id"], change["property"], change["value"]):
			return false
	for change in accepted["changes"]:
		objects[change["object_id"]][change["property"]] = change["value"]
	if not accepted["changes"].is_empty():
		revision += 1
	history.append({
		"schema_version": accepted["schema_version"],
		"base_revision": accepted["base_revision"],
		"action": accepted["action"],
		"explanation": accepted["explanation"],
		"changes": accepted["changes"].duplicate(true)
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
