class_name SessionRecordingSession
extends RefCounted

const SessionEventRecorder = preload("res://scripts/session_event_recorder.gd")

var _recorder: RefCounted
var _active := false

func start(recording_consent: bool, session_id: String, phase: String, start_payload: Dictionary, protocol_profile: String = "generic_v1") -> Dictionary:
	if _active:
		return {"ok": false, "error": "a recording session is already active"}
	if not recording_consent:
		return {"ok": false, "error": "explicit recording consent is required"}
	if session_id.strip_edges().is_empty():
		return {"ok": false, "error": "session id is required"}
	var candidate = SessionEventRecorder.new(session_id, phase, protocol_profile)
	var started: Dictionary = candidate.append_event("session_started", 0, start_payload)
	if not started.get("valid", false):
		return {"ok": false, "error": "session could not be initialized", "details": started.get("errors", [])}
	_recorder = candidate
	_active = true
	return {"ok": true}

func record_event(event_type: String, elapsed_ms: int, payload: Dictionary) -> Dictionary:
	if not _active or _recorder == null:
		return {"valid": false, "errors": ["recording consent is not active"], "event": {}}
	return _recorder.append_event(event_type, elapsed_ms, payload)

func transition_phase(to_phase: String, elapsed_ms: int) -> Dictionary:
	if not _active or _recorder == null:
		return {"valid": false, "errors": ["recording consent is not active"], "event": {}}
	return _recorder.transition_phase(to_phase, elapsed_ms)

func finish(outcome: String = "completed", elapsed_ms: int = -1) -> Dictionary:
	if not _active or _recorder == null:
		return {"ok": false, "error": "no active recording session"}
	var finish_elapsed_ms := elapsed_ms
	if finish_elapsed_ms < 0:
		finish_elapsed_ms = _recorder.get_last_elapsed_ms()
	var terminal: Dictionary = _recorder.append_event("session_ended", finish_elapsed_ms, {"outcome": outcome})
	if not terminal.get("valid", false):
		return {"ok": false, "error": "terminal outcome could not be recorded", "details": terminal.get("errors", [])}
	var completed: RefCounted = _recorder
	_recorder = null
	_active = false
	return {"ok": true, "recorder": completed, "outcome": outcome}

func is_recording() -> bool:
	return _active and _recorder != null
