class_name VibrationExperiment
extends RefCounted

const VibrationModel = preload("res://scripts/vibration_model.gd")

# One player action is converted into an inspectable model intervention and
# a qualitative observation trace. This is an experiment adapter, not a scene.
static func perform_strike(
	nodes: Dictionary,
	edges: Array,
	source_id: String,
	amplitude: float,
	frequency: float,
	detection_threshold: float = 0.01
) -> Dictionary:
	if detection_threshold < 0.0:
		return {"valid": false, "errors": ["detection threshold must be non-negative"], "trace": [], "observations": []}
	var result: Dictionary = VibrationModel.propagate(nodes, edges, source_id, amplitude, frequency)
	if not bool(result.get("valid", false)):
		return {"valid": false, "errors": result.get("errors", []), "trace": [], "observations": []}

	var node_ids: Array = result["amplitudes"].keys()
	node_ids.sort()
	var observations: Array[Dictionary] = []
	for node_id in node_ids:
		var received := float(result["amplitudes"][node_id])
		var detected := received >= detection_threshold
		var intensity := "none"
		if detected:
			intensity = "low"
			if received >= detection_threshold * 4.0:
				intensity = "strong"
			elif received >= detection_threshold * 2.0:
				intensity = "medium"
		observations.append({
			"node_id": str(node_id),
			"detected": detected,
			"intensity": intensity
		})

	var action := {
		"type": "strike",
		"source_id": source_id,
		"amplitude": amplitude,
		"frequency": frequency
	}
	var trace := [{
		"sequence": 0,
		"kind": "action",
		"action": action
	}, {
		"sequence": 1,
		"kind": "observation",
		"observations": observations
	}]
	return {
		"valid": true,
		"errors": [],
		"action": action,
		"observations": observations,
		"trace": trace,
		"model_result": result
	}
