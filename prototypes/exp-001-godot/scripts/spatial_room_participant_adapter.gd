class_name SpatialRoomParticipantAdapter
extends RefCounted

const ENDPOINT_MAP := {
	"metal": {
		"contact": {"object_id": "object_01", "port_id": "contact"}
	},
	"cable": {
		"end_a": {"object_id": "object_02", "port_id": "port_01"},
		"end_b": {"object_id": "object_02", "port_id": "port_02"}
	},
	"receiver": {
		"contact": {"object_id": "object_03", "port_id": "contact"}
	},
	"panel": {
		"contact": {"object_id": "object_04", "port_id": "port_01"}
	}
}

static func map_endpoint(component_id: String, port_id: String) -> Dictionary:
	var component: Dictionary = ENDPOINT_MAP.get(component_id, {})
	if not component.has(port_id):
		return {"valid": false, "errors": ["semantic endpoint has no participant mapping"], "endpoint": {}}
	return {"valid": true, "errors": [], "endpoint": component[port_id].duplicate(true)}

static func record_drag(producer: ParticipantEventProducer, source_component: String, source_port: String, target_component: String, target_port: String, result: Dictionary, attempt_elapsed_ms: int) -> Dictionary:
	if producer == null:
		return {"valid": false, "errors": ["participant event producer is unavailable"]}
	var source := map_endpoint(source_component, source_port)
	if not source.get("valid", false):
		return source
	var target: Dictionary = {}
	if not target_component.is_empty() or not target_port.is_empty():
		if target_component.is_empty() or target_port.is_empty():
			return {"valid": false, "errors": ["target endpoint must be complete or absent"]}
		target = map_endpoint(target_component, target_port)
		if not target.get("valid", false):
			return target
	var source_neutral: Dictionary = source["endpoint"]
	var target_neutral: Dictionary = target.get("endpoint", {})
	var object_ids: Array[String] = [str(source_neutral["object_id"])]
	if not target_neutral.is_empty() and not object_ids.has(str(target_neutral["object_id"])):
		object_ids.append(str(target_neutral["object_id"]))
	var attempt: Dictionary = producer.record_action_attempt(
		"reattach_cable", object_ids, attempt_elapsed_ms, source_neutral, target_neutral
	)
	if not attempt.get("valid", false):
		return attempt
	var accepted := str(result.get("resolution_outcome", "")) == "accepted"
	var rejection := "none" if accepted else str(result.get("rejection_category", "invalid_target"))
	if not accepted and rejection.is_empty():
		rejection = "invalid_target"
	var resolution: Dictionary = producer.record_action_resolution(
		int(attempt.get("event", {}).get("sequence", -1)),
		accepted,
		rejection,
		maxi(0, int(result.get("revision", 0))),
		maxi(attempt_elapsed_ms, int(result.get("resolved_elapsed_ms", attempt_elapsed_ms + 1)))
	)
	if not resolution.get("valid", false):
		return resolution
	return {"valid": true, "errors": [], "attempt": attempt["event"], "resolution": resolution["event"]}

static func record_observations(producer: ParticipantEventProducer, observations: Array, first_elapsed_ms: int) -> Dictionary:
	if producer == null:
		return {"valid": false, "errors": ["participant event producer is unavailable"], "recorded": 0}
	var recorded := 0
	var errors: Array[String] = []
	for index in range(observations.size()):
		var observation: Dictionary = observations[index]
		var decoded: Variant = JSON.parse_string(str(observation.get("node_id", "")))
		if typeof(decoded) != TYPE_ARRAY or decoded.size() != 2:
			errors.append("observation endpoint is malformed")
			continue
		var mapped := map_endpoint(str(decoded[0]), str(decoded[1]))
		if not mapped.get("valid", false):
			errors.append_array(mapped.get("errors", []))
			continue
		var endpoint: Dictionary = mapped["endpoint"]
		var result: Dictionary = producer.record_observation_shown(
			str(endpoint["object_id"]),
			str(observation.get("intensity", "")),
			first_elapsed_ms + index
		)
		if result.get("valid", false):
			recorded += 1
		else:
			errors.append_array(result.get("errors", []))
	return {"valid": errors.is_empty(), "errors": errors, "recorded": recorded}

static func initial_topology_fingerprint() -> String:
	var vertices: Array = []
	for component_id in ENDPOINT_MAP:
		for port_id in ENDPOINT_MAP[component_id]:
			var endpoint: Dictionary = ENDPOINT_MAP[component_id][port_id]
			vertices.append([str(endpoint["object_id"]), str(endpoint["port_id"])])
	vertices.sort_custom(func(a: Array, b: Array) -> bool:
		return JSON.stringify(a) < JSON.stringify(b)
	)
	var edges: Array = [
		[["object_01", "contact"], ["object_02", "port_01"], "external"],
		[["object_02", "port_01"], ["object_02", "port_02"], "internal"],
		[["object_02", "port_02"], ["object_03", "contact"], "external"]
	]
	edges.sort_custom(func(a: Array, b: Array) -> bool:
		return JSON.stringify(a) < JSON.stringify(b)
	)
	var canonical := JSON.stringify({
		"contract": "spatial-room-a-v1",
		"vertices": vertices,
		"edges": edges
	})
	var hasher := HashingContext.new()
	if hasher.start(HashingContext.HASH_SHA256) != OK:
		return ""
	hasher.update(canonical.to_utf8_buffer())
	return "spatial-room-a-v1:" + hasher.finish().hex_encode()
