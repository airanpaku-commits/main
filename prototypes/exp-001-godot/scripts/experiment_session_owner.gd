extends Node

const Coordinator = preload("res://scripts/experiment_session_coordinator.gd")
const SessionTraceStore = preload("res://scripts/session_trace_store.gd")

var coordinator
var _started_at_usec := 0
var _completed_recorder: RefCounted
var _trace_store: RefCounted
var _holdout_entry_authorized := false

func _init(trace_store: RefCounted = null) -> void:
	_trace_store = trace_store if trace_store != null else SessionTraceStore.new()

func begin_recording(consent: bool, session_id: String, start_payload: Dictionary) -> Dictionary:
	if coordinator != null:
		return {"ok": false, "error": "an experiment session decision already exists"}
	_holdout_entry_authorized = false
	var candidate = Coordinator.new()
	var result: Dictionary = candidate.decide_recording_consent(consent, session_id, start_payload)
	coordinator = candidate
	if result.get("ok", false):
		_started_at_usec = Time.get_ticks_usec()
	return result

func authorize_holdout_entry() -> Dictionary:
	if not is_recording() or coordinator.state != "forecast" or not coordinator.b_revealed:
		return {"ok": false, "error": "B entry can only be authorized after a valid A Commitment"}
	_holdout_entry_authorized = true
	return {"ok": true}

func has_holdout_entry_authorization() -> bool:
	return _holdout_entry_authorized

func consume_holdout_entry_authorization() -> bool:
	if not _holdout_entry_authorized:
		return false
	_holdout_entry_authorized = false
	return true

func get_event_producer() -> Variant:
	if coordinator == null or not coordinator.is_recording():
		return null
	return coordinator.event_producer

func is_recording() -> bool:
	return coordinator != null and coordinator.is_recording()

func elapsed_ms() -> int:
	if not is_recording() or _started_at_usec <= 0:
		return 0
	var elapsed := int((Time.get_ticks_usec() - _started_at_usec) / 1000)
	if coordinator != null and coordinator.recording_session != null and coordinator.recording_session.is_recording():
		var recorder = coordinator.recording_session._recorder
		if recorder != null:
			elapsed = maxi(elapsed, int(recorder.get_last_elapsed_ms()))
	return elapsed

func record_model_commitment(payload: Dictionary) -> Dictionary:
	if coordinator == null:
		return {"valid": false, "errors": ["no experiment session exists"], "event": {}}
	return coordinator.record_model_commitment(payload, elapsed_ms())

func reveal_b() -> Dictionary:
	if coordinator == null:
		return {"valid": false, "errors": ["no experiment session exists"], "event": {}}
	return coordinator.reveal_b(elapsed_ms())

func commit_forecast(forecasts: Dictionary) -> Dictionary:
	if coordinator == null:
		return {"valid": false, "errors": ["no experiment session exists"], "event": {}}
	return coordinator.commit_forecast(forecasts, elapsed_ms())

func begin_holdout_transfer() -> Dictionary:
	if coordinator == null:
		return {"valid": false, "errors": ["no experiment session exists"], "event": {}}
	return coordinator.begin_holdout_transfer(elapsed_ms())

func record_post_feedback_belief_revision(observation_sequences: Array, revised_model: Dictionary) -> Dictionary:
	if not is_recording() or coordinator.recording_session == null:
		return {"valid": false, "errors": ["belief revision requires an active experiment recording"], "event": {}}
	var recorder = coordinator.recording_session._recorder
	if recorder == null:
		return {"valid": false, "errors": ["belief revision recorder is unavailable"], "event": {}}
	return recorder.append_belief_revision(elapsed_ms(), observation_sequences, revised_model)

func finish() -> Dictionary:
	if coordinator == null:
		return {"ok": false, "error": "no experiment session exists"}
	var result: Dictionary = coordinator.finish(elapsed_ms())
	if result.get("ok", false):
		_completed_recorder = result.get("recorder")
		_holdout_entry_authorized = false
		_started_at_usec = 0
	return result

func fail() -> Dictionary:
	if coordinator == null or not is_recording():
		return {"ok": false, "error": "no active experiment session"}
	var result: Dictionary = coordinator.fail(elapsed_ms())
	if result.get("ok", false):
		_completed_recorder = result.get("recorder")
		_holdout_entry_authorized = false
		_started_at_usec = 0
	return result

func abandon() -> Dictionary:
	if not is_recording():
		return {"ok": false, "error": "no active experiment session"}
	var result: Dictionary = coordinator.abandon(elapsed_ms())
	if result.get("ok", false):
		_completed_recorder = result.get("recorder")
		_holdout_entry_authorized = false
		_started_at_usec = 0
	return result

func save_completed_trace(export_consent: bool) -> Dictionary:
	if is_recording():
		return {"ok": false, "error": "active sessions cannot be exported"}
	if _completed_recorder == null:
		return {"ok": false, "error": "no completed or terminal trace is available"}
	return _trace_store.call("save_trace", _completed_recorder, export_consent)

func load_saved_trace(session_id: String) -> Dictionary:
	return _trace_store.call("load_trace", session_id)

func reset_session() -> Dictionary:
	if is_recording():
		return {"ok": false, "error": "an active experiment session cannot be reset"}
	coordinator = null
	_completed_recorder = null
	_holdout_entry_authorized = false
	_started_at_usec = 0
	return {"ok": true}
