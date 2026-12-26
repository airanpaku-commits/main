class_name SessionEventRecorder
extends RefCounted

const SCHEMA_VERSION := 5
const LEGACY_SCHEMA_VERSION := 1
const PREVIOUS_SCHEMA_VERSION := 2
const THIRD_SCHEMA_VERSION := 3
const FOURTH_SCHEMA_VERSION := 4
const PROTOCOL_PROFILES := ["generic_v1", "a_to_b_transfer_v1", "a_to_b_transfer_v2", "a_to_b_transfer_v3"]
const REQUIRED_A_TO_B_FORECAST_TARGETS := ["object_01", "object_02", "object_03", "object_04", "object_05"]
const PHASES := ["unprompted_exploration", "forecast_trial", "holdout_transfer"]
const EVENT_PAYLOAD_KEYS := {
	"session_started": ["build", "initial_world_revision", "topology_fingerprint", "protocol_profile"],
	"model_committed": ["causal_claim", "alternative_hypothesis", "counterfactual"],
	"belief_revised": ["commitment_sequence", "observation_sequences", "revision_index", "causal_claim", "alternative_hypothesis", "counterfactual"],
	"action_attempted": ["intent", "object_ids", "source_endpoint", "target_endpoint", "interaction_stage"],
	"action_resolved": ["attempt_sequence", "accepted", "rejection_category", "resulting_world_revision", "interaction_stage"],
	"observation_exposed": ["observation_id", "content"],
	"hypothesis_authored": ["text"],
	"goal_authored": ["text", "object_ids"],
	"forecast_committed": ["forecasts"],
	"outcome_revealed": ["forecast_sequence", "outcomes"],
	"phase_changed": ["from_phase", "to_phase"],
	"session_ended": ["outcome"]
}

var session_id: String
var phase: String
var protocol_profile: String
var _model_committed_sequence := -1
var _forecast_committed_sequence := -1
var _belief_revision_count := 0
var _holdout_intervention_count := 0
var _terminal_outcome := ""
var events: Array[Dictionary] = []
var _last_elapsed_ms := -1
var _resolved_attempts: Dictionary = {}
var _forecasts: Dictionary = {}
var _revealed_forecasts: Dictionary = {}

func _init(p_session_id: String, p_phase: String = "unprompted_exploration", p_protocol_profile: String = "generic_v1") -> void:
	session_id = p_session_id
	phase = p_phase
	protocol_profile = p_protocol_profile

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
	if not _terminal_outcome.is_empty():
		return {"valid": false, "errors": ["session is already terminal"], "event": {}}
	var event_payload: Dictionary = _deep_copy(payload)
	if event_type == "session_started" and not event_payload.has("protocol_profile"):
		event_payload["protocol_profile"] = protocol_profile
	if event_type == "model_committed":
		for key in ["causal_claim", "alternative_hypothesis", "counterfactual"]:
			if event_payload.has(key) and event_payload[key] is String:
				event_payload[key] = str(event_payload[key]).strip_edges()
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
		errors.append_array(_validate_payload(event_type, event_payload))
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
		"payload": _deep_copy(event_payload)
	}
	events.append(event)
	_last_elapsed_ms = elapsed_ms
	_commit_event_index(event)
	if event_type == "phase_changed":
		phase = str(payload["to_phase"])
	return {"valid": true, "errors": [], "event": _deep_copy(event)}

func append_belief_revision(elapsed_ms: int, observation_sequences: Array, revised_model: Dictionary) -> Dictionary:
	var payload := {
		"commitment_sequence": _model_committed_sequence,
		"observation_sequences": observation_sequences.duplicate(),
		"revision_index": _belief_revision_count + 1
	}
	for key in revised_model.keys():
		if not ["causal_claim", "alternative_hypothesis", "counterfactual"].has(str(key)):
			return {"valid": false, "errors": ["unknown revised model field: " + str(key)], "event": {}}
		payload[key] = revised_model[key]
	return append_event("belief_revised", elapsed_ms, payload)

func _validate_payload(event_type: String, payload: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var allowed: Array = EVENT_PAYLOAD_KEYS[event_type]
	for key in payload.keys():
		if not allowed.has(str(key)):
			errors.append("unknown payload field: " + str(key))
	match event_type:
		"session_ended":
			var outcome := str(payload.get("outcome", ""))
			if not ["completed", "abandoned", "failed"].has(outcome):
				errors.append("session outcome must be completed, abandoned or failed")
			if outcome == "completed" and protocol_profile in ["a_to_b_transfer_v1", "a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase != "holdout_transfer":
				errors.append("completed A-to-B outcome requires holdout_transfer phase")
		"phase_changed":
			var from_phase := str(payload.get("from_phase", ""))
			var to_phase := str(payload.get("to_phase", ""))
			if from_phase != phase:
				errors.append("from_phase must match the active phase")
			if next_phase(phase) != to_phase:
				errors.append("phase transition must advance exactly one phase")
			if protocol_profile in ["a_to_b_transfer_v1", "a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase == "unprompted_exploration" and to_phase == "forecast_trial" and _model_committed_sequence < 0:
				errors.append("A-to-B transfer requires model_committed before forecast_trial")
			if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase == "forecast_trial" and to_phase == "holdout_transfer" and _forecast_committed_sequence < 0:
				errors.append("A-to-B transfer requires forecast_committed before holdout_transfer")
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
			if protocol_profile in ["a_to_b_transfer_v1", "a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase != "unprompted_exploration":
				errors.append("A-to-B transfer must start in unprompted_exploration")
			if not payload.has("protocol_profile") or not PROTOCOL_PROFILES.has(str(payload.get("protocol_profile", ""))):
				errors.append("session_started requires a known protocol_profile")
			elif str(payload["protocol_profile"]) != protocol_profile:
				errors.append("session_started protocol_profile must match recorder profile")
		"action_attempted":
			if not payload.has("intent") or not payload["intent"] is String or str(payload.get("intent", "")).strip_edges().is_empty():
				errors.append("intent must be a non-empty string")
			if payload.has("object_ids") and not payload["object_ids"] is Array:
				errors.append("object_ids must be an array")
			for endpoint_key in ["source_endpoint", "target_endpoint"]:
				if payload.has(endpoint_key):
					var endpoint: Variant = payload[endpoint_key]
					if not endpoint is Dictionary:
						errors.append(endpoint_key + " must be an object")
					elif endpoint.keys().size() != 2 or not endpoint.has("object_id") or not endpoint.has("port_id"):
						errors.append(endpoint_key + " must contain exactly object_id and port_id")
					elif not endpoint["object_id"] is String or str(endpoint["object_id"]).strip_edges().is_empty() or not endpoint["port_id"] is String or str(endpoint["port_id"]).strip_edges().is_empty():
						errors.append(endpoint_key + " object_id and port_id must be non-empty strings")
			if payload.has("target_endpoint") and not payload.has("source_endpoint"):
				errors.append("target_endpoint requires source_endpoint")
			if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase == "forecast_trial":
				errors.append("B actions are blocked until the forecast is committed")
			if protocol_profile == "a_to_b_transfer_v2":
				if phase == "holdout_transfer":
					var expected_stage := "first_intervention" if _holdout_intervention_count == 0 else "adaptation"
					if str(payload.get("interaction_stage", "")) != expected_stage:
						errors.append("legacy v2 interaction_stage must be " + expected_stage)
				elif payload.has("interaction_stage"):
					errors.append("legacy v2 interaction_stage is only allowed during holdout_transfer")
			elif payload.has("interaction_stage"):
				errors.append("attempt-time interaction_stage is reserved for legacy v2")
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
			else:
				var attempt_phase := str(events[attempt_sequence].get("phase", ""))
				if protocol_profile == "a_to_b_transfer_v3" and attempt_phase == "holdout_transfer":
					var expected_stage := "rejected_attempt" if not bool(payload.get("accepted", false)) else ("first_accepted_intervention" if _holdout_intervention_count == 0 else "adaptation")
					if str(payload.get("interaction_stage", "")) != expected_stage:
						errors.append("resolved B interaction stage must be " + expected_stage)
				elif payload.has("interaction_stage"):
					errors.append("interaction_stage is only allowed for v3 resolved B interactions")
			if payload.has("accepted") and not payload["accepted"] is bool:
				errors.append("accepted must be boolean")
			if payload.has("resulting_world_revision") and not _is_integral_number(payload["resulting_world_revision"]):
				errors.append("resulting_world_revision must be an integer")
			if not bool(payload.get("accepted", false)) and str(payload.get("rejection_category", "")).is_empty():
				errors.append("rejected action requires rejection_category")
		"observation_exposed":
			if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"] and phase == "forecast_trial":
				errors.append("B observations are blocked until the forecast is committed")
			if not payload.has("observation_id") or not payload["observation_id"] is String:
				errors.append("observation_id must be a string")
			if not payload.has("content"):
				errors.append("content is required")
		"hypothesis_authored", "goal_authored":
			if not payload.has("text") or not payload["text"] is String or str(payload.get("text", "")).strip_edges().is_empty():
				errors.append("text must be a non-empty string")
			if payload.has("object_ids") and not payload["object_ids"] is Array:
				errors.append("object_ids must be an array")
		"model_committed":
			if not ["a_to_b_transfer_v1", "a_to_b_transfer_v2", "a_to_b_transfer_v3"].has(protocol_profile):
				errors.append("model_committed is only allowed for A-to-B transfer")
			if phase != "unprompted_exploration":
				errors.append("model_committed is only allowed during unprompted exploration")
			if _model_committed_sequence >= 0:
				errors.append("causal model can only be committed once")
			for key in ["causal_claim", "alternative_hypothesis", "counterfactual"]:
				if not payload.has(key) or not payload[key] is String:
					errors.append(key + " must be a string")
				else:
					var value := str(payload[key]).strip_edges()
					if value.is_empty() or value.length() > 1000:
						errors.append(key + " must contain 1 to 1000 trimmed characters")
		"forecast_committed":
			if phase == "unprompted_exploration":
				errors.append("forecasts are not allowed during unprompted exploration")
			if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"]:
				if phase != "forecast_trial":
					errors.append("A-to-B forecasts are only allowed during forecast_trial")
				if _model_committed_sequence < 0:
					errors.append("A-to-B forecast requires a prior model commitment")
				if _forecast_committed_sequence >= 0:
					errors.append("A-to-B forecast can only be committed once")
			if not payload.has("forecasts") or not payload["forecasts"] is Dictionary or payload.get("forecasts", {}).is_empty():
				errors.append("forecasts must be a non-empty dictionary")
			else:
				if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"]:
					var actual_targets: Array = payload["forecasts"].keys()
					var required_targets: Array = REQUIRED_A_TO_B_FORECAST_TARGETS.duplicate()
					actual_targets.sort()
					required_targets.sort()
					if actual_targets != required_targets:
						errors.append("A-to-B forecast must cover every required neutral target exactly once")
				for target in payload["forecasts"]:
					var forecast = payload["forecasts"][target]
					if not forecast is Dictionary or not forecast.has("kind"):
						errors.append("each forecast requires an explicit kind")
						continue
					match str(forecast.get("kind", "")):
						"probability":
							if protocol_profile in ["a_to_b_transfer_v2", "a_to_b_transfer_v3"]:
								errors.append("A-to-B forecasts require categorical predictions")
							if not forecast.has("probability") or (not forecast["probability"] is float and not forecast["probability"] is int):
								errors.append("probability forecast requires a numeric probability")
							elif not is_finite(float(forecast["probability"])) or float(forecast["probability"]) < 0.0 or float(forecast["probability"]) > 1.0:
								errors.append("forecast probability must be finite and between 0 and 1")
						"categorical":
							if not forecast.get("category") is String or not ["none", "weak", "medium", "strong"].has(str(forecast.get("category", ""))):
								errors.append("categorical forecast requires none, weak, medium or strong")
							if forecast.has("confidence") and (not _is_integral_number(forecast["confidence"]) or int(forecast["confidence"]) < 1 or int(forecast["confidence"]) > 5):
								errors.append("self-reported confidence must be an integer from 1 to 5")
						_:
							errors.append("unknown forecast kind")
		"belief_revised":
			if protocol_profile != "a_to_b_transfer_v3":
				errors.append("belief revisions require A-to-B protocol v3")
			if phase != "holdout_transfer":
				errors.append("belief revisions are only allowed during holdout_transfer")
			var referenced_commitment: Variant = payload.get("commitment_sequence", -1)
			if _model_committed_sequence < 0 or not _is_integral_number(referenced_commitment) or int(referenced_commitment) != _model_committed_sequence:
				errors.append("belief revision must reference the immutable original Commitment")
			if _forecast_committed_sequence < 0:
				errors.append("belief revision requires a committed B forecast")
			var revision_index: Variant = payload.get("revision_index", -1)
			if not _is_integral_number(revision_index) or int(revision_index) != _belief_revision_count + 1:
				errors.append("belief revision index must increase monotonically")
			var observation_sequences: Variant = payload.get("observation_sequences", null)
			if not observation_sequences is Array or observation_sequences.is_empty():
				errors.append("belief revision requires at least one referenced B observation")
			else:
				var previous_sequence := -1
				for raw_sequence in observation_sequences:
					if not _is_integral_number(raw_sequence):
						errors.append("observation references must be integer event sequences")
						continue
					var observation_sequence := int(raw_sequence)
					if observation_sequence <= previous_sequence:
						errors.append("observation references must be unique and ascending")
					previous_sequence = observation_sequence
					if observation_sequence <= _forecast_committed_sequence or observation_sequence < 0 or observation_sequence >= events.size():
						errors.append("belief revision must reference an earlier post-forecast observation")
					elif events[observation_sequence].get("event_type") != "observation_exposed" or events[observation_sequence].get("phase") != "holdout_transfer":
						errors.append("belief revision references must identify participant-visible B observations")
			for key in ["causal_claim", "alternative_hypothesis", "counterfactual"]:
				if not payload.has(key) or not payload[key] is String:
					errors.append(key + " must be a string")
				elif str(payload[key]).strip_edges().is_empty() or str(payload[key]).strip_edges().length() > 1000:
					errors.append(key + " must contain 1 to 1000 trimmed characters")
		"outcome_revealed":
			var forecast_sequence := int(payload.get("forecast_sequence", -1))
			if not payload.has("forecast_sequence") or not _forecasts.has(forecast_sequence):
				errors.append("outcome must reference an earlier forecast")
			elif _revealed_forecasts.has(forecast_sequence):
				errors.append("forecast outcome already revealed")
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
		"session_ended":
			_terminal_outcome = str(payload["outcome"])
		"action_resolved":
			var attempt_sequence := int(payload["attempt_sequence"])
			_resolved_attempts[attempt_sequence] = true
			if protocol_profile == "a_to_b_transfer_v3" and events[attempt_sequence].get("phase") == "holdout_transfer" and bool(payload.get("accepted", false)):
				_holdout_intervention_count += 1
		"action_attempted":
			if protocol_profile == "a_to_b_transfer_v2" and phase == "holdout_transfer":
				_holdout_intervention_count += 1
		"forecast_committed":
			_forecast_committed_sequence = sequence
			_forecasts[sequence] = _deep_copy(payload["forecasts"])
		"model_committed":
			_model_committed_sequence = sequence
		"belief_revised":
			_belief_revision_count += 1
		"outcome_revealed":
			_revealed_forecasts[int(payload["forecast_sequence"])] = true

func get_model_committed_sequence() -> int:
	return _model_committed_sequence

func get_belief_revision_count() -> int:
	return _belief_revision_count

func get_terminal_outcome() -> String:
	return _terminal_outcome

func get_holdout_intervention_count() -> int:
	return _holdout_intervention_count

func get_last_elapsed_ms() -> int:
	return _last_elapsed_ms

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
		"protocol_profile": protocol_profile,
		"terminal_outcome": _terminal_outcome,
		"events": events
	})

func load_json(json_text: String) -> Dictionary:
	if not events.is_empty():
		return {"valid": false, "errors": ["load_json requires an empty recorder"]}
	var parsed = JSON.parse_string(json_text)
	if not parsed is Dictionary:
		return {"valid": false, "errors": ["invalid serialized session envelope"]}
	var serialized_version := int(parsed.get("schema_version", -1))
	if not [LEGACY_SCHEMA_VERSION, PREVIOUS_SCHEMA_VERSION, THIRD_SCHEMA_VERSION, FOURTH_SCHEMA_VERSION, SCHEMA_VERSION].has(serialized_version):
		return {"valid": false, "errors": ["invalid serialized session envelope"]}
	if parsed.get("session_id") != session_id or not parsed.get("events") is Array:
		return {"valid": false, "errors": ["serialized session identity or events are invalid"]}
	var serialized_events: Array = parsed["events"]
	var initial_phase := str(parsed.get("phase", ""))
	var loaded_profile := "generic_v1"
	if serialized_version >= FOURTH_SCHEMA_VERSION:
		loaded_profile = str(parsed.get("protocol_profile", ""))
		if not PROTOCOL_PROFILES.has(loaded_profile):
			return {"valid": false, "errors": ["serialized protocol profile is invalid"]}
		if serialized_events.is_empty() or not serialized_events[0] is Dictionary:
			return {"valid": false, "errors": ["serialized session has no valid initial event"]}
		initial_phase = str(serialized_events[0].get("phase", ""))
	if not PHASES.has(initial_phase):
		return {"valid": false, "errors": ["serialized initial phase is invalid"]}
	var candidate := SessionEventRecorder.new(session_id, initial_phase, loaded_profile)
	for raw_event in serialized_events:
		if not raw_event is Dictionary or raw_event.get("sequence") != candidate.events.size():
			return {"valid": false, "errors": ["serialized event sequence is invalid"]}
		if raw_event.get("schema_version") != serialized_version or raw_event.get("session_id") != session_id:
			return {"valid": false, "errors": ["serialized event envelope is invalid"]}
		if serialized_version < SCHEMA_VERSION and raw_event.get("event_type") == "belief_revised":
			return {"valid": false, "errors": ["post-feedback belief revisions require schema v5"]}
		if serialized_version < FOURTH_SCHEMA_VERSION and raw_event.get("event_type") == "session_ended":
			return {"valid": false, "errors": ["terminal outcomes require schema v4"]}
		if serialized_version < THIRD_SCHEMA_VERSION and raw_event.get("event_type") == "phase_changed":
			return {"valid": false, "errors": ["phase transitions require schema v3"]}
		if str(raw_event.get("phase", "")) != candidate.phase:
			return {"valid": false, "errors": ["serialized event phase does not match replay state"]}
		if not raw_event.get("payload") is Dictionary:
			return {"valid": false, "errors": ["serialized event payload is invalid"]}
		var normalized_payload: Dictionary = _deep_copy(raw_event["payload"])
		match str(raw_event.get("event_type", "")):
			"session_started":
				if serialized_version < FOURTH_SCHEMA_VERSION:
					normalized_payload["protocol_profile"] = "generic_v1"
				elif not normalized_payload.has("protocol_profile") or str(normalized_payload["protocol_profile"]) != loaded_profile:
					return {"valid": false, "errors": ["serialized start profile does not match envelope"]}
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
			"belief_revised":
				for key in ["commitment_sequence", "revision_index"]:
					if normalized_payload.has(key):
						normalized_payload[key] = int(normalized_payload[key])
				if normalized_payload.get("observation_sequences") is Array:
					var normalized_observation_sequences: Array = []
					for observation_sequence in normalized_payload["observation_sequences"]:
						normalized_observation_sequences.append(int(observation_sequence))
					normalized_payload["observation_sequences"] = normalized_observation_sequences
			"outcome_revealed":
				if normalized_payload.has("forecast_sequence"):
					normalized_payload["forecast_sequence"] = int(normalized_payload["forecast_sequence"])
		var result: Dictionary = candidate.append_event(str(raw_event.get("event_type", "")), int(raw_event.get("elapsed_ms", -1)), normalized_payload)
		if not result.get("valid", false):
			return {"valid": false, "errors": result.get("errors", [])}
	if serialized_version >= FOURTH_SCHEMA_VERSION and str(parsed.get("phase", "")) != candidate.phase:
		return {"valid": false, "errors": ["serialized final phase does not match replayed phase"]}
	if parsed.has("terminal_outcome") and str(parsed.get("terminal_outcome", "")) != candidate._terminal_outcome:
		return {"valid": false, "errors": ["serialized terminal outcome does not match replayed events"]}
	phase = candidate.phase
	events = candidate.events
	_last_elapsed_ms = candidate._last_elapsed_ms
	_resolved_attempts = candidate._resolved_attempts
	_forecasts = candidate._forecasts
	_revealed_forecasts = candidate._revealed_forecasts
	_forecast_committed_sequence = candidate._forecast_committed_sequence
	_belief_revision_count = candidate._belief_revision_count
	_holdout_intervention_count = candidate._holdout_intervention_count
	protocol_profile = candidate.protocol_profile
	_model_committed_sequence = candidate._model_committed_sequence
	_terminal_outcome = candidate._terminal_outcome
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
