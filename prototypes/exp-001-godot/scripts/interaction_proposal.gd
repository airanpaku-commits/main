extends RefCounted
class_name InteractionProposal

# Versioned, strict envelope shared by mock and future AI resolvers.
# This layer validates proposal structure and references; WorldState owns
# property types, ranges, invariants, and the actual state mutation.
const SCHEMA_VERSION := 1
const REQUIRED_FIELDS := ["schema_version", "base_revision", "action", "explanation", "changes"]

static func validate_structure(proposal: Variant, world_snapshot: Dictionary, expected_revision: int) -> Array[String]:
	var errors: Array[String] = []
	if not proposal is Dictionary:
		errors.append("proposal must be a Dictionary")
		return errors
	for field in REQUIRED_FIELDS:
		if not proposal.has(field):
			errors.append("missing required field: " + field)
	for key in proposal.keys():
		if not (key in REQUIRED_FIELDS):
			errors.append("unsupported proposal field: " + str(key))
	if not errors.is_empty():
		return errors
	if typeof(proposal["schema_version"]) != TYPE_INT or proposal["schema_version"] != SCHEMA_VERSION:
		errors.append("unsupported schema_version")
	if typeof(proposal["base_revision"]) != TYPE_INT:
		errors.append("base_revision must be an integer")
	elif proposal["base_revision"] != expected_revision:
		errors.append("proposal is based on a stale world revision")
	if typeof(proposal["action"]) != TYPE_STRING or str(proposal["action"]).strip_edges().is_empty():
		errors.append("action must be a non-empty string")
	if typeof(proposal["explanation"]) != TYPE_STRING:
		errors.append("explanation must be a string")
	if not proposal["changes"] is Array:
		errors.append("changes must be an Array")
		return errors
	var seen: Dictionary = {}
	for index in range(proposal["changes"].size()):
		var change: Variant = proposal["changes"][index]
		if not change is Dictionary:
			errors.append("change %d must be a Dictionary" % index)
			continue
		if change.size() != 3 or not change.has("object_id") or not change.has("property") or not change.has("value"):
			errors.append("change %d must contain exactly object_id, property, and value" % index)
			continue
		if typeof(change["object_id"]) != TYPE_STRING or typeof(change["property"]) != TYPE_STRING:
			errors.append("change %d object_id and property must be strings" % index)
			continue
		var object_id: String = change["object_id"]
		var property_name: String = change["property"]
		if object_id.is_empty() or property_name.is_empty():
			errors.append("change %d has an empty target" % index)
			continue
		if not world_snapshot.has(object_id) or not world_snapshot[object_id] is Dictionary:
			errors.append("change %d references an unknown object" % index)
			continue
		if not world_snapshot[object_id].has(property_name):
			errors.append("change %d references an unknown property" % index)
			continue
		var target := object_id + "." + property_name
		if seen.has(target):
			errors.append("multiple changes target " + target)
		seen[target] = true
	return errors
