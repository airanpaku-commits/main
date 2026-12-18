class_name InteractionResolver
extends RefCounted

# Contract: return a result dictionary with:
# { "action": String, "explanation": String,
#   "changes": [{"object_id": String, "property": String, "value": Variant}] }
# A future AI resolver must return proposals only; WorldState validates and applies them.

func resolve(_action: String, _world: Dictionary) -> Dictionary:
	return {
		"action": "",
		"explanation": "Resolver is not implemented.",
		"changes": []
	}
