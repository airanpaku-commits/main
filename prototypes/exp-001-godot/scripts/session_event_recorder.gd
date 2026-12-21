class_name SessionEventRecorder
extends RefCounted

const SCHEMA_VERSION := 3
const LEGACY_SCHEMA_VERSION := 1
const PREVIOUS_SCHEMA_VERSION := 2
const PHASES := ["unprompted_exploration", "forecast_trial", "holdout_transfer"]
const EVENT_PAYLOAD_KEYS := {
	"session_started": ["build", "initial_world_revision", "topology_fingerprint"],
	"action_attempted": ["intent", "object_ids"],
	"action_resolved": ["attempt_sequence", "accepted", "rejection_category", "resulting_world_revision"],
	"observation_exposed": ["observation_id", "content"],
	"hypothesis_authored": ["text"],
	"goal_authored": ["text", "object_ids"],
	"forecast_committed": ["forecasts"],
	"outcome_revealed": ["forecast_sequence", "outcomes"],
	"phase_changed": ["from_phase", "to_phase"]
}

var session_id: String
var phase: String
var events: Array[Dictionary] = []
var _last_elapsed_ms := -1
var _resolved_attempts: Dictionary = {}
var _forecasts: Dictionary = {}
var _forecast_phases: Dictionary = {}
var _revealed_forecasts: Dictionary = {}

func _init(p_session_id: String, p_phase: String = "unprompted_exploration") -> void:
	session_id = p_session_id
	phase = p_phase

func next_phase(current_phase: String) -> String:
	match current_phase:
		"unprompted_exploration":
			return "forecast_trial"
		"forecast_trial":
			return "holdout_transfer"
	return ""

func transition_phase(to_phase: String, elapsed_ms: int) -> Dictionary:
	return append_event("phase_changed", elapsed_ms, {"from_phase": phase, "to_phase": to_phase})

func append_event(event_type: String, elapsed_ms: int, payload: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	if session_id.strip_edges().is_empty():
		errors.append("session_id is required")
	if not PHASES.has(phase):
		errors.append("unknown phase")
	if not EVENT_PAYLOAD_KEYS.has(event_type):
		errors.append("unknown event type")
	if events.is_empty() and event_type != "session_started":
		errors.append("session_started must be the first event")
	if elapsed_ms < 0 or elapsed_ms < _last_elapsed_ms:
		errors.append("elapsed_ms must be non-negative and monotonic")
	if errors.is_empty():
		errors.append_array(_validate_payload(event_type, payload))
	if not errors.is_empty():
		return {"valid": false, "errors": errors, "event": {}}

	var sequence := events.size()
	var event := {
		"schema_version": SCHEMA_VERSION,
		"session_id": session_id,
		"sequence": sequence,
		"elapsed_ms": elapsed_ms,
		"phase": phase,
		"event_type": event_type,
		"payload": _deep_copy(payload)
	}
	events.append(event)
	_last_elapsed_ms = elapsed_ms
	_commit_event_index(event)
	if event_type == "phase_changed":
		phase = str(payload["to_phase"])
	return {"valid": true, "errors": [], "event": _deep_copy(event)}

func _validate_payload(event_type: String, payload: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var allowed: Array = EVENT_PAYLOAD_KEYS[event_type]
	for key in payload.keys():
		if not allowed.has(str(key)):
			errors.append("unknown payload field: " + str(key))
	match event_type:
		"phase_changed":
			var from_phase := str(payload.get("from_phase", ""))
			var to_phase := str(payload.get("to_phase", ""))
			if from_phase != phase:
				errors.append("from_phase must match the active phase")
			if next_phase(phase) != to_phase:
				errors.append("phase transition must advance exactly one phase")
		"session_started":
			for key in ["build", "initial_world_revision", "topology_fingerprint"]:
				if not payload.has(key):
					errors.append("missing payload field: " + key)
			if payload.has("build") and not payload["build"] is String:
				errors.append("build must be a string")
			if payload.has("initial_world_revision") and not _is_integral_number(payload["initial_world_revision"]):
				errors.append("initial_world_revision must be an integer")
			if payload.has("topology_fingerprint") and not payload["topology_fingerprint"] is String:
				errors.append("topology_fingerprint must be a string")
			if not events.is_empty():
				errors.append("session_started must be the first event")
		"action_attempted":
			if not payload.has("intent") or not payload["intent"] is String or str(payload.get("intent", "")).strip_edges().is_empty():
				errors.append("intent must be a non-empty string")
			if payload.has("object_ids") and not payload["object_ids"] is Array:
				errors.append("object_ids must be an array")
		"action_resolved":
			for key in ["attempt_sequence", "accepted", "resulting_world_revision"]:
				if not payload.has(key):
					errors.append("missing payload field: " + key)
			var attempt_sequence := int(payload.get("attempt_sequence", -1))
			if attempt_sequence < 0 or attempt_sequence >= events.size():
				errors.append("attempt_sequence must reference an earlier event")
			elif events[attempt_sequence].get("event_type") != "action_attempted":
				errors.append("attempt_sequence must reference action_attempted")
			elif _resolved_attempts.has(attempt_sequence):
				errors.append("attempt already resolved")
			if payload.has("accepted") and not payload["accepted"] is bool:
				errors.append("accepted must be boolean")
			if payload.has("resulting_world_revision") and not _is_integral_number(payload["resulting_world_revision"]):
				errors.append("resulting_world_revision must be an integer")
			if not bool(payload.get("accepted", false)) and str(payload.get("rejection_category", "")).is_empty():
				errors.append("rejected action requires rejection_category")
		"observation_exposed":
			if not payload.has("observation_id") or not payload["observation_id"] is String:
				errors.append("observation_id must be a string")
			if not payload.has("content"):
				errors.append("content is required")
		"hypothesis_authored", "goal_authored":
			if not payload.has("text") or not payload["text"] is String or str(payload.get("text", "")).strip_edges().is_empty():
				errors.append("text must be a non-empty string")
			if payload.has("object_ids") and not payload["object_ids"] is Array:
				errors.append("object_ids must be an array")
		"forecast_committed":
			if phase == "unprompted_exploration":
				errors.append("forecasts are not allowed during unprompted exploration")
			if not payload.has("forecasts") or not payload["forecasts"] is Dictionary or payload.get("forecasts", {}).is_empty():
				errors.append("forecasts must be a non-empty dictionary")
			else:
				for target in payload["forecasts"]:
					var forecast = payload["forecasts"][target]
					if not forecast is Dictionary or not forecast.has("kind"):
						errors.append("each forecast requires an explicit kind")
						continue
					match str(forecast.get("kind", "")):
						"probability":
							if not forecast.has("probability") or (not forecast["probability"] is float and not forecast["probability"] is int):
								errors.append("probability forecast requires a numeric probability")
							elif not is_finite(float(forecast["probability"])) or float(forecast["probability"]) < 0.0 or float(forecast["probability"]) > 1.0:
								errors.append("forecast probability must be finite and between 0 and 1")
						"categorical":
							if not forecast.get("category") is String or not ["none", "weak", "medium", "strong"].has(str(forecast.get("category", ""))):
								errors.append("categorical forecast requires none, weak, medium or strong")
							if forecast.has("confidence") and (not _is_integral_number(forecast["confidence"]) or int(forecast["confidence"]) < 1 or int(forecast["confidence"]) > 5):
								errors.append("self-reported confidence must be an integer from 1 to 5")
						"_":
							errors.append("unknown forecast kind")
		"outcome_revealed":
			var forecast_sequence := int(payload.get("forecast_sequence", -1))
			if not payload.has("forecast_sequence") or not _forecasts.has(forecast_sequence):
				errors.append("outcome must reference an earlier forecast")
			elif _revealed_forecasts.has(forecast_sequence):
				errors.append("forecast outcome already revealed")
			elif _forecast_phases.get(forecast_sequence, "") != phase:
				errors.append("forecast outcome must be revealed in the same phase as its forecast")
			if not payload.has("outcomes") or not payload["outcomes"] is Dictionary:
				errors.append("outcomes must be a dictionary")
			elif _forecasts.has(forecast_sequence):
				var forecast_targets: Array = _forecasts[forecast_sequence].keys()
				var outcome_targets: Array = payload["outcomes"].keys()
				forecast_targets.sort()
				outcome_targets.sort()
				if forecast_targets != outcome_targets:
					errors.append("outcome targets must match forecast targets")
	return errors

func _commit_event_index(event: Dictionary) -> void:
	var sequence := int(event["sequence"])
	var payload: Dictionary = event["payload"]
	match event["event_type"]:
		"action_resolved":
			_resolved_attempts[int(payload["attempt_sequence"])] = true
		"forecast_committed":
			_forecasts[sequence] = _deep_copy(payload["forecasts"])
			_forecast_phases[sequence] = str(event["phase"])
		"outcome_revealed":
			_revealed_forecasts[int(payload["forecast_sequence"])] = true

func get_events() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event in events:
		result.append(_deep_copy(event))
	return result

func to_json() -> String:
	return JSON.stringify({
		"schema_version": SCHEMA_VERSION,
		"session_id": session_id,
		"phase": phase,
		"events": events
	})

func load_json(json_text: String) -> Dictionary:
	if not events.is_empty():
		return {"valid": false, "errors": ["load_json requires an empty recorder"]}
	var parsed = JSON.parse_string(json_text)
	if not parsed is Dictionary:
		return {"valid": false, "errors": ["invalid serialized session envelope"]}
	var serialized_version := int(parsed.get("schema_version", -1))
	if not [LEGACY_SCHEMA_VERSION, PREVIOUS_SCHEMA_VERSION, SCHEMA_VERSION].has(serialized_version):
		return {"valid": false, "errors": ["invalid serialized session envelope"]}
	if parsed.get("session_id") != session_id or not parsed.get("events") is Array:
		return {"valid": false, "errors": ["serialized session identity or events are invalid"]}
	var serialized_events: Array = parsed["events"]
	var initial_phase := str(parsed.get("phase", ""))
	if serialized_version == SCHEMA_VERSION:
		if serialized_events.is_empty() or not serialized_events[0] is Dictionary:
			return {"valid": false, "errors": ["serialized session has no valid initial event"]}
		initial_phase = str(serialized_events[0].get("phase", ""))
	if not PHASES.has(initial_phase):
		return {"valid": false, "errors": ["serialized initial phase is invalid"]}
	var candidate := SessionEventRecorder.new(session_id, initial_phase)
	for raw_event in serialized_events:
		if not raw_event is Dictionary or raw_event.get("sequence") != candidate.events.size():
			return {"valid": false, "errors": ["serialized event sequence is invalid"]}
		if raw_event.get("schema_version") != serialized_version or raw_event.get("session_id") != session_id:
			return {"valid": false, "errors": ["serialized event envelope is invalid"]}
		if serialized_version < SCHEMA_VERSION and raw_event.get("event_type") == "phase_changed":
			return {"valid": false, "errors": ["phase transitions require schema v3"]}
		if str(raw_event.get("phase", "")) != candidate.phase:
			return {"valid": false, "errors": ["serialized event phase does not match replay state"]}
		if not raw_event.get("payload") is Dictionary:
			return {"valid": false, "errors": ["serialized event payload is invalid"]}
		var normalized_payload: Dictionary = _deep_copy(raw_event["payload"])
		match str(raw_event.get("event_type", "")):
			"session_started":
				if normalized_payload.has("initial_world_revision"):
					normalized_payload["initial_world_revision"] = int(normalized_payload["initial_world_revision"])
			"action_resolved":
				for key in ["attempt_sequence", "resulting_world_revision"]:
					if normalized_payload.has(key):
						normalized_payload[key] = int(normalized_payload[key])
			"forecast_committed":
				if serialized_version == LEGACY_SCHEMA_VERSION and normalized_payload.get("forecasts") is Dictionary:
					var migrated_forecasts: Dictionary = {}
					for target in normalized_payload["forecasts"]:
						var legacy_forecast = normalized_payload["forecasts"][target]
						if legacy_forecast is Dictionary and legacy_forecast.has("probability"):
							migrated_forecasts[target] = {"kind": "probability", "probability": legacy_forecast["probability"]}
						else:
							migrated_forecasts[target] = legacy_forecast
					normalized_payload["forecasts"] = migrated_forecasts
			"outcome_revealed":
				if normalized_payload.has("forecast_sequence"):
					normalized_payload["forecast_sequence"] = int(normalized_payload["forecast_sequence"])
		var result: Dictionary = candidate.append_event(str(raw_event.get("event_type", "")), int(raw_event.get("elapsed_ms", -1)), normalized_payload)
		if not result.get("valid", false):
			return {"valid": false, "errors": result.get("errors", [])}
	if serialized_version == SCHEMA_VERSION and str(parsed.get("phase", "")) != candidate.phase:
		return {"valid": false, "errors": ["serialized final phase does not match replayed phase"]}
	phase = candidate.phase
	events = candidate.events
	_last_elapsed_ms = candidate._last_elapsed_ms
	_resolved_attempts = candidate._resolved_attempts
	_forecasts = candidate._forecasts
	_forecast_phases = candidate._forecast_phases
	_revealed_forecasts = candidate._revealed_forecasts
	return {"valid": true, "errors": []}

static func _deep_copy(value):
	if value is Dictionary:
		var result := {}
		for key in value:
			result[key] = _deep_copy(value[key])
		return result
	if value is Array:
		var result: Array = []
		for item in value:
			result.append(_deep_copy(item))
		return result
	return value


static func _is_integral_number(value) -> bool:
	if value is int:
		return true
	if value is float:
		return is_finite(value) and is_equal_approx(value, floor(value))
	return false
