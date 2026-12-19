class_name VibrationModel
extends RefCounted

# A deliberately small, deterministic signal-propagation model.
# This is NOT a physically complete wave solver. It is an inspectable
# causal substrate for testing observation, intervention and transfer.

const EPSILON := 0.000001

static func propagate(
	nodes: Dictionary,
	edges: Array,
	source_id: String,
	input_amplitude: float,
	input_frequency: float,
	max_hops: int = 8
) -> Dictionary:
	var errors: Array[String] = []
	if not nodes.has(source_id):
		errors.append("unknown source node")
	if input_amplitude < 0.0:
		errors.append("input amplitude must be non-negative")
	if input_frequency <= 0.0:
		errors.append("input frequency must be positive")
	if max_hops < 0:
		errors.append("max_hops must be non-negative")

	for node_id in nodes:
		var node: Dictionary = nodes[node_id]
		if not node.has("mass") or not node.has("stiffness") or not node.has("damping"):
			errors.append("node %s is missing mass, stiffness or damping" % str(node_id))
			continue
		if float(node["mass"]) <= 0.0 or float(node["stiffness"]) <= 0.0 or float(node["damping"]) < 0.0:
			errors.append("node %s has invalid physical parameters" % str(node_id))

	for edge in edges:
		if typeof(edge) != TYPE_DICTIONARY:
			errors.append("edge must be a dictionary")
			continue
		if not edge.has("from") or not edge.has("to") or not edge.has("coupling"):
			errors.append("edge is missing from, to or coupling")
			continue
		if not nodes.has(str(edge["from"])) or not nodes.has(str(edge["to"])):
			errors.append("edge references an unknown node")
		if float(edge["coupling"]) < 0.0 or float(edge["coupling"]) > 1.0:
			errors.append("edge coupling must be between zero and one")

	if not errors.is_empty():
		return {"valid": false, "errors": errors, "amplitudes": {}, "paths": {}}

	var adjacency: Dictionary = {}
	for node_id in nodes:
		adjacency[node_id] = []
	for edge in edges:
		adjacency[str(edge["from"])].append(edge)

	var amplitudes: Dictionary = {source_id: input_amplitude}
	var paths: Dictionary = {source_id: [source_id]}
	var queue: Array[Dictionary] = [{
		"node_id": source_id,
		"amplitude": input_amplitude,
		"hops": 0
	}]
	var cursor := 0

	while cursor < queue.size():
		var current: Dictionary = queue[cursor]
		cursor += 1
		if int(current["hops"]) >= max_hops:
			continue
		var current_id: String = current["node_id"]
		for edge in adjacency[current_id]:
			var target_id: String = str(edge["to"])
			var gain := float(edge["coupling"]) * _frequency_response(nodes[target_id], input_frequency)
			var candidate := float(current["amplitude"]) * gain
			if candidate <= EPSILON:
				continue
			if amplitudes.has(target_id) and candidate <= float(amplitudes[target_id]) + EPSILON:
				continue
			amplitudes[target_id] = candidate
			var path: Array = paths[current_id].duplicate()
			path.append(target_id)
			paths[target_id] = path
			queue.append({
				"node_id": target_id,
				"amplitude": candidate,
				"hops": int(current["hops"]) + 1
			})

	return {
		"valid": true,
		"errors": [],
		"amplitudes": amplitudes,
		"paths": paths
	}

static func natural_frequency(node: Dictionary) -> float:
	return sqrt(float(node["stiffness"]) / float(node["mass"])) / (2.0 * PI)

static func _frequency_response(node: Dictionary, frequency: float) -> float:
	var node_frequency: float = natural_frequency(node)
	var relative_detuning: float = abs(frequency - node_frequency) / maxf(node_frequency, EPSILON)
	var damping := float(node["damping"])
	return 1.0 / (1.0 + damping + 4.0 * relative_detuning * relative_detuning)
