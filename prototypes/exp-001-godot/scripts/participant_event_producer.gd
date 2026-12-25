class_name ParticipantEventProducer
extends RefCounted

# This producer narrows the room-to-recorder vocabulary. It is an application
# boundary, not a sandbox: callers with direct recorder access can bypass it.
const ALLOWED_INTENTS := ["reattach_cable", "strike"]
const ALLOWED_OBJECT_IDS := [
	"object_01", "object_02", "object_03", "object_04", "object_05"
]
const ALLOWED_ENDPOINT_PORTS := {
	"object_01": ["contact"],
	"object_02": ["port_01", "port_02", "port_03"],
	"object_03": ["contact"],
	"object_04": ["port_01", "port_02"],
	"object_05": ["contact"]
}
const ALLOWED_REJECTIONS := ["none", "capacity", "incompatible", "occupied", "invalid_target", "cancelled"]
const ALLOWED_INTENSITIES := ["none", "low", "medium", "strong"]

var _session: SessionRecordingSession

func _init(session: SessionRecordingSession) -> void:
	_session = session

func record_action_attempt(intent: String, object_ids: Array[String], elapsed_ms: int, source_endpoint: Dictionary = {}, target_endpoint: Dictionary = {}) -> Dictionary:
	if _session == null or not _session.is_recording():
		return _rejected("recording session is not active")
	if not ALLOWED_INTENTS.has(intent):
		return _rejected("intent is not in the participant vocabulary")
	for object_id in object_ids:
		if not ALLOWED_OBJECT_IDS.has(object_id):
			return _rejected("object id is not a neutral participant id")
	var payload := {
		"intent": intent,
		"object_ids": object_ids.duplicate()
	}
	var recorder = _session._recorder
	if recorder != null and recorder.protocol_profile == "a_to_b_transfer_v2" and recorder.phase == "holdout_transfer":
		payload["interaction_stage"] = "first_intervention" if recorder.get_holdout_intervention_count() == 0 else "adaptation"
	if not source_endpoint.is_empty():
		if not _valid_endpoint(source_endpoint) or not object_ids.has(str(source_endpoint.get("object_id", ""))):
			return _rejected("source endpoint is not in the participant endpoint vocabulary")
		payload["source_endpoint"] = source_endpoint.duplicate(true)
	if not target_endpoint.is_empty():
		if source_endpoint.is_empty() or not _valid_endpoint(target_endpoint) or not object_ids.has(str(target_endpoint.get("object_id", ""))):
			return _rejected("target endpoint is not in the participant endpoint vocabulary")
		payload["target_endpoint"] = target_endpoint.duplicate(true)
	return _session.record_event("action_attempted", elapsed_ms, payload)

func _valid_endpoint(endpoint: Dictionary) -> bool:
	if endpoint.keys().size() != 2 or not endpoint.has("object_id") or not endpoint.has("port_id"):
		return false
	var object_id := str(endpoint.get("object_id", ""))
	var port_id := str(endpoint.get("port_id", ""))
	return ALLOWED_ENDPOINT_PORTS.has(object_id) and ALLOWED_ENDPOINT_PORTS[object_id].has(port_id)

func record_action_resolution(attempt_sequence: int, accepted: bool, rejection_category: String, resulting_revision: int, elapsed_ms: int) -> Dictionary:
	if _session == null or not _session.is_recording():
		return _rejected("recording session is not active")
	if not ALLOWED_REJECTIONS.has(rejection_category):
		return _rejected("rejection category is not allowed")
	if accepted and rejection_category != "none":
		return _rejected("accepted actions must use the none rejection category")
	if not accepted and rejection_category == "none":
		return _rejected("rejected actions require a rejection category")
	if resulting_revision < 0:
		return _rejected("resulting revision must be non-negative")
	var payload := {
		"attempt_sequence": attempt_sequence,
		"accepted": accepted,
		"rejection_category": rejection_category,
		"resulting_world_revision": resulting_revision
	}
	var recorder = _session._recorder
	if recorder != null and recorder.protocol_profile == "a_to_b_transfer_v3" and recorder.phase == "holdout_transfer":
		if not accepted:
			payload["interaction_stage"] = "rejected_attempt"
		else:
			payload["interaction_stage"] = "first_accepted_intervention" if recorder.get_holdout_intervention_count() == 0 else "adaptation"
	return _session.record_event("action_resolved", elapsed_ms, payload)

func record_observation_shown(object_id: String, intensity: String, elapsed_ms: int) -> Dictionary:
	if _session == null or not _session.is_recording():
		return _rejected("recording session is not active")
	if not ALLOWED_OBJECT_IDS.has(object_id):
		return _rejected("observation id is not a neutral participant id")
	if not ALLOWED_INTENSITIES.has(intensity):
		return _rejected("observation intensity is not an allowed category")
	return _session.record_event("observation_exposed", elapsed_ms, {
		"observation_id": object_id,
		"content": intensity
	})

func _rejected(message: String) -> Dictionary:
	return {"valid": false, "errors": [message], "event": {}}
