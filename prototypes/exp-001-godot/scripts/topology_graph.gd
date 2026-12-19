class_name TopologyGraph
extends RefCounted

# Generic directed topology. It knows only port compatibility and capacities;
# it never inspects goals or vibration outcomes.

var nodes: Dictionary = {}
var edges: Array[Dictionary] = []
var next_edge_number: int = 1
var revision: int = 0
const DEFAULT_COUPLING: float = 1.0
const MAX_INCOMING_CONNECTIONS: int = 2
const MAX_OUTGOING_CONNECTIONS: int = 2

func _init(node_definitions: Dictionary = {}) -> void:
	for node_id in node_definitions:
		var definition: Dictionary = node_definitions[node_id].duplicate(true)
		nodes[str(node_id)] = {
			"port_type": str(definition.get("port_type", "")),
		}

func connect_nodes(source_node_id: String, target_node_id: String) -> Dictionary:
	if not nodes.has(source_node_id) or not nodes.has(target_node_id):
		return _reject("unknown node")
	if source_node_id == target_node_id:
		return _reject("self connection is not allowed")
	if str(nodes[source_node_id]["port_type"]).is_empty() or str(nodes[target_node_id]["port_type"]).is_empty():
		return _reject("node port type is missing")
	if str(nodes[source_node_id]["port_type"]) != str(nodes[target_node_id]["port_type"]):
		return _reject("incompatible ports")
	for edge in edges:
		if str(edge["from"]) == source_node_id and str(edge["to"]) == target_node_id:
			return _reject("duplicate directed edge")
	if _count_edges(source_node_id, "from") >= MAX_OUTGOING_CONNECTIONS:
		return _reject("source outgoing capacity exceeded")
	if _count_edges(target_node_id, "to") >= MAX_INCOMING_CONNECTIONS:
		return _reject("target incoming capacity exceeded")

	var edge_id := "edge-%06d" % next_edge_number
	var edge := {"edge_id": edge_id, "from": source_node_id, "to": target_node_id, "coupling": DEFAULT_COUPLING}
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

func _count_edges(node_id: String, endpoint_key: String) -> int:
	var count := 0
	for edge in edges:
		if str(edge[endpoint_key]) == node_id:
			count += 1
	return count

func _reject(message: String) -> Dictionary:
	return {"valid": false, "errors": [message], "revision": revision}
