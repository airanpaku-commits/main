class_name HeldOutTransferFixture
extends RefCounted

const PortTopologyGraph = preload("res://scripts/port_topology_graph.gd")

const SOURCE := "source_block"
const JUNCTION := "junction"
const DECOY := "decoy_resonator"
const CABLE := "transfer_cable"
const TARGET := "suspended_plate"

# Topology B is data-defined. The junction has three contacts, but only the
# source and transfer contacts have an authored internal path. The decoy is
# physically attached yet intentionally isolated from that path.
static func build() -> Dictionary:
	var graph = PortTopologyGraph.new()
	var vibration_port := {"compatibility_class": "vibration", "capacity": 1}
	var definitions := {
		SOURCE: {"ports": {"contact": vibration_port.duplicate(true)}},
		JUNCTION: {
			"ports": {
				"source_contact": vibration_port.duplicate(true),
				"transfer_contact": vibration_port.duplicate(true),
				"decoy_contact": {"compatibility_class": "vibration", "capacity": 2}
			},
			"internal_links": [
				{"a": "source_contact", "b": "transfer_contact", "coupling": 0.8}
			]
		},
		DECOY: {"ports": {"contact": vibration_port.duplicate(true)}},
		CABLE: {
			"ports": {
				"end_a": vibration_port.duplicate(true),
				"end_b": vibration_port.duplicate(true)
			},
			"internal_links": [
				{"a": "end_a", "b": "end_b", "coupling": 0.8}
			]
		},
		TARGET: {"ports": {"contact": vibration_port.duplicate(true)}}
	}
	for component_id in definitions:
		var registered: Dictionary = graph.register_component(str(component_id), definitions[component_id])
		if not registered.get("valid", false):
			return {"valid": false, "errors": registered.get("errors", []), "graph": graph}
	var initial_attachments := [
		[SOURCE, "contact", JUNCTION, "source_contact"],
		[DECOY, "contact", JUNCTION, "decoy_contact"],
		[CABLE, "end_a", JUNCTION, "transfer_contact"]
	]
	for item in initial_attachments:
		var attached: Dictionary = graph.attach_ports(str(item[0]), str(item[1]), str(item[2]), str(item[3]), 0.8)
		if not attached.get("valid", false):
			return {"valid": false, "errors": attached.get("errors", []), "graph": graph}
	var projection: Dictionary = graph.topology_projection()
	var physical_nodes: Dictionary = {}
	for vertex_id in projection.get("nodes", {}):
		physical_nodes[str(vertex_id)] = {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
	return {
		"valid": true,
		"errors": [],
		"graph": graph,
		"physical_nodes": physical_nodes,
		"source_vertex": JSON.stringify([SOURCE, "contact"]),
		"free_cable_component": CABLE,
		"free_cable_port": "end_b",
		"target_component": TARGET,
		"target_port": "contact",
		"decoy_vertex": JSON.stringify([DECOY, "contact"])
	}


# Build an independent participant graph. Do not reuse evaluator component IDs,
# evaluator graph objects, or evaluator role metadata from build().
static func build_participant_definition() -> Dictionary:
	var graph = PortTopologyGraph.new()
	var vibration_port := {"compatibility_class": "vibration", "capacity": 1}
	var definitions := {
		"object_01": {"ports": {"contact": vibration_port.duplicate(true)}},
		"object_02": {
			"ports": {
				"port_01": vibration_port.duplicate(true),
				"port_02": vibration_port.duplicate(true),
				"port_03": {"compatibility_class": "vibration", "capacity": 2}
			},
			"internal_links": [
				{"a": "port_01", "b": "port_02", "coupling": 0.8}
			]
		},
		"object_03": {"ports": {"contact": vibration_port.duplicate(true)}},
		"object_04": {
			"ports": {
				"port_01": vibration_port.duplicate(true),
				"port_02": vibration_port.duplicate(true)
			},
			"internal_links": [
				{"a": "port_01", "b": "port_02", "coupling": 0.8}
			]
		},
		"object_05": {"ports": {"contact": vibration_port.duplicate(true)}}
	}
	for component_id in definitions:
		var registered: Dictionary = graph.register_component(str(component_id), definitions[component_id])
		if not registered.get("valid", false):
			return {"valid": false, "errors": registered.get("errors", [])}
	var initial_attachments := [
		["object_01", "contact", "object_02", "port_01"],
		["object_03", "contact", "object_02", "port_03"],
		["object_04", "port_01", "object_02", "port_02"]
	]
	for item in initial_attachments:
		var attached: Dictionary = graph.attach_ports(str(item[0]), str(item[1]), str(item[2]), str(item[3]), 0.8)
		if not attached.get("valid", false):
			return {"valid": false, "errors": attached.get("errors", [])}
	var projection: Dictionary = graph.topology_projection()
	var physical_nodes: Dictionary = {}
	for vertex_id in projection.get("nodes", {}):
		physical_nodes[str(vertex_id)] = {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
	return {
		"valid": true,
		"errors": [],
		"graph": graph,
		"physical_nodes": physical_nodes,
		"source_vertex": JSON.stringify(["object_01", "contact"])
	}
