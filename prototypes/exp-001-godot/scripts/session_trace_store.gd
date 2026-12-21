class_name SessionTraceStore
extends RefCounted

const SessionEventRecorder = preload("res://scripts/session_event_recorder.gd")
const LocalTraceFileSystem = preload("res://scripts/local_trace_file_system.gd")
const STORAGE_DIR := "user://session_traces"
const MAX_TRACE_BYTES := 1048576
const MAX_TRACE_ENTRIES := 500
const MAX_TRACE_TOTAL_BYTES := 16777216

var _fs: RefCounted

func _init(file_system: RefCounted = null) -> void:
	_fs = file_system if file_system != null else LocalTraceFileSystem.new()

func save_trace(recorder: RefCounted, consent_granted: bool) -> Dictionary:
	if not consent_granted:
		return {"ok": false, "error": "explicit consent is required"}
	if recorder == null or not recorder is SessionEventRecorder:
		return {"ok": false, "error": "a SessionEventRecorder is required"}
	if not _valid_session_id(recorder.session_id):
		return {"ok": false, "error": "session id contains unsupported characters"}
	var serialized: String = recorder.to_json()
	if serialized.to_utf8_buffer().size() > MAX_TRACE_BYTES:
		return {"ok": false, "error": "trace exceeds size limit"}
	if not _fs.call("ensure_directory", STORAGE_DIR):
		return {"ok": false, "error": "storage directory could not be created"}

	var final_path := _final_path(recorder.session_id)
	var temp_path := final_path + ".tmp"
	var backup_path := final_path + ".bak"
	if _fs.call("exists", temp_path) and not _fs.call("remove_file", temp_path):
		return {"ok": false, "error": "stale temporary file could not be removed"}
	if _fs.call("exists", backup_path):
		return {"ok": false, "error": "recovery backup exists; manual recovery is required"}
	if not _fs.call("write_text", temp_path, serialized):
		_remove_if_present(temp_path)
		return {"ok": false, "error": "temporary trace write failed"}

	var staged: Dictionary = _fs.call("read_text", temp_path)
	if not staged.get("ok", false):
		_remove_if_present(temp_path)
		return {"ok": false, "error": "temporary trace could not be read back"}
	var validator = SessionEventRecorder.new(recorder.session_id, recorder.phase)
	var validation: Dictionary = validator.load_json(str(staged.get("text", "")))
	if not validation.get("valid", false) or validator.get_events() != recorder.get_events():
		_remove_if_present(temp_path)
		return {"ok": false, "error": "staged trace failed round-trip validation"}

	var had_previous: bool = _fs.call("exists", final_path)
	if had_previous and not _fs.call("rename_file", final_path, backup_path):
		_remove_if_present(temp_path)
		return {"ok": false, "error": "existing trace could not be protected"}
	if not _fs.call("rename_file", temp_path, final_path):
		var restored := true
		if had_previous:
			restored = _fs.call("rename_file", backup_path, final_path)
		_remove_if_present(temp_path)
		return {"ok": false, "error": "staged trace replacement failed", "previous_restored": restored}
	if had_previous and not _fs.call("remove_file", backup_path):
		return {"ok": true, "warning": "new trace saved; previous backup remains at recovery path"}
	return {"ok": true, "path": final_path}

func load_trace(session_id: String, phase: String = "") -> Dictionary:
	if not _valid_session_id(session_id):
		return {"ok": false, "error": "session id contains unsupported characters"}
	var path := _final_path(session_id)
	var read_result: Dictionary = _fs.call("read_text", path)
	if not read_result.get("ok", false):
		return {"ok": false, "error": "saved trace could not be read"}
	var serialized := str(read_result.get("text", ""))
	if serialized.to_utf8_buffer().size() > MAX_TRACE_BYTES:
		return {"ok": false, "error": "saved trace exceeds size limit"}
	var envelope = JSON.parse_string(serialized)
	if not envelope is Dictionary:
		return {"ok": false, "error": "saved trace failed validation", "details": ["invalid serialized session envelope"]}
	var resolved_phase := phase
	if resolved_phase.is_empty():
		resolved_phase = str(envelope.get("phase", ""))
	if not SessionEventRecorder.PHASES.has(resolved_phase):
		return {"ok": false, "error": "saved trace has an unknown phase"}
	var recorder = SessionEventRecorder.new(session_id, resolved_phase)
	var validation: Dictionary = recorder.load_json(serialized)
	if not validation.get("valid", false):
		return {"ok": false, "error": "saved trace failed validation", "details": validation.get("errors", [])}
	return {"ok": true, "recorder": recorder}

func list_traces() -> Dictionary:
	if not _fs.call("ensure_directory", STORAGE_DIR):
		return {"ok": false, "error": "storage directory could not be prepared"}
	var listing: Dictionary = _fs.call("list_files", STORAGE_DIR)
	if not listing.get("ok", false) or not listing.get("entries") is Array:
		return {"ok": false, "error": "trace directory could not be listed"}
	if listing.get("truncated", false) or listing["entries"].size() > MAX_TRACE_ENTRIES:
		return {"ok": false, "error": "trace directory exceeds listing limit", "limit": MAX_TRACE_ENTRIES}
	var filenames: Array = listing["entries"].duplicate()
	filenames.sort()
	var traces: Array[Dictionary] = []
	var invalid: Array[Dictionary] = []
	var candidates: Array[Dictionary] = []
	var total_candidate_bytes := 0

	# Preflight every eligible file size before reading or parsing any candidate.
	# This makes the aggregate budget an actual I/O budget, not merely a late
	# rejection after up to MAX_TRACE_TOTAL_BYTES have already been parsed.
	for raw_name in filenames:
		if not raw_name is String:
			continue
		var filename: String = raw_name
		if not filename.ends_with(".json"):
			continue
		var session_id := filename.substr(0, filename.length() - 5)
		if not _valid_session_id(session_id):
			continue
		var path := _final_path(session_id)
		var size: int = _fs.call("file_size", path)
		if size < 0:
			invalid.append({"filename": filename, "reason": "file size could not be read"})
			continue
		if size > MAX_TRACE_BYTES:
			invalid.append({"filename": filename, "reason": "trace exceeds size limit"})
			continue
		if total_candidate_bytes + size > MAX_TRACE_TOTAL_BYTES:
			return {"ok": false, "error": "trace directory exceeds aggregate scan byte limit", "limit_bytes": MAX_TRACE_TOTAL_BYTES, "observed_bytes": total_candidate_bytes + size}
		total_candidate_bytes += size
		candidates.append({"filename": filename, "session_id": session_id})

	for candidate in candidates:
		var filename: String = candidate["filename"]
		var session_id: String = candidate["session_id"]
		var loaded: Dictionary = load_trace(session_id)
		if not loaded.get("ok", false):
			invalid.append({"filename": filename, "reason": str(loaded.get("error", "trace validation failed"))})
			continue
		var recorder: SessionEventRecorder = loaded["recorder"]
		var events: Array[Dictionary] = recorder.get_events()
		var duration_ms := 0
		if not events.is_empty():
			duration_ms = int(events[-1].get("elapsed_ms", 0))
		traces.append({
			"session_id": session_id,
			"phase": recorder.phase,
			"event_count": events.size(),
			"duration_ms": duration_ms
		})
	return {"ok": true, "traces": traces, "invalid": invalid}

func export_trace(recorder: RefCounted, consent_granted: bool) -> Dictionary:
	if not consent_granted:
		return {"ok": false, "error": "explicit export consent is required"}
	if recorder == null or not recorder is SessionEventRecorder:
		return {"ok": false, "error": "a SessionEventRecorder is required"}
	if not _valid_session_id(recorder.session_id):
		return {"ok": false, "error": "session id contains unsupported characters"}
	var serialized: String = recorder.to_json()
	if serialized.to_utf8_buffer().size() > MAX_TRACE_BYTES:
		return {"ok": false, "error": "trace exceeds size limit"}
	var validator = SessionEventRecorder.new(recorder.session_id, recorder.phase)
	var validation: Dictionary = validator.load_json(serialized)
	if not validation.get("valid", false) or validator.get_events() != recorder.get_events():
		return {"ok": false, "error": "trace failed export validation"}
	return {"ok": true, "content": serialized, "file_name": recorder.session_id + ".json", "mime_type": "application/json"}

func delete_trace(session_id: String, consent_granted: bool) -> Dictionary:
	if not consent_granted:
		return {"ok": false, "error": "explicit deletion consent is required"}
	if not _valid_session_id(session_id):
		return {"ok": false, "error": "session id contains unsupported characters"}
	var final_path := _final_path(session_id)
	var paths := [final_path, final_path + ".tmp", final_path + ".bak"]
	var failed_paths: Array[String] = []
	for path in paths:
		if _fs.call("exists", path) and not _fs.call("remove_file", path):
			failed_paths.append(path)
	var remaining: Array[String] = []
	for path in paths:
		if _fs.call("exists", path):
			remaining.append(path)
	if not remaining.is_empty():
		return {"ok": false, "error": "one or more trace files remain", "remaining_paths": remaining, "failed_paths": failed_paths}
	return {"ok": true, "deleted_paths": paths}

func _final_path(session_id: String) -> String:
	return STORAGE_DIR + "/" + session_id + ".json"

func _valid_session_id(session_id: String) -> bool:
	if session_id.is_empty() or session_id.length() > 64:
		return false
	for character in session_id:
		var code := character.unicode_at(0)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 45 or code == 95):
			return false
	return true

func _remove_if_present(path: String) -> void:
	if _fs.call("exists", path):
		_fs.call("remove_file", path)
