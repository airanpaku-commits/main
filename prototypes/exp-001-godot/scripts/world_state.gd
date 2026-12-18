class_name WorldState
extends RefCounted

const InteractionProposal = preload("res://scripts/interaction_proposal.gd")

var objects: Dictionary = {}
var history: Array[Dictionary] = []
var revision: int = 0
# Validation rules are data, separate from proposal application logic.
# Only explicitly registered mutable properties can be changed by proposals.
var property_specs: Dictionary = {}

func _init() -> void:
	objects = {
		"water": {"name": "水", "properties": ["liquid", "conductive"], "wet": false, "amount": 3},
		"metal_plate": {"name": "金属板", "properties": ["solid", "conductive"], "wet": false, "connected": false},
		"battery": {"name": "電池", "properties": ["power_source"], "charge": 2},
		"wood": {"name": "木材", "properties": ["solid", "flammable"], "wet": false},
		"rope": {"name": "ロープ", "properties": ["flexible", "tensile"], "tied_to": ""}
	}
	property_specs = {
		"metal_plate": {
			"wet": {"type": TYPE_BOOL},
			"connected": {"type": TYPE_BOOL}
		},
		"wood": {"wet": {"type": TYPE_BOOL}},
		"water": {"amount": {"type": TYPE_INT, "min": 0, "max": 3}},
		"battery": {"charge": {"type": TYPE_INT, "min": 0, "max": 2}},
		"rope": {"tied_to": {"type": TYPE_STRING, "allowed_values": ["", "water", "metal_plate", "battery", "wood", "rope"]}}
	}

func register_property(object_id: String, property_name: String, spec: Dictionary, initial_value: Variant) -> bool:
	if not objects.has(object_id) or property_name.is_empty():
		return false
	if objects[object_id].has(property_name) or not _is_valid_spec(spec, initial_value):
		return false
	if not property_specs.has(object_id):
		property_specs[object_id] = {}
	property_specs[object_id][property_name] = spec.duplicate(true)
	objects[object_id][property_name] = initial_value
	# Schema changes invalidate proposals created against the previous world shape.
	var previous_revision := revision
	revision += 1
	history.append({
		"schema_version": InteractionProposal.SCHEMA_VERSION,
		"base_revision": previous_revision,
		"action": "register_property:%s.%s" % [object_id, property_name],
		"explanation": "A mutable property specification was registered.",
		"changes": [{
			"object_id": object_id,
			"property": property_name,
			"value": initial_value
		}]
	})
	return true

func _is_valid_spec(spec: Dictionary, value: Variant) -> bool:
	if not spec.has("type") or typeof(spec["type"]) != TYPE_INT or typeof(value) != spec["type"]:
		return false
	if spec.has("min") and (typeof(spec["min"]) != TYPE_INT or typeof(value) != TYPE_INT):
		return false
	if spec.has("max") and (typeof(spec["max"]) != TYPE_INT or typeof(value) != TYPE_INT):
		return false
	if spec.has("min") and spec.has("max") and spec["min"] > spec["max"]:
		return false
	if spec.has("min") and value < spec["min"]:
		return false
	if spec.has("max") and value > spec["max"]:
		return false
	if spec.has("allowed_values"):
		if typeof(spec["allowed_values"]) != TYPE_ARRAY:
			return false
		for allowed_value in spec["allowed_values"]:
			if typeof(allowed_value) != spec["type"]:
				return false
		if not (value in spec["allowed_values"]):
			return false
	return true

# Creates an isolated trial world while preserving the complete causal baseline.
# The constructor is intentionally reused only for class initialization; all world
# data is then replaced from this instance, including dynamic schema and history.
func deep_clone() -> WorldState:
	var cloned := WorldState.new()
	cloned.objects = _deep_copy_value(objects)
	cloned.property_specs = _deep_copy_value(property_specs)
	cloned.history.clear()
	for entry in history:
		var copied_entry: Dictionary = _deep_copy_value(entry)
		cloned.history.append(copied_entry)
	cloned.revision = revision
	return cloned

# Explicit recursion avoids relying on container-specific duplicate semantics
# for nested values stored inside typed Array[Dictionary] history.
func _deep_copy_value(value: Variant) -> Variant:
	if value is Dictionary:
		var copied: Dictionary = {}
		for key in value:
			copied[key] = _deep_copy_value(value[key])
		return copied
	if value is Array:
		var copied: Array = []
		for item in value:
			copied.append(_deep_copy_value(item))
		return copied
	return value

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
	if not property_specs.has(object_id) or not property_specs[object_id].has(property_name):
		return false
	return _is_valid_spec(property_specs[object_id][property_name], value)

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
