extends Node

const Coordinator = preload("res://scripts/experiment_session_coordinator.gd")

var coordinator: RefCounted
var _started_at_usec := 0

func begin_recording(consent: bool, session_id: String, start_payload: Dictionary) -> Dictionary:
	if coordinator != null:
		return {"ok": false, "error": "an experiment session decision already exists"}
	var candidate = Coordinator.new()
	var result: Dictionary = candidate.decide_recording_consent(consent, session_id, start_payload)
	coordinator = candidate
	if result.get("ok", false):
		_started_at_usec = Time.get_ticks_usec()
	return result

func get_event_producer() -> RefCounted:
	if coordinator == null or not coordinator.is_recording():
		return null
	return coordinator.event_producer

func is_recording() -> bool:
	return coordinator != null and coordinator.is_recording()

func elapsed_ms() -> int:
	if not is_recording() or _started_at_usec <= 0:
		return 0
	return int((Time.get_ticks_usec() - _started_at_usec) / 1000)

func abandon() -> Dictionary:
	if not is_recording():
		return {"ok": false, "error": "no active experiment session"}
	var result: Dictionary = coordinator.abandon(elapsed_ms())
	if result.get("ok", false):
		_started_at_usec = 0
	return result

func reset_session() -> Dictionary:
	if is_recording():
		return {"ok": false, "error": "an active experiment session cannot be reset"}
	coordinator = null
	_started_at_usec = 0
	return {"ok": true}
