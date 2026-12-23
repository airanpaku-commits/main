class_name ParticipantProjectionFingerprint
extends RefCounted

const VERSION := "participant-projection-v1"

# Hash only the participant-facing projection. Evaluator topology, physics
# coefficients and fixture metadata must never be accepted as inputs here.
static func build(projection: Dictionary) -> Dictionary:
	if not projection.get("valid", false):
		return {"valid": false, "errors": ["participant projection is invalid"]}
	var nodes: Variant = projection.get("nodes", null)
	var edges: Variant = projection.get("edges", null)
	var revision: Variant = projection.get("revision", null)
	if typeof(nodes) != TYPE_DICTIONARY or typeof(edges) != TYPE_ARRAY:
		return {"valid": false, "errors": ["participant projection collections are invalid"]}
	if typeof(revision) != TYPE_INT or int(revision) < 0:
		return {"valid": false, "errors": ["participant projection revision is invalid"]}

	var canonical_nodes: Array = []
	var node_ids: Array = nodes.keys()
	node_ids.sort()
	for node_id in node_ids:
		var node: Variant = nodes[node_id]
		if typeof(node) != TYPE_DICTIONARY or typeof(node.get("position", null)) != TYPE_VECTOR2:
			return {"valid": false, "errors": ["participant node is invalid"]}
		var position: Vector2 = node["position"]
		canonical_nodes.append([
			str(node_id), str(node.get("object_id", "")),
			str(node.get("port_id", "")), str(node.get("label", "")),
			position.x, position.y
		])

	var canonical_edges: Array = []
	for edge in edges:
		if typeof(edge) != TYPE_DICTIONARY:
			return {"valid": false, "errors": ["participant edge is invalid"]}
		var endpoint_a := str(edge.get("a", ""))
		var endpoint_b := str(edge.get("b", ""))
		# Participant topology edges are undirected; endpoint order is not semantic.
		if endpoint_b < endpoint_a:
			var swap := endpoint_a
			endpoint_a = endpoint_b
			endpoint_b = swap
		canonical_edges.append([
			endpoint_a, endpoint_b, str(edge.get("kind", ""))
		])
	canonical_edges.sort_custom(func(a: Array, b: Array) -> bool:
		return JSON.stringify(a) < JSON.stringify(b)
	)

	var canonical := JSON.stringify({
		"version": VERSION,
		"revision": int(revision),
		"nodes": canonical_nodes,
		"edges": canonical_edges
	})
	var hasher := HashingContext.new()
	var started := hasher.start(HashingContext.HASH_SHA256)
	if started != OK:
		return {"valid": false, "errors": ["SHA-256 initialization failed"]}
	hasher.update(canonical.to_utf8_buffer())
	return {
		"valid": true,
		"version": VERSION,
		"fingerprint": VERSION + ":" + hasher.finish().hex_encode()
	}
