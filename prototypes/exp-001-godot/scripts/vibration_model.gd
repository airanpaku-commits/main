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
	if not is_finite(input_amplitude):
		errors.append("input amplitude must be finite")
	elif input_amplitude < 0.0:
		errors.append("input amplitude must be non-negative")
	if not is_finite(input_frequency):
		errors.append("input frequency must be finite")
	elif input_frequency <= 0.0:
		errors.append("input frequency must be positive")
	if max_hops < 0:
		errors.append("max_hops must be non-negative")

	for node_id in nodes:
		var node: Dictionary = nodes[node_id]
		if not node.has("mass") or not node.has("stiffness") or not node.has("damping"):
			errors.append("node %s is missing mass, stiffness or damping" % str(node_id))
			continue
		if not is_finite(float(node["mass"])) or not is_finite(float(node["stiffness"])) or not is_finite(float(node["damping"])):
			errors.append("node %s has non-finite physical parameters" % str(node_id))
		elif float(node["mass"]) <= 0.0 or float(node["stiffness"]) <= 0.0 or float(node["damping"]) < 0.0:
			errors.append("node %s has invalid physical parameters" % str(node_id))

	for edge in edges:
		if typeof(edge) != TYPE_DICTIONARY:
			errors.append("edge must be a dictionary")
			continue
		var physical: bool = edge.has("a") and edge.has("b")
		var directed: bool = edge.has("from") and edge.has("to")
		if (not physical and not directed) or not edge.has("coupling"):
			errors.append("edge is missing endpoints or coupling")
			continue
		var endpoint_a := str(edge["a"] if physical else edge["from"])
		var endpoint_b := str(edge["b"] if physical else edge["to"])
		if not nodes.has(endpoint_a) or not nodes.has(endpoint_b):
			errors.append("edge references an unknown node")
		if not is_finite(float(edge["coupling"])):
			errors.append("edge coupling must be finite")
		elif float(edge["coupling"]) < 0.0 or float(edge["coupling"]) > 1.0:
			errors.append("edge coupling must be between zero and one")

	if not errors.is_empty():
		return {"valid": false, "errors": errors, "amplitudes": {}, "paths": {}}

	var adjacency: Dictionary = {}
	for node_id in nodes:
		adjacency[node_id] = []
	for edge in edges:
		if edge.has("a") and edge.has("b"):
			adjacency[str(edge["a"])].append({"target": str(edge["b"]), "coupling": edge["coupling"]})
			adjacency[str(edge["b"])].append({"target": str(edge["a"]), "coupling": edge["coupling"]})
		else:
			adjacency[str(edge["from"])].append({"target": str(edge["to"]), "coupling": edge["coupling"]})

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
			var target_id: String = str(edge["target"])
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
