class_name PortTopologyGraph
extends RefCounted

# Components own their ports and passive internal transfer links.
# Player-created attachments connect exact ports across components.
var components: Dictionary = {}
var attachments: Array[Dictionary] = []
var next_attachment_number: int = 1
var revision: int = 0

const REJECTION_INVALID_TARGET := "invalid_target"
const REJECTION_INCOMPATIBLE := "incompatible"
const REJECTION_CAPACITY := "capacity"
const REJECTION_OCCUPIED := "occupied"

func register_component(component_id: String, definition: Dictionary) -> Dictionary:
	if component_id.is_empty():
		return _reject("component ID is empty")
	if components.has(component_id):
		return _reject("duplicate component ID")
	var raw_ports: Variant = definition.get("ports", {})
	var raw_links: Variant = definition.get("internal_links", [])
	if typeof(raw_ports) != TYPE_DICTIONARY or raw_ports.is_empty():
		return _reject("component must declare ports")
	if typeof(raw_links) != TYPE_ARRAY:
		return _reject("internal links must be an array")
	var ports: Dictionary = {}
	for raw_port_id in raw_ports:
		var port_id := str(raw_port_id)
		var raw_port: Variant = raw_ports[raw_port_id]
		if port_id.is_empty() or ports.has(port_id) or typeof(raw_port) != TYPE_DICTIONARY:
			return _reject("invalid or duplicate port declaration")
		var compatibility := str(raw_port.get("compatibility_class", ""))
		var capacity: Variant = raw_port.get("capacity", null)
		if compatibility.is_empty() or typeof(capacity) != TYPE_INT or int(capacity) < 0:
			return _reject("port requires compatibility class and non-negative integer capacity")
		ports[port_id] = {"compatibility_class": compatibility, "capacity": int(capacity)}
	var internal_links: Array[Dictionary] = []
	var seen_pairs: Dictionary = {}
	for raw_link in raw_links:
		if typeof(raw_link) != TYPE_DICTIONARY:
			return _reject("internal link must be a dictionary")
		var a := str(raw_link.get("a", ""))
		var b := str(raw_link.get("b", ""))
		var coupling: Variant = raw_link.get("coupling", 1.0)
		if not ports.has(a) or not ports.has(b) or a == b:
			return _reject("internal link references invalid ports")
		if typeof(coupling) != TYPE_FLOAT and typeof(coupling) != TYPE_INT:
			return _reject("internal link coupling must be numeric")
		if float(coupling) < 0.0 or float(coupling) > 1.0:
			return _reject("internal link coupling must be between zero and one")
		var pair_key := _pair_key(a, b)
		if seen_pairs.has(pair_key):
			return _reject("duplicate internal link")
		seen_pairs[pair_key] = true
		internal_links.append({"a": a, "b": b, "coupling": float(coupling)})
	components[component_id] = {"ports": ports, "internal_links": internal_links}
	revision += 1
	return {"valid": true, "errors": [], "revision": revision}

func attach_ports(first_component_id: String, first_port_id: String, second_component_id: String, second_port_id: String, coupling: float = 1.0) -> Dictionary:
	if not components.has(first_component_id) or not components.has(second_component_id):
		return _reject("unknown component")
	if first_component_id == second_component_id:
		return _reject("external attachment requires distinct components")
	if coupling < 0.0 or coupling > 1.0:
		return _reject("coupling must be between zero and one")
	var first_ports: Dictionary = components[first_component_id]["ports"]
	var second_ports: Dictionary = components[second_component_id]["ports"]
	if not first_ports.has(first_port_id) or not second_ports.has(second_port_id):
		return _reject("unknown port")
	var first_port: Dictionary = first_ports[first_port_id]
	var second_port: Dictionary = second_ports[second_port_id]
	var first_class := str(first_port["compatibility_class"])
	var second_class := str(second_port["compatibility_class"])
	if first_class != second_class:
		return _reject("incompatible ports", REJECTION_INCOMPATIBLE)
	if _count_attachments(first_component_id, first_port_id) >= int(first_port["capacity"]):
		return _reject("first port capacity exceeded", REJECTION_CAPACITY)
	if _count_attachments(second_component_id, second_port_id) >= int(second_port["capacity"]):
		return _reject("second port capacity exceeded", REJECTION_CAPACITY)
	for attachment in attachments:
		var same_order := str(attachment["a_component"]) == first_component_id and str(attachment["a_port"]) == first_port_id and str(attachment["b_component"]) == second_component_id and str(attachment["b_port"]) == second_port_id
		var reverse_order := str(attachment["a_component"]) == second_component_id and str(attachment["a_port"]) == second_port_id and str(attachment["b_component"]) == first_component_id and str(attachment["b_port"]) == first_port_id
		if same_order or reverse_order:
			return _reject("duplicate physical attachment", REJECTION_OCCUPIED)
	var attachment_id := "attachment-%06d" % next_attachment_number
	var created := {"connection_id": attachment_id, "a_component": first_component_id, "a_port": first_port_id, "b_component": second_component_id, "b_port": second_port_id, "coupling": coupling}
	attachments.append(created)
	next_attachment_number += 1
	revision += 1
	return {"valid": true, "errors": [], "attachment": created.duplicate(true), "revision": revision}


func reattach_attachment(connection_id: String, held_component_id: String, held_port_id: String, target_component_id: String, target_port_id: String) -> Dictionary:
	var attachment_index := -1
	for index in range(attachments.size()):
		if str(attachments[index]["connection_id"]) == connection_id:
			attachment_index = index
			break
	if attachment_index < 0:
		return _reject("unknown connection ID")
	if not components.has(held_component_id) or not components.has(target_component_id):
		return _reject("unknown component")
	if held_component_id == target_component_id:
		return _reject("external attachment requires distinct components")
	var current: Dictionary = attachments[attachment_index]
	var held_is_a := str(current["a_component"]) == held_component_id and str(current["a_port"]) == held_port_id
	var held_is_b := str(current["b_component"]) == held_component_id and str(current["b_port"]) == held_port_id
	if not held_is_a and not held_is_b:
		return _reject("held port is not part of the selected attachment")
	var current_target_component := str(current["b_component"]) if held_is_a else str(current["a_component"])
	var current_target_port := str(current["b_port"]) if held_is_a else str(current["a_port"])
	if target_component_id == current_target_component and target_port_id == current_target_port:
		return {"valid": true, "errors": [], "attachment": current.duplicate(true), "previous_attachment": current.duplicate(true), "revision": revision, "unchanged": true}
	var target_ports: Dictionary = components[target_component_id]["ports"]
	if not target_ports.has(target_port_id):
		return _reject("unknown target port")
	var held_ports: Dictionary = components[held_component_id]["ports"]
	if not held_ports.has(held_port_id):
		return _reject("unknown held port")
	var held_port: Dictionary = held_ports[held_port_id]
	var target_port: Dictionary = target_ports[target_port_id]
	if str(held_port["compatibility_class"]) != str(target_port["compatibility_class"]):
		return _reject("incompatible ports", REJECTION_INCOMPATIBLE)
	var target_count := 0
	for existing in attachments:
		if str(existing["connection_id"]) == connection_id:
			continue
		var first_matches := str(existing["a_component"]) == target_component_id and str(existing["a_port"]) == target_port_id
		var second_matches := str(existing["b_component"]) == target_component_id and str(existing["b_port"]) == target_port_id
		if first_matches or second_matches:
			target_count += 1
	if target_count >= int(target_port["capacity"]):
		return _reject("target port capacity exceeded", REJECTION_CAPACITY)
	for existing in attachments:
		if str(existing["connection_id"]) == connection_id:
			continue
		var candidate_a_component := held_component_id if held_is_a else target_component_id
		var candidate_a_port := held_port_id if held_is_a else target_port_id
		var candidate_b_component := target_component_id if held_is_a else held_component_id
		var candidate_b_port := target_port_id if held_is_a else held_port_id
		var same_order := str(existing["a_component"]) == candidate_a_component and str(existing["a_port"]) == candidate_a_port and str(existing["b_component"]) == candidate_b_component and str(existing["b_port"]) == candidate_b_port
		var reverse_order := str(existing["a_component"]) == candidate_b_component and str(existing["a_port"]) == candidate_b_port and str(existing["b_component"]) == candidate_a_component and str(existing["b_port"]) == candidate_a_port
		if same_order or reverse_order:
			return _reject("duplicate physical attachment", REJECTION_OCCUPIED)
	var moved: Dictionary = current.duplicate(true)
	if held_is_a:
		moved["b_component"] = target_component_id
		moved["b_port"] = target_port_id
	else:
		moved["a_component"] = target_component_id
		moved["a_port"] = target_port_id
	attachments[attachment_index] = moved
	revision += 1
	return {"valid": true, "errors": [], "attachment": moved.duplicate(true), "previous_attachment": current.duplicate(true), "revision": revision}

func detach_attachment(connection_id: String) -> Dictionary:
	for index in range(attachments.size()):
		if str(attachments[index]["connection_id"]) == connection_id:
			var removed: Dictionary = attachments[index].duplicate(true)
			attachments.remove_at(index)
			revision += 1
			return {"valid": true, "errors": [], "attachment": removed, "revision": revision}
	return _reject("unknown connection ID")

func topology_projection() -> Dictionary:
	var port_nodes: Dictionary = {}
	var projected_edges: Array[Dictionary] = []
	for component_id in components:
		var component: Dictionary = components[component_id]
		for port_id in component["ports"]:
			var vertex_id := _vertex_id(str(component_id), str(port_id))
			port_nodes[vertex_id] = {"component_id": str(component_id), "port_id": str(port_id)}
		for index in range(component["internal_links"].size()):
			var link: Dictionary = component["internal_links"][index]
			projected_edges.append({"edge_id": "internal:%s:%d" % [str(component_id), index], "a": _vertex_id(str(component_id), str(link["a"])), "b": _vertex_id(str(component_id), str(link["b"])), "coupling": float(link["coupling"]), "kind": "internal"})
	for attachment in attachments:
		projected_edges.append({"edge_id": str(attachment["connection_id"]), "a": _vertex_id(str(attachment["a_component"]), str(attachment["a_port"])), "b": _vertex_id(str(attachment["b_component"]), str(attachment["b_port"])), "coupling": float(attachment["coupling"]), "kind": "external"})
	return {"nodes": port_nodes, "edges": projected_edges, "revision": revision}

func snapshot() -> Dictionary:
	return {"components": components.duplicate(true), "attachments": attachments.duplicate(true), "revision": revision, "next_attachment_number": next_attachment_number}

func _count_attachments(component_id: String, port_id: String) -> int:
	var count := 0
	for attachment in attachments:
		var first_matches := str(attachment["a_component"]) == component_id and str(attachment["a_port"]) == port_id
		var second_matches := str(attachment["b_component"]) == component_id and str(attachment["b_port"]) == port_id
		if first_matches or second_matches:
			count += 1
	return count

func _vertex_id(component_id: String, port_id: String) -> String:
	return JSON.stringify([component_id, port_id])

func _pair_key(a: String, b: String) -> String:
	var pair := [a, b]
	pair.sort()
	return JSON.stringify(pair)

func _reject(message: String, rejection_category: String = REJECTION_INVALID_TARGET) -> Dictionary:
	return {"valid": false, "errors": [message], "revision": revision, "rejection_category": rejection_category}
