class_name MatchedTrialRunner
extends RefCounted

# Runs independent trial arms from one frozen WorldState baseline.
# Callbacks receive only their cloned world. They must not receive hidden
# expected outcomes or labels; labels remain in the returned evaluator record.
static func run(baseline: WorldState, interventions: Dictionary) -> Dictionary:
	var required := ["treatment", "control", "negative_control"]
	for arm in required:
		if not interventions.has(arm) or not (interventions[arm] is Callable):
			return {"valid": false, "error": "missing_callable:%s" % arm}

	var arms: Dictionary = {}
	for arm in required:
		var world: WorldState = baseline.deep_clone()
		var initial_snapshot: Dictionary = world.snapshot()
		var initial_schema: Dictionary = world.property_specs.duplicate(true)
		var initial_revision: int = world.revision
		var initial_history: Array = world.history.duplicate(true)
		var outcome: Variant = interventions[arm].call(world)
		arms[arm] = {
			"world": world,
			"initial_snapshot": initial_snapshot,
			"initial_schema": initial_schema,
			"initial_revision": initial_revision,
			"initial_history": initial_history,
			"outcome": outcome
		}
	return {"valid": true, "arms": arms}
