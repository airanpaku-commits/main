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


# Candidate-facing API: the resolver receives only a trial snapshot and that
# arm's public context. Arm labels and evaluator answer keys are not arguments.
# This is an interface boundary, not a security sandbox: a Callable closure can
# still capture external state, so adapters must be audited separately.
static func run_blind(baseline: WorldState, resolver: Callable, public_contexts: Dictionary) -> Dictionary:
	var required := ["treatment", "control", "negative_control"]
	for arm in required:
		if not public_contexts.has(arm) or not (public_contexts[arm] is Dictionary):
			return {"valid": false, "error": "missing_public_context:%s" % arm}
	var results: Dictionary = {}
	for arm in required:
		var world: WorldState = baseline.deep_clone()
		var initial_snapshot: Dictionary = world.snapshot()
		var context: Dictionary = public_contexts[arm].duplicate(true)
		if not _is_public_context(context):
			return {"valid": false, "error": "invalid_public_context:%s" % arm}
		var proposal: Variant = resolver.call(initial_snapshot.duplicate(true), context)
		var accepted := world.apply_result(proposal)
		results[arm] = {
			"initial_snapshot": initial_snapshot,
			"proposal": proposal,
			"accepted": accepted,
			"result_snapshot": world.snapshot(),
			"revision": world.revision,
			"history": world.history.duplicate(true)
		}
	return {"valid": true, "arms": results}


# Public context is deliberately allowlisted. This prevents common evaluator
# fields from being forwarded accidentally; it is not a sandbox or proof that
# semantic information cannot be encoded inside observations.
static func _is_public_context(context: Dictionary) -> bool:
	var allowed := ["observations", "available_primitives", "budget"]
	for key in context.keys():
		if not allowed.has(key):
			return false
	if not context.has("observations") or not (context["observations"] is Dictionary):
		return false
	if not context.has("available_primitives") or not (context["available_primitives"] is Array):
		return false
	if context.has("budget") and not (context["budget"] is int):
		return false
	return true
