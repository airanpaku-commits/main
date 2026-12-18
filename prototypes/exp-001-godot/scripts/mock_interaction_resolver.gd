class_name MockInteractionResolver
extends InteractionResolver

# Deterministic local examples. This is deliberately NOT an AI implementation.
# It provides a runnable harness while the AI adapter and evaluation protocol are built.
func resolve(action: String, world: Dictionary) -> Dictionary:
	var text := action.to_lower()
	var base_revision := int(world.get("__revision", 0))
	if ("水" in text or "water" in text) and ("金属" in text or "metal" in text):
		var water: Dictionary = world.get("water", {})
		var amount := int(water.get("amount", 0))
		if amount <= 0:
			return _result(action, "水が残っていないため、金属板を濡らせなかった。", [], base_revision)
		return _result(action, "水が金属板にかかり、金属板が濡れた。水を1消費した。", [
			{"object_id": "water", "property": "amount", "value": amount - 1},
			{"object_id": "metal_plate", "property": "wet", "value": true}
		], base_revision)
	if ("電池" in text or "battery" in text) and ("金属" in text or "metal" in text):
		var plate: Dictionary = world.get("metal_plate", {})
		if bool(plate.get("wet", false)):
			return _result(action, "濡れた金属板に電池を接続した。短絡の危険があるため、電池の残量を1消費した。", [
				{"object_id": "battery", "property": "charge", "value": maxi(0, int(world["battery"]["charge"]) - 1)},
				{"object_id": "metal_plate", "property": "connected", "value": true}
			], base_revision)
		return _result(action, "金属板に電池を接続した。", [
			{"object_id": "metal_plate", "property": "connected", "value": true}
		], base_revision)
	if ("ロープ" in text or "rope" in text) and ("木材" in text or "wood" in text):
		return _result(action, "ロープを木材に結びつけた。", [
			{"object_id": "rope", "property": "tied_to", "value": "wood"}
		], base_revision)
	return _result(action, "この操作はローカルのデモルールでは解釈できなかった。AI解釈はまだ接続されていない。", [], base_revision)

func _result(action: String, explanation: String, changes: Array, base_revision: int) -> Dictionary:
	return {
		"schema_version": InteractionProposal.SCHEMA_VERSION,
		"base_revision": base_revision,
		"action": action,
		"explanation": explanation,
		"changes": changes
	}
