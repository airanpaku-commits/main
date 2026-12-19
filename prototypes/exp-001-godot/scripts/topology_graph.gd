class_name TopologyGraph
extends RefCounted

# One physical attachment is one undirected edge with one stable identity.
var nodes: Dictionary = {}
var edges: Array[Dictionary] = []
var next_edge_number: int = 1
var revision: int = 0
const DEFAULT_COUPLING: float = 1.0
const MAX_CONNECTIONS_PER_NODE: int = 2

func _init(node_definitions: Dictionary = {}) -> void:
	for node_id in node_definitions:
		var definition: Dictionary = node_definitions[node_id].duplicate(true)
		nodes[str(node_id)] = {"port_type": str(definition.get("port_type", ""))}

func connect_nodes(first_node_id: String, second_node_id: String, coupling: float = DEFAULT_COUPLING) -> Dictionary:
	if not nodes.has(first_node_id) or not nodes.has(second_node_id):
		return _reject("unknown node")
	if first_node_id == second_node_id:
		return _reject("self connection is not allowed")
	if coupling < 0.0 or coupling > 1.0:
		return _reject("coupling must be between zero and one")
	var first_type := str(nodes[first_node_id]["port_type"])
	var second_type := str(nodes[second_node_id]["port_type"])
	if first_type.is_empty() or second_type.is_empty():
		return _reject("node port type is missing")
	if first_type != second_type:
		return _reject("incompatible ports")
	for edge in edges:
		if (str(edge["a"]) == first_node_id and str(edge["b"]) == second_node_id) or (str(edge["a"]) == second_node_id and str(edge["b"]) == first_node_id):
			return _reject("duplicate physical connection")
	if _count_connections(first_node_id) >= MAX_CONNECTIONS_PER_NODE or _count_connections(second_node_id) >= MAX_CONNECTIONS_PER_NODE:
		return _reject("endpoint connection capacity exceeded")
	var edge_id := "edge-%06d" % next_edge_number
	var edge := {"edge_id": edge_id, "a": first_node_id, "b": second_node_id, "coupling": coupling}
	edges.append(edge)
	next_edge_number += 1
	revision += 1
	return {"valid": true, "errors": [], "edge": edge.duplicate(true), "revision": revision}

func disconnect_edge(edge_id: String) -> Dictionary:
	for index in range(edges.size()):
		if str(edges[index]["edge_id"]) == edge_id:
			var removed: Dictionary = edges[index].duplicate(true)
			edges.remove_at(index)
			revision += 1
			return {"valid": true, "errors": [], "edge": removed, "revision": revision}
	return _reject("unknown edge")

func snapshot() -> Dictionary:
	return {"nodes": nodes.duplicate(true), "edges": edges.duplicate(true), "revision": revision}

func _count_connections(node_id: String) -> int:
	var count := 0
	for edge in edges:
		if str(edge["a"]) == node_id or str(edge["b"]) == node_id:
			count += 1
	return count

func _reject(message: String) -> Dictionary:
	return {"valid": false, "errors": [message], "revision": revision}
