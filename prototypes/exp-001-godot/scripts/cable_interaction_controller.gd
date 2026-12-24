class_name CableInteractionController
extends RefCounted

# Input adapter only: PortTopologyGraph remains authoritative for topology rules.
var graph: PortTopologyGraph
var held_component_id := ""
var held_port_id := ""

const RESOLUTION_ACCEPTED := "accepted"
const RESOLUTION_REJECTED := "rejected"
const RESOLUTION_CANCELLED := "cancelled"
const REJECTION_NONE := "none"
const REJECTION_CANCELLED := "cancelled"
const REJECTION_INVALID_TARGET := "invalid_target"

func _init(topology: PortTopologyGraph) -> void:
	graph = topology

func begin_hold(component_id: String, port_id: String) -> Dictionary:
	if graph == null:
		return _reject("topology graph is unavailable")
	if held_component_id != "":
		return _reject("another endpoint is already held")
	if not graph.components.has(component_id):
		return _reject("unknown component")
	var ports: Dictionary = graph.components[component_id].get("ports", {})
	if not ports.has(port_id):
		return _reject("unknown port")
	held_component_id = component_id
	held_port_id = port_id
	return {"valid": true, "errors": [], "component_id": held_component_id, "port_id": held_port_id, "revision": graph.revision}

func release_on(target_component_id: String, target_port_id: String, coupling: float = 1.0) -> Dictionary:
	if graph == null or held_component_id == "":
		return _reject("no endpoint is held")
	var source_component := held_component_id
	var source_port := held_port_id
	# Always leave the transient hold state after a release attempt.
	held_component_id = ""
	held_port_id = ""
	return _normalize_resolution(graph.attach_ports(source_component, source_port, target_component_id, target_port_id, coupling))

func reattach_on(connection_id: String, target_component_id: String, target_port_id: String) -> Dictionary:
	if graph == null or held_component_id == "":
		return _reject("no endpoint is held")
	var source_component := held_component_id
	var source_port := held_port_id
	held_component_id = ""
	held_port_id = ""
	return _normalize_resolution(graph.reattach_attachment(connection_id, source_component, source_port, target_component_id, target_port_id))

func cancel_hold() -> Dictionary:
	if held_component_id == "":
		return _reject("no endpoint is held")
	held_component_id = ""
	held_port_id = ""
	return _normalize_resolution({"valid": true, "errors": [], "revision": graph.revision}, true)

func detach(connection_id: String) -> Dictionary:
	if graph == null:
		return _reject("topology graph is unavailable")
	return _normalize_resolution(graph.detach_attachment(connection_id))

func snapshot() -> Dictionary:
	return {
		"held_component_id": held_component_id,
		"held_port_id": held_port_id,
		"topology": graph.snapshot() if graph != null else {}
	}

func _normalize_resolution(result: Dictionary, cancelled: bool = false) -> Dictionary:
	var normalized: Dictionary = result.duplicate(true)
	if cancelled:
		normalized["resolution_outcome"] = RESOLUTION_CANCELLED
		normalized["rejection_category"] = REJECTION_CANCELLED
	elif normalized.get("valid", false):
		normalized["resolution_outcome"] = RESOLUTION_ACCEPTED
		normalized["rejection_category"] = REJECTION_NONE
	else:
		normalized["resolution_outcome"] = RESOLUTION_REJECTED
		normalized["rejection_category"] = str(normalized.get("rejection_category", REJECTION_INVALID_TARGET))
	return normalized

func _reject(message: String) -> Dictionary:
	return {
		"valid": false,
		"errors": [message],
		"revision": graph.revision if graph != null else -1,
		"resolution_outcome": RESOLUTION_REJECTED,
		"rejection_category": REJECTION_INVALID_TARGET
	}
