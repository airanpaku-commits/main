class_name PortVibrationAdapter
extends RefCounted

# Converts the port graph's topology-only projection into the explicit node/edge
# schema consumed by VibrationModel. Physical parameters are supplied separately:
# topology identity must not silently invent mass, stiffness, or damping.

static func build(projection: Dictionary, physical_nodes: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var projected_nodes: Variant = projection.get("nodes", null)
	var projected_edges: Variant = projection.get("edges", null)
	if typeof(projected_nodes) != TYPE_DICTIONARY:
		errors.append("projection nodes must be a dictionary")
	if typeof(projected_edges) != TYPE_ARRAY:
		errors.append("projection edges must be an array")
	if not errors.is_empty():
		return _invalid(errors)
	if physical_nodes.size() != projected_nodes.size():
		errors.append("physical node records must match every projected port exactly")
	var nodes: Dictionary = {}
	for vertex_id in projected_nodes:
		var key := str(vertex_id)
		if not physical_nodes.has(key):
			errors.append("missing physical node record for %s" % key)
			continue
		var record: Variant = physical_nodes[key]
		if typeof(record) != TYPE_DICTIONARY:
			errors.append("physical node record must be a dictionary")
			continue
		for field in ["mass", "stiffness", "damping"]:
			if not record.has(field) or (typeof(record[field]) != TYPE_FLOAT and typeof(record[field]) != TYPE_INT):
				errors.append("physical node record requires numeric %s" % field)
		if not record.has("mass") or not record.has("stiffness") or not record.has("damping"):
			continue
		if not is_finite(float(record["mass"])) or not is_finite(float(record["stiffness"])) or not is_finite(float(record["damping"])):
			errors.append("physical node parameters must be finite")
			continue
		if float(record["mass"]) <= 0.0 or float(record["stiffness"]) <= 0.0 or float(record["damping"]) < 0.0:
			errors.append("physical node parameters are outside their valid ranges")
		nodes[key] = {
			"mass": float(record["mass"]),
			"stiffness": float(record["stiffness"]),
			"damping": float(record["damping"])
		}
	for key in physical_nodes:
		if not projected_nodes.has(str(key)):
			errors.append("physical node record references an unknown projected port")
	var edges: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	for raw_edge in projected_edges:
		if typeof(raw_edge) != TYPE_DICTIONARY:
			errors.append("projected edge must be a dictionary")
			continue
		var a := str(raw_edge.get("a", ""))
		var b := str(raw_edge.get("b", ""))
		var edge_id := str(raw_edge.get("edge_id", ""))
		var coupling: Variant = raw_edge.get("coupling", null)
		if a.is_empty() or b.is_empty() or not projected_nodes.has(a) or not projected_nodes.has(b):
			errors.append("projected edge references an unknown port")
		if edge_id.is_empty() or seen_ids.has(edge_id):
			errors.append("projected edge IDs must be non-empty and unique")
		if typeof(coupling) != TYPE_FLOAT and typeof(coupling) != TYPE_INT:
			errors.append("projected edge coupling must be numeric")
		elif not is_finite(float(coupling)):
			errors.append("projected edge coupling must be finite")
		elif float(coupling) < 0.0 or float(coupling) > 1.0:
			errors.append("projected edge coupling must be between zero and one")
		seen_ids[edge_id] = true
		edges.append({
			"edge_id": edge_id,
			"a": a,
			"b": b,
			"coupling": float(coupling) if typeof(coupling) == TYPE_FLOAT or typeof(coupling) == TYPE_INT else 0.0,
			"kind": str(raw_edge.get("kind", ""))
		})
	if not errors.is_empty():
		return _invalid(errors)
	return {
		"valid": true,
		"errors": [],
		"nodes": nodes,
		"edges": edges,
		"revision": int(projection.get("revision", 0))
	}

static func _invalid(errors: Array[String]) -> Dictionary:
	return {"valid": false, "errors": errors, "nodes": {}, "edges": []}
