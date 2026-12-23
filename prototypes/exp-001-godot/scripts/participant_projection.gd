class_name ParticipantProjection
extends RefCounted

# Participant-facing DTO. Only neutral identity, visible label/geometry and
# renderable edge kind cross this boundary; model coefficients and fixture
# metadata are deliberately omitted.
const ALLOWED_OBJECT_IDS := ["object_01", "object_02", "object_03", "object_04", "object_05"]
const ALLOWED_PORT_IDS := ["contact", "port_01", "port_02", "port_03"]
const EDGE_KINDS := ["internal", "external"]

static func build(topology: Dictionary, positions: Dictionary, labels: Dictionary) -> Dictionary:
	var raw_nodes: Variant = topology.get("nodes", {})
	var raw_edges: Variant = topology.get("edges", [])
	var raw_revision: Variant = topology.get("revision", null)
	if typeof(raw_nodes) != TYPE_DICTIONARY or typeof(raw_edges) != TYPE_ARRAY:
		return _reject("topology nodes and edges have invalid types")
	if typeof(raw_revision) != TYPE_INT or int(raw_revision) < 0:
		return _reject("topology revision must be a non-negative integer")

	var participant_nodes: Dictionary = {}
	for raw_vertex_id in raw_nodes:
		var vertex_id := str(raw_vertex_id)
		var raw_node: Variant = raw_nodes[raw_vertex_id]
		if typeof(raw_node) != TYPE_DICTIONARY:
			return _reject("topology node must be a dictionary")
		var object_id := str(raw_node.get("component_id", ""))
		var port_id := str(raw_node.get("port_id", ""))
		if not ALLOWED_OBJECT_IDS.has(object_id) or not ALLOWED_PORT_IDS.has(port_id):
			return _reject("node identity is outside the participant vocabulary")
		if vertex_id != JSON.stringify([object_id, port_id]):
			return _reject("node key does not match its neutral identity")
		var position: Variant = positions.get(vertex_id, null)
		var label: Variant = labels.get(object_id, null)
		if typeof(position) != TYPE_VECTOR2 or typeof(label) != TYPE_STRING or str(label).strip_edges().is_empty():
			return _reject("participant-visible geometry and label are required")
		participant_nodes[vertex_id] = {
			"object_id": object_id,
			"port_id": port_id,
			"label": str(label),
			"position": position
		}

	var participant_edges: Array[Dictionary] = []
	for raw_edge in raw_edges:
		if typeof(raw_edge) != TYPE_DICTIONARY:
			return _reject("topology edge must be a dictionary")
		var a := str(raw_edge.get("a", ""))
		var b := str(raw_edge.get("b", ""))
		var kind := str(raw_edge.get("kind", ""))
		if not participant_nodes.has(a) or not participant_nodes.has(b) or not EDGE_KINDS.has(kind):
			return _reject("edge endpoints or kind are invalid")
		participant_edges.append({"a": a, "b": b, "kind": kind})

	return {
		"valid": true,
		"errors": [],
		"nodes": participant_nodes,
		"edges": participant_edges,
		"revision": int(raw_revision)
	}

static func _reject(message: String) -> Dictionary:
	return {"valid": false, "errors": [message]}
