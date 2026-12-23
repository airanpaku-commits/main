class_name ParticipantEventProducer
extends RefCounted

# This producer narrows the room-to-recorder vocabulary. It is an application
# boundary, not a sandbox: callers with direct recorder access can bypass it.
const ALLOWED_INTENTS := ["reattach_cable", "strike"]
const ALLOWED_OBJECT_IDS := [
	"object_01", "object_02", "object_03", "object_04",
	"object_05", "object_06", "object_07", "object_08"
]
const ALLOWED_REJECTIONS := ["none", "capacity", "incompatible", "occupied", "invalid_target"]
const ALLOWED_INTENSITIES := ["none", "low", "medium", "strong"]

var _session: SessionRecordingSession

func _init(session: SessionRecordingSession) -> void:
	_session = session

func record_action_attempt(intent: String, object_ids: Array[String], elapsed_ms: int) -> Dictionary:
	if _session == null or not _session.is_recording():
		return _rejected("recording session is not active")
	if not ALLOWED_INTENTS.has(intent):
		return _rejected("intent is not in the participant vocabulary")
	for object_id in object_ids:
		if not ALLOWED_OBJECT_IDS.has(object_id):
			return _rejected("object id is not a neutral participant id")
	return _session.record_event("action_attempted", elapsed_ms, {
		"intent": intent,
		"object_ids": object_ids.duplicate()
	})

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
	return _session.record_event("action_resolved", elapsed_ms, {
		"attempt_sequence": attempt_sequence,
		"accepted": accepted,
		"rejection_category": rejection_category,
		"resulting_world_revision": resulting_revision
	})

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
