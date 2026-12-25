class_name ExperimentSessionCoordinator
extends RefCounted

const SessionRecordingSession = preload("res://scripts/session_recording_session.gd")
const ParticipantEventProducer = preload("res://scripts/participant_event_producer.gd")

const PROFILE := "a_to_b_transfer_v1"

var recording_session: SessionRecordingSession
var event_producer: ParticipantEventProducer
var state := "awaiting_consent"
var consent_decided := false
var model_committed := false
var b_revealed := false
var forecast_committed := false

func decide_recording_consent(consent: bool, session_id: String, start_payload: Dictionary) -> Dictionary:
	if consent_decided:
		return {"ok": false, "error": "recording consent has already been decided"}
	consent_decided = true
	if not consent:
		state = "declined"
		return {"ok": false, "error": "recording consent was declined"}
	var candidate := SessionRecordingSession.new()
	var started: Dictionary = candidate.start(
		true, session_id, "unprompted_exploration", start_payload, PROFILE
	)
	if not started.get("ok", false):
		state = "failed"
		return started
	recording_session = candidate
	event_producer = ParticipantEventProducer.new(candidate)
	state = "exploring"
	return {"ok": true, "state": state}

func record_model_commitment(payload: Dictionary, elapsed_ms: int) -> Dictionary:
	if state != "exploring" or recording_session == null:
		return {"valid": false, "errors": ["model commitment is only available during A exploration"], "event": {}}
	var result: Dictionary = recording_session.record_event("model_committed", elapsed_ms, payload)
	if result.get("valid", false):
		model_committed = true
	return result

func reveal_b(elapsed_ms: int) -> Dictionary:
	if state != "exploring" or not model_committed or b_revealed:
		return {"valid": false, "errors": ["B remains locked until a valid model commitment"], "event": {}}
	var result: Dictionary = recording_session.transition_phase("forecast_trial", elapsed_ms)
	if result.get("valid", false):
		b_revealed = true
		state = "forecast"
	return result

func commit_forecast(forecasts: Dictionary, elapsed_ms: int) -> Dictionary:
	if state != "forecast" or not b_revealed or forecast_committed or recording_session == null:
		return {"valid": false, "errors": ["a forecast can only be committed once during the B forecast phase"], "event": {}}
	var result: Dictionary = recording_session.record_event("forecast_committed", elapsed_ms, {"forecasts": forecasts})
	if result.get("valid", false):
		forecast_committed = true
	return result

func begin_holdout_transfer(elapsed_ms: int) -> Dictionary:
	if state != "forecast" or not b_revealed or not forecast_committed:
		return {"valid": false, "errors": ["holdout transfer requires a committed B forecast"], "event": {}}
	var result: Dictionary = recording_session.transition_phase("holdout_transfer", elapsed_ms)
	if result.get("valid", false):
		state = "transfer"
	return result

func finish(elapsed_ms: int = -1) -> Dictionary:
	if state != "transfer":
		return {"ok": false, "error": "successful completion requires the holdout transfer phase"}
	if recording_session == null or not recording_session.is_recording():
		return {"ok": false, "error": "no active experiment recording"}
	var result: Dictionary = recording_session.finish("completed", elapsed_ms)
	if result.get("ok", false):
		state = "completed"
	return result

func abandon(elapsed_ms: int = -1) -> Dictionary:
	if recording_session == null or not recording_session.is_recording():
		return {"ok": false, "error": "no active experiment recording"}
	var result: Dictionary = recording_session.finish("abandoned", elapsed_ms)
	if result.get("ok", false):
		state = "abandoned"
	return result

func fail(elapsed_ms: int = -1) -> Dictionary:
	if recording_session == null or not recording_session.is_recording():
		return {"ok": false, "error": "no active experiment recording"}
	var result: Dictionary = recording_session.finish("failed", elapsed_ms)
	if result.get("ok", false):
		state = "failed"
	return result

func is_recording() -> bool:
	return recording_session != null and recording_session.is_recording()
