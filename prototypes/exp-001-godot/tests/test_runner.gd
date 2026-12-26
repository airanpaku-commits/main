extends SceneTree

const WorldState = preload("res://scripts/world_state.gd")
const InteractionProposal = preload("res://scripts/interaction_proposal.gd")
const MockInteractionResolver = preload("res://scripts/mock_interaction_resolver.gd")
const MatchedTrialRunner = preload("res://scripts/matched_trial_runner.gd")
const VibrationModel = preload("res://scripts/vibration_model.gd")
const VibrationExperiment = preload("res://scripts/vibration_experiment.gd")
const PredictionTrial = preload("res://scripts/prediction_trial.gd")
const TopologyGraph = preload("res://scripts/topology_graph.gd")
const PortTopologyGraph = preload("res://scripts/port_topology_graph.gd")
const PortVibrationAdapter = preload("res://scripts/port_vibration_adapter.gd")
const CableInteractionController = preload("res://scripts/cable_interaction_controller.gd")
const SessionEventRecorder = preload("res://scripts/session_event_recorder.gd")
const SessionTraceStore = preload("res://scripts/session_trace_store.gd")
const SessionRecordingSession = preload("res://scripts/session_recording_session.gd")
const ExperimentSessionCoordinator = preload("res://scripts/experiment_session_coordinator.gd")
const ExperimentSessionOwner = preload("res://scripts/experiment_session_owner.gd")
const ParticipantEventProducer = preload("res://scripts/participant_event_producer.gd")
const SpatialRoomParticipantAdapter = preload("res://scripts/spatial_room_participant_adapter.gd")
const SpatialRoom = preload("res://scripts/spatial_room.gd")
const HeldOutTransferFixture = preload("res://scripts/held_out_transfer_fixture.gd")
const HeldOutRoom = preload("res://scripts/held_out_room.gd")
const ParticipantProjection = preload("res://scripts/participant_projection.gd")
const ParticipantProjectionFingerprint = preload("res://scripts/participant_projection_fingerprint.gd")
const ParticipantObservationPresentation = preload("res://scripts/participant_observation_presentation.gd")

var passed := 0
var failed := 0

class MemoryTraceFileSystem extends RefCounted:
	var files: Dictionary = {}
	var fail_write := false
	var fail_read := false
	var read_count := 0
	var fail_read_path := ""
	var fail_list := false
	var fail_rename_source_suffix := ""
	var fail_remove_path := ""
	func ensure_directory(_path: String) -> bool:
		return true
	func write_text(path: String, content: String) -> bool:
		if fail_write:
			return false
		files[path] = content
		return true
	func read_text(path: String) -> Dictionary:
		read_count += 1
		if fail_read or path == fail_read_path or not files.has(path):
			return {"ok": false, "text": ""}
		return {"ok": true, "text": files[path]}
	func rename_file(source: String, destination: String) -> bool:
		if fail_rename_source_suffix != "" and source.ends_with(fail_rename_source_suffix):
			return false
		if not files.has(source) or files.has(destination):
			return false
		files[destination] = files[source]
		files.erase(source)
		return true
	func remove_file(path: String) -> bool:
		if fail_remove_path != "" and path == fail_remove_path:
			return false
		if not files.has(path):
			return false
		files.erase(path)
		return true
	func exists(path: String) -> bool:
		return files.has(path)
	func list_files(directory: String) -> Dictionary:
		if fail_list:
			return {"ok": false, "entries": []}
		var prefix := directory + "/"
		var entries: Array[String] = []
		for path in files.keys():
			var candidate := str(path)
			if candidate.begins_with(prefix):
				var name := candidate.substr(prefix.length())
				if not name.contains("/"):
					entries.append(name)
		return {"ok": true, "entries": entries, "truncated": entries.size() > SessionTraceStore.MAX_TRACE_ENTRIES}
	func file_size(path: String) -> int:
		if not files.has(path):
			return -1
		return str(files[path]).to_utf8_buffer().size()

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	await _test_main_scene_starts()
	_test_water_then_battery_interaction()
	_test_water_is_consumed_and_cannot_be_reused()
	_test_rope_and_wood_interaction()
	_test_snapshot_is_deep_copy()
	_test_world_deep_clone_preserves_baseline_and_isolation()
	_test_matched_trial_runner_isolates_intervention_arms()
	_test_blind_resolver_receives_only_public_trial_inputs()
	_test_blind_runner_rejects_evaluator_fields()
	_test_invalid_change_is_atomic()
	_test_rejects_invalid_values()
	_test_rejects_duplicate_property_changes()
	_test_unknown_action_is_recorded_without_state_change()
	_test_rejects_malformed_proposal_envelopes()
	_test_rejects_stale_proposals_and_replays()
	_test_resolver_is_deterministic_for_same_snapshot()
	_test_history_records_revision_and_changes()
	_test_data_driven_property_registration()
	_test_multistage_causal_chain_enables_new_action()
	_test_vibration_model_transfers_signal_through_connected_nodes()
	_test_vibration_model_respects_damping_and_frequency()
	_test_vibration_model_rejects_invalid_inputs()
	_test_vibration_model_parameter_identifiability_limits()
	_test_vibration_strike_produces_replayable_observation_trace()
	_test_prediction_trial_compares_forecasts()
	_test_prediction_trial_requires_complete_forecasts()
	_test_topology_graph_validates_generic_operations()
	_test_topology_graph_supports_two_distinct_goals()
	_test_physical_connection_is_reciprocal_and_single_identity()
	_test_port_topology_owns_endpoint_identity_and_internal_transfer()
	_test_cable_interaction_controller()
	_test_port_vibration_adapter_preserves_component_transfer()
	await _test_spatial_room_uses_one_authoritative_projection()
	await _test_spatial_room_consent_starts_owner()
	await _test_held_out_participant_definition_boundary()
	_test_held_out_topology_equivalence()
	_test_held_out_topology_behavior_equivalence()
	_test_held_out_topology_negative_intervention_equivalence()
	_test_held_out_transfer_topology()
	await _test_held_out_room_uses_shared_projection()
	await _test_held_out_room_recording_integration()
	await _test_participant_projection_is_allowlisted()
	_test_participant_projection_fingerprint_is_canonical()
	_test_participant_observation_presentation_is_safe()
	_test_rejects_non_finite_physics_values()
	_test_session_event_recorder_integrity()
	_test_schema_v5_protocol_commitment_and_v4_compatibility()
	_test_post_feedback_belief_revision()
	_test_a_to_b_forecast_gate_and_intervention_order()
	_test_terminal_review_uses_first_visible_observation()
	_test_evaluator_sentinel_excluded_from_terminal_and_export()
	_test_a_to_b_v2_legacy_attempt_stage()
	_test_session_trace_store_consent_round_trip_and_recovery()
	_test_session_trace_store_discovery_validation_and_ordering()
	_test_session_trace_store_aggregate_scan_budget()
	_test_session_recording_consent_gate()
	_test_session_recording_profile_lifecycle()
	_test_terminal_outcome_is_durable()
	_test_experiment_session_coordinator()
	await _test_commitment_room_and_injected_b_session()
	await _test_experiment_session_owner_persists_across_room_nodes()
	await _test_experiment_session_owner_export_consent_and_durable_save()
	await _test_experiment_session_owner_real_filesystem_round_trip()
	await _test_held_out_terminal_ui_export_callbacks()
	await _test_full_main_to_export_scene_flow()
	_test_participant_event_producer_allowlist()
	_test_belief_revision_layout_geometry()
	await _test_spatial_room_participant_endpoint_mapping()
	print("\nTEST SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)



func _test_held_out_room_recording_integration() -> void:
	var packed := load("res://scenes/held_out_room.tscn") as PackedScene
	if packed == null:
		_check(false, "recording integration scene loads")
		return
	var denied_room := packed.instantiate() as HeldOutRoom
	root.add_child(denied_room)
	await process_frame
	_check(denied_room.recording_session == null and not denied_room.recording_consent_decided, "Room waits for an explicit recording decision")
	_check(not denied_room.is_participant_topology_visible(), "Held-out topology stays hidden before the recording decision")
	denied_room.decline_recording_consent()
	_check(denied_room.is_participant_topology_visible(), "Standalone topology becomes visible after explicit no-recording decision")
	_check(denied_room.recording_session == null and denied_room.event_producer == null, "declining consent creates no recording session or producer")
	denied_room.queue_free()
	await process_frame
	var room := packed.instantiate() as HeldOutRoom
	root.add_child(room)
	await process_frame
	var consented: Dictionary = room.grant_recording_consent()
	_check(consented.get("ok", false) and room.recording_session.is_recording(), "affirmative Room consent starts the recording session")
	if not consented.get("ok", false):
		room.queue_free()
		await process_frame
		return
	room.drag_started_elapsed_ms = room._recording_elapsed_ms()
	var rejected_start_ms := room.drag_started_elapsed_ms
	var begin: Dictionary = room.controller.begin_hold("object_04", "port_02")
	var rejected: Dictionary = room.controller.release_on("object_04", "port_02")
	room.record_drag_resolution("object_04", "port_02", "object_04", "port_02", rejected, rejected_start_ms)
	_check(begin.get("valid", false) and rejected.get("resolution_outcome") == CableInteractionController.RESOLUTION_REJECTED, "Room records a rejected drag using the controller resolution")
	room.drag_started_elapsed_ms = room._recording_elapsed_ms()
	var accepted_start_ms := room.drag_started_elapsed_ms
	var accepted_begin: Dictionary = room.controller.begin_hold("object_04", "port_02")
	var accepted: Dictionary = room.controller.release_on("object_05", "contact")
	room.record_drag_resolution("object_04", "port_02", "object_05", "contact", accepted, accepted_start_ms)
	_check(accepted_begin.get("valid", false) and accepted.get("resolution_outcome") == CableInteractionController.RESOLUTION_ACCEPTED, "Room records a successful drag attachment")
	_check(accepted.get("valid", false), "accepted Room drag changes the authoritative topology")
	room._refresh_shared_state()
	room.drag_started_elapsed_ms = room._recording_elapsed_ms()
	var cancel_start_ms := room.drag_started_elapsed_ms
	var cancel_begin: Dictionary = room.controller.begin_hold("object_04", "port_01")
	var cancelled: Dictionary = room.controller.cancel_hold()
	room.record_drag_resolution("object_04", "port_01", "", "", cancelled, cancel_start_ms)
	_check(cancel_begin.get("valid", false) and cancelled.get("resolution_outcome") == CableInteractionController.RESOLUTION_CANCELLED, "Room records a cancelled drag distinctly")
	var strike_result: Dictionary = room.strike()
	_check(strike_result.get("valid", false), "consented Room still performs the participant strike")
	var recorder: SessionEventRecorder = room.recording_session._recorder
	var events: Array[Dictionary] = recorder.get_events()
	var attempts := 0
	var resolutions := 0
	var observations := 0
	for event in events:
		match str(event.get("event_type", "")):
			"action_attempted":
				attempts += 1
			"action_resolved":
				resolutions += 1
			"observation_exposed":
				observations += 1
				var payload: Dictionary = event.get("payload", {})
				_check(ParticipantEventProducer.ALLOWED_INTENSITIES.has(str(payload.get("content", ""))), "Room records only a displayed qualitative observation category")
	_check(attempts == 3 and resolutions == 3, "Room emits one attempt and one resolution for rejected, accepted and cancelled drags")
	var accepted_attempt: Dictionary = events[3] if events.size() > 3 else {}
	var accepted_payload: Dictionary = accepted_attempt.get("payload", {})
	_check(accepted_payload.get("source_endpoint", {}).get("port_id", "") == "port_02" and accepted_payload.get("target_endpoint", {}).get("port_id", "") == "contact", "Room trace preserves the exact dragged source and target ports")
	var cancelled_attempt: Dictionary = events[5] if events.size() > 5 else {}
	_check(cancelled_attempt.get("payload", {}).get("source_endpoint", {}).get("port_id", "") == "port_01" and not cancelled_attempt.get("payload", {}).has("target_endpoint"), "cancelled Room drag preserves source port without inventing a target")
	var first_attempt: Dictionary = events[1] if events.size() > 1 else {}
	_check(int(first_attempt.get("elapsed_ms", -1)) == rejected_start_ms, "Room timestamps the drag attempt at pickup rather than release")
	_check(observations > 0, "Room records qualitative observations shown by Strike")
	var serialized := recorder.to_json()
	_check(not serialized.contains("evaluator") and not serialized.contains("amplitude") and not serialized.contains("private-node"), "Room trace excludes evaluator and raw physics details")
	var restored := SessionEventRecorder.new(recorder.session_id, recorder.phase)
	var loaded: Dictionary = restored.load_json(serialized)
	_check(loaded.get("valid", false) and restored.get_events() == events, "Room-generated trace survives JSON round-trip")
	room.queue_free()
	await process_frame


func _test_belief_revision_layout_geometry() -> void:
	var viewports: Array[Vector2] = [
		Vector2(320, 240),
		Vector2(640, 480),
		Vector2(1024, 768),
		Vector2(1920, 1080),
		Vector2.ZERO
	]
	for viewport_size in viewports:
		var rect: Rect2 = HeldOutRoom.calculate_belief_revision_panel_rect(viewport_size)
		_check(rect.position.x >= 0.0 and rect.position.y >= 0.0, "revision panel remains inside viewport origin %s" % str(viewport_size))
		_check(rect.position.x + rect.size.x <= viewport_size.x and rect.position.y + rect.size.y <= viewport_size.y, "revision panel remains inside constrained viewport %s" % str(viewport_size))
		_check(rect.size.x <= 850.0 and rect.size.y <= 490.0, "revision panel respects desktop maximum size %s" % str(viewport_size))
		_check(rect.size.x >= 0.0 and rect.size.y >= 0.0, "revision panel geometry never becomes negative %s" % str(viewport_size))


func _test_participant_projection_fingerprint_is_canonical() -> void:
	var projection := {
		"valid": true,
		"revision": 3,
		"nodes": {
			"b": {"object_id": "object_02", "port_id": "port_01", "label": "B", "position": Vector2(2, 3)},
			"a": {"object_id": "object_01", "port_id": "contact", "label": "A", "position": Vector2(1, 2)}
		},
		"edges": [{"a": "a", "b": "b", "kind": "external"}]
	}
	var first: Dictionary = ParticipantProjectionFingerprint.build(projection)
	_check(first.get("valid", false), "participant projection fingerprint builds")
	var reordered := {
		"valid": true,
		"revision": 3,
		"nodes": {
			"a": projection["nodes"]["a"],
			"b": projection["nodes"]["b"]
		},
		"edges": [{"kind": "external", "b": "b", "a": "a"}],
		"evaluator_only_sentinel": "must-not-affect-participant-fingerprint"
	}
	var second: Dictionary = ParticipantProjectionFingerprint.build(reordered)
	_check(second.get("fingerprint", "") == first.get("fingerprint", ""), "fingerprint is independent of dictionary insertion order and evaluator-only outer fields")
	reordered["edges"] = [{"a": "b", "b": "a", "kind": "external"}]
	var reversed_edge: Dictionary = ParticipantProjectionFingerprint.build(reordered)
	_check(reversed_edge.get("fingerprint", "") == first.get("fingerprint", ""), "fingerprint is invariant to endpoint order of undirected edges")
	reordered["revision"] = 4
	var changed: Dictionary = ParticipantProjectionFingerprint.build(reordered)
	_check(changed.get("fingerprint", "") != first.get("fingerprint", ""), "fingerprint changes when participant revision changes")
	var invalid: Dictionary = ParticipantProjectionFingerprint.build({"valid": false})
	_check(not invalid.get("valid", true), "fingerprint rejects an invalid participant projection")


func _test_experiment_session_owner_persists_across_room_nodes() -> void:
	var owner := ExperimentSessionOwner.new()
	root.add_child(owner)
	var denied: Dictionary = owner.begin_recording(false, "owner-denied", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"
	})
	_check(not denied.get("ok", true) and not owner.is_recording(), "session owner creates no recorder after declined consent")
	_check(owner.get_event_producer() == null, "declined session owner exposes no participant producer")
	_check(owner.reset_session().get("ok", false), "session owner can reset a declined decision before a new experiment")

	var started: Dictionary = owner.begin_recording(true, "owner-persistent", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"
	})
	_check(started.get("ok", false) and owner.is_recording(), "session owner starts only after explicit consent")
	var producer_before: RefCounted = owner.get_event_producer()
	var room_a := Node.new()
	room_a.name = "SessionOwnerRoomA"
	owner.add_child(room_a)
	room_a.queue_free()
	await process_frame
	var room_b := Node.new()
	room_b.name = "SessionOwnerRoomB"
	owner.add_child(room_b)
	_check(owner.is_recording() and owner.get_event_producer() == producer_before, "same producer and recorder survive replacement of room nodes")
	_check(owner.get_parent() == root, "session owner remains outside replaceable room nodes")
	var abandoned: Dictionary = owner.abandon()
	_check(abandoned.get("ok", false) and not owner.is_recording(), "session owner persists an abandoned outcome")
	_check(owner.reset_session().get("ok", false), "session owner resets only after terminal closure")
	owner.queue_free()
	await process_frame


	var completion_owner := ExperimentSessionOwner.new()
	root.add_child(completion_owner)
	var completion_start: Dictionary = completion_owner.begin_recording(true, "owner-complete", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"
	})
	_check(completion_start.get("ok", false), "session owner starts a second isolated experiment after terminal reset")
	var committed: Dictionary = completion_owner.record_model_commitment({
		"causal_claim": "A connection transmits vibration",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection, the receiver remains unchanged"
	})
	_check(committed.get("valid", false), "session owner forwards participant commitment to its coordinator")
	_check(completion_owner.reveal_b().get("valid", false), "session owner exposes B only after commitment")
	_check(completion_owner.commit_forecast(_valid_a_to_b_forecasts()).get("valid", false), "session owner records the complete pre-feedback forecast")
	_check(completion_owner.begin_holdout_transfer().get("valid", false), "session owner enters the holdout transfer phase")
	var completed: Dictionary = completion_owner.finish()
	_check(completed.get("ok", false) and completed.get("recorder").get_terminal_outcome() == "completed", "session owner persists completed outcome through the full A-to-B lifecycle")
	completion_owner.queue_free()
	await process_frame


func _test_participant_event_producer_allowlist() -> void:
	var session := SessionRecordingSession.new()
	var started: Dictionary = session.start(true, "producer-test", "holdout_transfer", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "public-fixture"
	})
	_check(started.get("ok", false), "participant event producer test starts a consented session")
	if not started.get("ok", false):
		return
	var producer := ParticipantEventProducer.new(session)
	var attempt: Dictionary = producer.record_action_attempt("reattach_cable", ["object_04", "object_03"], 1)
	_check(attempt.get("valid", false), "producer accepts an allowlisted action with neutral object ids")
	var attempt_sequence := int(attempt.get("event", {}).get("sequence", -1))
	var resolved: Dictionary = producer.record_action_resolution(attempt_sequence, true, "none", 1, 2)
	_check(resolved.get("valid", false), "producer records an accepted action resolution")
	var observation: Dictionary = producer.record_observation_shown("object_03", "medium", 3)
	_check(observation.get("valid", false), "producer records an allowlisted qualitative observation")
	var endpoint_attempt: Dictionary = producer.record_action_attempt("reattach_cable", ["object_02", "object_03"], 4, {"object_id": "object_02", "port_id": "port_01"}, {"object_id": "object_03", "port_id": "contact"})
	_check(endpoint_attempt.get("valid", false), "producer records neutral source and target endpoint identities")
	var endpoint_payload: Dictionary = endpoint_attempt.get("event", {}).get("payload", {})
	_check(endpoint_payload.get("source_endpoint", {}).get("port_id", "") == "port_01" and endpoint_payload.get("target_endpoint", {}).get("port_id", "") == "contact", "producer preserves distinct source and target ports")
	_check(not producer.record_action_attempt("reattach_cable", ["object_02", "object_03"], 5, {"object_id": "object_02", "port_id": "end_a"}, {"object_id": "object_03", "port_id": "contact"}).get("valid", true), "producer rejects semantic or unknown source port ids")
	_check(not producer.record_action_attempt("reattach_cable", ["object_02", "object_03"], 6, {"object_id": "object_02", "port_id": "port_01"}, {"object_id": "object_03", "port_id": "port_02"}).get("valid", true), "producer rejects an unknown target port pair")
	var count_before: int = int(session.finish().get("recorder").get_events().size())
	_check(count_before == 6, "producer emits session start, action attempt, resolution, observation, endpoint attempt and terminal event")
	var invalid_session := SessionRecordingSession.new()
	invalid_session.start(true, "producer-invalid", "holdout_transfer", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "public-fixture"
	})
	var invalid_producer := ParticipantEventProducer.new(invalid_session)
	_check(not invalid_producer.record_action_attempt("reveal_target", ["object_03"], 1).get("valid", true), "producer rejects evaluator-semantic intent")
	_check(not invalid_producer.record_action_attempt("reattach_cable", ["suspended_plate"], 1).get("valid", true), "producer rejects semantic object identifiers")
	for object_id in ["object_06", "object_07", "object_08"]:
		_check(not invalid_producer.record_action_attempt("reattach_cable", [object_id], 1).get("valid", true), "producer rejects ids outside the participant projection vocabulary: " + object_id)
	_check(not invalid_producer.record_observation_shown("object_03", "target_reached", 1).get("valid", true), "producer rejects unrecognized observation content")
	_check(invalid_session.finish().get("recorder").get_events().size() == 2, "rejected producer inputs do not append participant events")
	var cancelled_session := SessionRecordingSession.new()
	cancelled_session.start(true, "producer-cancelled", "holdout_transfer", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "public-fixture"
	})
	var cancelled_producer := ParticipantEventProducer.new(cancelled_session)
	var cancelled_attempt: Dictionary = cancelled_producer.record_action_attempt("reattach_cable", ["object_04", "object_05"], 1)
	var cancelled_sequence := int(cancelled_attempt.get("event", {}).get("sequence", -1))
	var cancelled_resolution: Dictionary = cancelled_producer.record_action_resolution(cancelled_sequence, false, "cancelled", 0, 2)
	_check(cancelled_attempt.get("valid", false) and cancelled_resolution.get("valid", false), "producer records an explicitly cancelled cable attempt")
	var cancelled_events: Array[Dictionary] = cancelled_session.finish().get("recorder").get_events()
	_check(cancelled_events.size() == 4 and cancelled_events[2].get("payload", {}).get("rejection_category") == "cancelled", "cancelled drag remains distinguishable from rejected target")
	var denied_session := SessionRecordingSession.new()
	denied_session.start(false, "producer-denied", "holdout_transfer", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "public-fixture"
	})
	var denied_producer := ParticipantEventProducer.new(denied_session)
	_check(not denied_producer.record_action_attempt("strike", ["object_01"], 1).get("valid", true), "producer refuses capture without recording consent")



func _test_held_out_participant_definition_boundary() -> void:
	var definition: Dictionary = HeldOutTransferFixture.build_participant_definition()
	_check(definition.get("valid", false), "participant-only B definition builds")
	_check(definition.has("graph") and definition.has("physical_nodes") and definition.has("source_vertex"), "participant definition exposes only required runtime inputs")
	_check(not definition.has("target_component") and not definition.has("target_port") and not definition.has("decoy_vertex") and not definition.has("free_cable_component"), "participant definition omits evaluator-role and fixture-construction metadata")
	var evaluator_fixture: Dictionary = HeldOutTransferFixture.build()
	_check(evaluator_fixture.get("valid", false) and definition.get("graph") != evaluator_fixture.get("graph"), "participant graph is a separately constructed instance, not the evaluator graph")
	var participant_graph = definition.get("graph")
	_check(participant_graph.components.has("object_01") and participant_graph.components.has("object_05"), "participant graph uses neutral object identifiers")
	_check(not participant_graph.components.has("source_block") and not participant_graph.components.has("suspended_plate") and not participant_graph.components.has("decoy_resonator"), "participant graph contains no evaluator-semantic component identifiers")
	var room_scene := load("res://scenes/held_out_room.tscn") as PackedScene
	if room_scene == null:
		_check(false, "participant room scene loads for boundary regression")
		return
	var room := room_scene.instantiate() as HeldOutRoom
	root.add_child(room)
	await process_frame
	_check(room.fixture_source_vertex == str(definition["source_vertex"]), "held-out room obtains strike source through participant definition")
	_check(room.strike().get("valid", false), "participant-defined room remains playable")
	room.queue_free()
	await process_frame


func _test_held_out_topology_equivalence() -> void:
	var evaluator: Dictionary = HeldOutTransferFixture.build()
	var participant: Dictionary = HeldOutTransferFixture.build_participant_definition()
	if not evaluator.get("valid", false) or not participant.get("valid", false):
		_check(false, "evaluator and participant topology fixtures both build for equivalence")
		return
	var evaluator_graph = evaluator["graph"]
	var participant_graph = participant["graph"]
	var component_map := {
		"source_block": "object_01",
		"junction": "object_02",
		"decoy_resonator": "object_03",
		"transfer_cable": "object_04",
		"suspended_plate": "object_05"
	}
	var port_maps := {
		"source_block": {"contact": "contact"},
		"junction": {"source_contact": "port_01", "transfer_contact": "port_02", "decoy_contact": "port_03"},
		"decoy_resonator": {"contact": "contact"},
		"transfer_cable": {"end_a": "port_01", "end_b": "port_02"},
		"suspended_plate": {"contact": "contact"}
	}
	var components_equivalent: bool = evaluator_graph.components.size() == participant_graph.components.size()
	for evaluator_id in component_map:
		var participant_id: String = component_map[evaluator_id]
		var evaluator_component: Dictionary = evaluator_graph.components[evaluator_id]
		var participant_component: Dictionary = participant_graph.components.get(participant_id, {})
		if participant_component.is_empty() or evaluator_component["ports"].size() != participant_component.get("ports", {}).size():
			components_equivalent = false
			continue
		for evaluator_port_id in evaluator_component["ports"]:
			var participant_port_id: String = port_maps[evaluator_id].get(evaluator_port_id, "")
			var evaluator_port: Dictionary = evaluator_component["ports"][evaluator_port_id]
			var participant_port: Dictionary = participant_component["ports"].get(participant_port_id, {})
			if participant_port != evaluator_port:
				components_equivalent = false
			var evaluator_links: Array = evaluator_component["internal_links"]
			var participant_links: Array = participant_component.get("internal_links", [])
			if evaluator_links.size() != participant_links.size():
				components_equivalent = false
			else:
				for link_index in range(evaluator_links.size()):
					var evaluator_link: Dictionary = evaluator_links[link_index]
					var participant_link: Dictionary = participant_links[link_index]
					var mapped_a: String = port_maps[evaluator_id].get(evaluator_link["a"], "")
					var mapped_b: String = port_maps[evaluator_id].get(evaluator_link["b"], "")
					if participant_link.get("a") != mapped_a or participant_link.get("b") != mapped_b or not is_equal_approx(float(participant_link.get("coupling", -1.0)), float(evaluator_link["coupling"])):
						components_equivalent = false
	_check(components_equivalent, "participant component ports and internal links preserve evaluator topology under the explicit ID mapping")
	var attachments_equivalent: bool = evaluator_graph.attachments.size() == participant_graph.attachments.size()
	if attachments_equivalent:
		for index in range(evaluator_graph.attachments.size()):
			var source: Dictionary = evaluator_graph.attachments[index]
			var target: Dictionary = participant_graph.attachments[index]
			var expected_a_component: String = component_map[source["a_component"]]
			var expected_b_component: String = component_map[source["b_component"]]
			var expected_a_port: String = port_maps[source["a_component"]][source["a_port"]]
			var expected_b_port: String = port_maps[source["b_component"]][source["b_port"]]
			if target.get("a_component") != expected_a_component or target.get("a_port") != expected_a_port or target.get("b_component") != expected_b_component or target.get("b_port") != expected_b_port or not is_equal_approx(float(target.get("coupling", -1.0)), float(source["coupling"])):
				attachments_equivalent = false
	_check(attachments_equivalent, "participant external attachments preserve evaluator endpoints and coupling under the explicit ID mapping")
	_check(evaluator_graph.topology_projection()["edges"].size() == participant_graph.topology_projection()["edges"].size(), "participant and evaluator projections preserve the same edge count")
	_check(evaluator["physical_nodes"].size() == participant["physical_nodes"].size(), "participant and evaluator fixtures expose equal physical-node coverage")

func _test_held_out_topology_behavior_equivalence() -> void:
	var evaluator: Dictionary = HeldOutTransferFixture.build()
	var participant: Dictionary = HeldOutTransferFixture.build_participant_definition()
	if not evaluator.get("valid", false) or not participant.get("valid", false):
		_check(false, "both fixtures build for behavioral equivalence")
		return
	var evaluator_graph = evaluator["graph"]
	var participant_graph = participant["graph"]
	var evaluator_attach: Dictionary = evaluator_graph.attach_ports("transfer_cable", "end_b", "suspended_plate", "contact", 0.8)
	var participant_attach: Dictionary = participant_graph.attach_ports("object_04", "port_02", "object_05", "contact", 0.8)
	_check(evaluator_attach.get("valid", false) and participant_attach.get("valid", false), "mapped target intervention is accepted by both graphs")
	if not evaluator_attach.get("valid", false) or not participant_attach.get("valid", false):
		return
	var evaluator_input: Dictionary = PortVibrationAdapter.build(evaluator_graph.topology_projection(), evaluator["physical_nodes"])
	var participant_input: Dictionary = PortVibrationAdapter.build(participant_graph.topology_projection(), participant["physical_nodes"])
	_check(evaluator_input.get("valid", false) and participant_input.get("valid", false), "both intervened graphs adapt to the same vibration model")
	if not evaluator_input.get("valid", false) or not participant_input.get("valid", false):
		return
	var evaluator_result: Dictionary = VibrationExperiment.perform_strike(evaluator_input["nodes"], evaluator_input["edges"], JSON.stringify(["source_block", "contact"]), 1.0, 1.6)
	var participant_result: Dictionary = VibrationExperiment.perform_strike(participant_input["nodes"], participant_input["edges"], JSON.stringify(["object_01", "contact"]), 1.0, 1.6)
	_check(evaluator_result.get("valid", false) and participant_result.get("valid", false), "both mapped interventions produce valid deterministic strike results")
	if not evaluator_result.get("valid", false) or not participant_result.get("valid", false):
		return
	var participant_observations: Dictionary = {}
	for item in participant_result.get("observations", []):
		var observation: Dictionary = item
		participant_observations[str(observation.get("node_id", ""))] = observation
	var component_map := {"source_block": "object_01", "junction": "object_02", "decoy_resonator": "object_03", "transfer_cable": "object_04", "suspended_plate": "object_05"}
	var port_maps := {
		"source_block": {"contact": "contact"},
		"junction": {"source_contact": "port_01", "transfer_contact": "port_02", "decoy_contact": "port_03"},
		"decoy_resonator": {"contact": "contact"},
		"transfer_cable": {"end_a": "port_01", "end_b": "port_02"},
		"suspended_plate": {"contact": "contact"}
	}
	var equivalent: bool = evaluator_result.get("observations", []).size() == participant_observations.size()
	for item in evaluator_result.get("observations", []):
		var evaluator_observation: Dictionary = item
		var decoded: Variant = JSON.parse_string(str(evaluator_observation.get("node_id", "[]")))
		if typeof(decoded) != TYPE_ARRAY or decoded.size() != 2:
			equivalent = false
			continue
		var mapped_component: String = component_map.get(str(decoded[0]), "")
		var mapped_port: String = port_maps.get(str(decoded[0]), {}).get(str(decoded[1]), "")
		var mapped_id := JSON.stringify([mapped_component, mapped_port])
		var participant_observation: Dictionary = participant_observations.get(mapped_id, {})
		if participant_observation.is_empty() or bool(participant_observation.get("detected", false)) != bool(evaluator_observation.get("detected", false)) or str(participant_observation.get("intensity", "")) != str(evaluator_observation.get("intensity", "")):
			equivalent = false
	_check(equivalent, "mapped evaluator and participant fixtures produce identical per-port strike observations after the same intervention")


func _test_held_out_topology_negative_intervention_equivalence() -> void:
	var evaluator: Dictionary = HeldOutTransferFixture.build()
	var participant: Dictionary = HeldOutTransferFixture.build_participant_definition()
	if not evaluator.get("valid", false) or not participant.get("valid", false):
		_check(false, "both fixtures build for negative intervention equivalence")
		return
	var evaluator_graph = evaluator["graph"]
	var participant_graph = participant["graph"]
	var evaluator_before: Dictionary = evaluator_graph.snapshot()
	var participant_before: Dictionary = participant_graph.snapshot()
	# Both mapped source ports are already at capacity. The attempted attachment
	# must fail atomically and preserve each graph's full snapshot and revision.
	var evaluator_rejected: Dictionary = evaluator_graph.attach_ports(
		"transfer_cable", "end_b", "junction", "source_contact", 0.8
	)
	var participant_rejected: Dictionary = participant_graph.attach_ports(
		"object_04", "port_02", "object_02", "port_01", 0.8
	)
	_check(not evaluator_rejected.get("valid", true) and not participant_rejected.get("valid", true), "mapped full-port intervention is rejected by both fixtures")
	_check(evaluator_rejected.get("errors", []) == participant_rejected.get("errors", []), "mapped full-port intervention produces the same rejection category and diagnostic")
	_check(evaluator_graph.snapshot() == evaluator_before and participant_graph.snapshot() == participant_before, "rejected mapped interventions preserve both complete topology snapshots")
	_check(evaluator_graph.revision == int(evaluator_before.get("revision", -1)) and participant_graph.revision == int(participant_before.get("revision", -1)), "rejected mapped interventions do not advance either graph revision")


func _test_held_out_transfer_topology() -> void:
	var fixture: Dictionary = HeldOutTransferFixture.build()
	_check(fixture.get("valid", false), "held-out topology B builds from component and port data")
	if not fixture.get("valid", false):
		return
	var graph = fixture["graph"]
	var projection: Dictionary = graph.topology_projection()
	_check(projection.get("nodes", {}).size() == 8 and projection.get("edges", []).size() == 5, "held-out B has a distinct eight-port, five-link structure rather than A's four-port chain")
	_check(graph.components["junction"]["ports"].size() == 3, "held-out B includes a degree-three junction")
	_check(graph.attachments.size() == 3, "held-out B starts with source, decoy and second-cable attachments")
	var adapter: Dictionary = PortVibrationAdapter.build(projection, fixture["physical_nodes"])
	_check(adapter.get("valid", false), "held-out B converts through the same generic vibration adapter")
	if not adapter.get("valid", false):
		return
	var source_vertex := str(fixture["source_vertex"])
	var target_vertex := JSON.stringify([str(fixture["target_component"]), str(fixture["target_port"])])
	var decoy_vertex := str(fixture["decoy_vertex"])
	var before: Dictionary = VibrationExperiment.perform_strike(adapter["nodes"], adapter["edges"], source_vertex, 1.0, 1.6)
	var target_before := false
	var decoy_before := false
	for item in before.get("observations", []):
		if str(item.get("node_id", "")) == target_vertex:
			target_before = bool(item.get("detected", false))
		if str(item.get("node_id", "")) == decoy_vertex:
			decoy_before = bool(item.get("detected", false))
	_check(before.get("valid", false) and not target_before and not decoy_before, "unconnected target and visually plausible decoy both remain silent")
	var attached: Dictionary = graph.attach_ports(
		str(fixture["free_cable_component"]), str(fixture["free_cable_port"]),
		str(fixture["target_component"]), str(fixture["target_port"]), 0.8
	)
	_check(attached.get("valid", false), "generic port attachment completes the held-out target path")
	var after_projection: Dictionary = graph.topology_projection()
	var after_adapter: Dictionary = PortVibrationAdapter.build(after_projection, fixture["physical_nodes"])
	_check(after_adapter.get("valid", false), "same adapter accepts the changed held-out topology")
	if not after_adapter.get("valid", false):
		return
	var forward: Dictionary = VibrationExperiment.perform_strike(after_adapter["nodes"], after_adapter["edges"], source_vertex, 1.0, 1.6)
	var forward_target := false
	var forward_decoy := false
	for item in forward.get("observations", []):
		if str(item.get("node_id", "")) == target_vertex:
			forward_target = bool(item.get("detected", false))
		if str(item.get("node_id", "")) == decoy_vertex:
			forward_decoy = bool(item.get("detected", false))
	_check(forward.get("valid", false) and forward_target, "source-to-target response follows the player-created held-out path")
	_check(not forward_decoy, "isolated decoy remains silent after target path is completed")
	var reverse: Dictionary = VibrationExperiment.perform_strike(after_adapter["nodes"], after_adapter["edges"], target_vertex, 1.0, 1.6)
	var reverse_source := false
	for item in reverse.get("observations", []):
		if str(item.get("node_id", "")) == source_vertex:
			reverse_source = bool(item.get("detected", false))
	_check(reverse.get("valid", false) and reverse_source, "the held-out passive path also propagates in reverse")
	_check(projection.get("edges", []).size() == 5 and after_projection.get("edges", []).size() == 6, "the intervention adds exactly one external edge without changing component definitions")



func _test_held_out_room_uses_shared_projection() -> void:
	var packed := load("res://scenes/held_out_room.tscn") as PackedScene
	_check(packed != null, "held-out room scene resource loads")
	if packed == null:
		return
	var room := packed.instantiate() as HeldOutRoom
	root.add_child(room)
	await process_frame
	_check(room.graph != null and room.render_projection.get("nodes", {}).size() == 8, "held-out room renders the data-defined eight-port topology")
	_check(room.render_projection.get("edges", []).size() == 5, "held-out room starts with five internal/attached links")
	_check(room.vibration_input.get("valid", false), "held-out room builds the generic vibration adapter")
	_check(room.rendered_revision == room.graph.revision and room.adapted_revision == room.graph.revision, "held-out rendering and vibration share one graph revision")
	var initial := room.strike()
	var target_id := JSON.stringify(["object_05", "contact"])
	var decoy_id := JSON.stringify(["object_03", "contact"])
	var initial_target := false
	var initial_decoy := false
	for item in initial.get("observations", []):
		if str(item.get("node_id", "")) == target_id:
			initial_target = bool(item.get("detected", false))
		if str(item.get("node_id", "")) == decoy_id:
			initial_decoy = bool(item.get("detected", false))
	_check(initial.get("valid", false) and not initial_target and not initial_decoy, "target and decoy are initially silent")
	var attached := room.connect_transfer_endpoint("object_02", "port_03")
	_check(attached.get("valid", false), "generic controller accepts an alternate connection at the multi-capacity junction contact")
	_check(room.rendered_revision == room.graph.revision and room.adapted_revision == room.graph.revision, "held-out intervention refreshes both graph consumers")
	var alternate := room.strike()
	var alternate_target := false
	var alternate_decoy := false
	for item in alternate.get("observations", []):
		if str(item.get("node_id", "")) == target_id:
			alternate_target = bool(item.get("detected", false))
		if str(item.get("node_id", "")) == decoy_id:
			alternate_decoy = bool(item.get("detected", false))
	_check(alternate.get("valid", false) and not alternate_target and alternate_decoy, "alternate junction route activates the decoy while the held-out target stays silent")
	var target_attachment := room.connect_transfer_endpoint("object_05", "contact")
	_check(target_attachment.get("valid", false), "the same cable endpoint can be moved from the decoy route to the held-out target")
	_check(room.rendered_revision == room.graph.revision and room.adapted_revision == room.graph.revision, "re-attachment refreshes both graph consumers")
	var after := room.strike()
	var target_detected := false
	var decoy_after := false
	for item in after.get("observations", []):
		if str(item.get("node_id", "")) == target_id:
			target_detected = bool(item.get("detected", false))
		if str(item.get("node_id", "")) == decoy_id:
			decoy_after = bool(item.get("detected", false))
	_check(after.get("valid", false) and target_detected, "held-out room models target response after transfer")
	_check(not decoy_after, "decoy stops responding after the cable is moved to the held-out target")
	room.queue_free()
	await process_frame


func _test_spatial_room_uses_one_authoritative_projection() -> void:
	var room := SpatialRoom.new()
	root.add_child(room)
	await process_frame
	room.decline_recording_consent()
	_check(room.graph is PortTopologyGraph and room.graph.attachments.size() == 2, "spatial room starts with one port graph and two physical cable attachments")
	_check(room.vibration_input.get("valid", false), "spatial room builds vibration input from its graph projection")
	_check(room.rendered_revision == room.graph.revision and room.adapted_revision == room.graph.revision, "spatial rendering and vibration adapter share the authoritative graph revision")
	_check(room.render_projection.get("edges", []).size() == 3, "spatial room renders two attachments and the cable's internal transfer link")
	var moved: Dictionary = room.move_endpoint("cable", "end_b", "panel", "contact")
	_check(moved.get("valid", false), "spatial room moves a cable endpoint to a structurally separate panel")
	_check(room.rendered_revision == room.graph.revision and room.adapted_revision == room.graph.revision, "successful spatial intervention refreshes both consumers to the same revision")
	_check(room.render_projection == room.graph.topology_projection(), "rendered topology is the current authoritative graph projection")
	var observation: Dictionary = room.strike()
	var panel_id := JSON.stringify(["panel", "contact"])
	var panel_detected := false
	for item in observation.get("observations", []):
		if str(item.get("node_id", "")) == panel_id and bool(item.get("detected", false)):
			panel_detected = true
	_check(observation.get("valid", false) and panel_detected, "vibration observation follows the player-created cable path to the panel")
	_check(room.observation_text.contains("木製パネル"), "spatial room presents the observed panel response visibly")
	var touch_start := InputEventScreenTouch.new()
	touch_start.index = 0
	touch_start.position = room.port_positions[JSON.stringify(["cable", "end_b"])]
	touch_start.pressed = true
	room._unhandled_input(touch_start)
	var preview_revision: int = room.graph.revision
	room.update_drag_preview(room.port_positions[JSON.stringify(["receiver", "contact"])])
	_check(room.drag_preview_target.get("component_id", "") == "receiver" and room.graph.revision == preview_revision, "drag preview highlights a candidate without mutating topology")
	room.update_drag_preview(Vector2(-1000, -1000))
	_check(room.drag_preview_target.is_empty() and room.graph.revision == preview_revision, "drag preview clears when pointer leaves every target without mutating topology")
	room.update_drag_preview(room.port_positions[JSON.stringify(["receiver", "contact"])])
	var touch_end := InputEventScreenTouch.new()
	touch_end.index = 0
	touch_end.position = room.port_positions[JSON.stringify(["receiver", "contact"])]
	touch_end.pressed = false
	room._unhandled_input(touch_end)
	_check(room.controller.held_component_id == "" and room.graph.attachments.size() == 2, "touch release completes a cable endpoint interaction")
	var cancel_revision: int = room.graph.revision
	_check(room.controller.begin_hold("cable", "end_b").get("valid", false), "preview cancellation fixture holds the cable endpoint")
	room.update_drag_preview(room.port_positions[JSON.stringify(["panel", "contact"])])
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	room._unhandled_input(escape)
	_check(room.controller.held_component_id == "" and room.drag_preview_target.is_empty() and room.graph.revision == cancel_revision, "Escape clears drag preview and hold without mutating topology")
	var before_rejection: Dictionary = room.graph.snapshot()
	var rejected: Dictionary = room.move_endpoint("cable", "end_b", "metal", "contact")
	_check(not rejected.get("valid", true) and room.graph.snapshot() == before_rejection, "spatial room rejects a full target port without changing topology")
	room.queue_free()
	await process_frame

func _test_cable_interaction_controller() -> void:
	var graph := PortTopologyGraph.new()
	var cable := {"ports": {
		"end_a": {"compatibility_class": "vibration", "capacity": 2},
		"end_b": {"compatibility_class": "vibration", "capacity": 1}
	}, "internal_links": [{"a": "end_a", "b": "end_b", "coupling": 0.8}]}
	_check(graph.register_component("cable", cable).get("valid", false), "controller fixture registers cable")
	_check(graph.register_component("receiver_a", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 2}}}).get("valid", false), "controller fixture registers receiver A")
	_check(graph.register_component("receiver_b", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "controller fixture registers receiver B")
	_check(graph.register_component("receiver_c", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "controller fixture registers receiver C")
	_check(graph.register_component("fluid", {"ports": {"contact": {"compatibility_class": "fluid", "capacity": 1}}}).get("valid", false), "controller fixture registers incompatible target")
	var controller := CableInteractionController.new(graph)
	var before_hold := graph.snapshot()
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller begins holding exact cable endpoint")
	_check(graph.snapshot() == before_hold, "holding endpoint does not mutate topology")
	var cancelled := controller.cancel_hold()
	_check(cancelled.get("valid", false) and graph.snapshot() == before_hold, "cancel hold leaves topology unchanged")
	_check(cancelled.get("resolution_outcome") == "cancelled" and cancelled.get("rejection_category") == "cancelled", "controller exposes cancellation as a typed terminal outcome")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller can hold endpoint after cancel")
	var invalid_target := controller.release_on("receiver_a", "missing", 0.8)
	_check(invalid_target.get("resolution_outcome") == "rejected" and invalid_target.get("rejection_category") == "invalid_target", "controller classifies an unknown target port without parsing error text")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller can retry after invalid target")
	var attached := controller.release_on("receiver_a", "contact", 0.8)
	var connection_id := str(attached.get("attachment", {}).get("connection_id", ""))
	_check(attached.get("valid", false) and connection_id != "", "compatible release delegates and creates attachment")
	_check(attached.get("resolution_outcome") == "accepted" and attached.get("rejection_category") == "none", "controller classifies a successful release as accepted")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller can retry the same physical endpoint")
	var duplicate := controller.release_on("receiver_a", "contact", 0.8)
	_check(duplicate.get("resolution_outcome") == "rejected" and duplicate.get("rejection_category") == "occupied", "controller classifies duplicate physical attachment as occupied")
	_check(graph.attachments.size() == 1, "duplicate physical attachment does not mutate topology")
	_check(graph.revision == int(before_hold["revision"]) + 1, "successful release increments topology revision exactly once")
	var after_first := graph.snapshot()
	_check(controller.begin_hold("cable", "end_b").get("valid", false), "controller holds second physical cable end")
	var invalid := controller.release_on("fluid", "contact", 0.8)
	_check(not invalid.get("valid", true) and graph.snapshot() == after_first, "incompatible release is atomic")
	_check(invalid.get("resolution_outcome") == "rejected" and invalid.get("rejection_category") == "incompatible", "controller preserves the graph incompatibility category")
	_check(controller.begin_hold("cable", "end_b").get("valid", false), "controller recovers after invalid release")
	var second := controller.release_on("receiver_b", "contact", 0.8)
	_check(second.get("valid", false) and graph.attachments.size() == 2, "same generic controller attaches a second independent target")
	var before_move := graph.snapshot()
	var revision_before_move := graph.revision
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller holds an attached endpoint for same-target check")
	var no_op_move := controller.reattach_on(connection_id, "receiver_a", "contact")
	_check(no_op_move.get("valid", false) and no_op_move.get("unchanged", false) and graph.snapshot() == before_move, "reattaching to the same target is idempotent")
	_check(controller.begin_hold("cable", "end_b").get("valid", false), "controller can hold the other cable endpoint")
	var wrong_endpoint_move := controller.reattach_on(connection_id, "receiver_c", "contact")
	_check(not wrong_endpoint_move.get("valid", true) and graph.snapshot() == before_move, "reattachment rejects a held endpoint not belonging to the selected connection")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller reselects the endpoint after invalid identity")
	var full_target_move := controller.reattach_on(connection_id, "receiver_b", "contact")
	_check(not full_target_move.get("valid", true) and graph.snapshot() == before_move, "reattachment rejects a full target port without losing the old connection")
	_check(full_target_move.get("rejection_category") == "capacity", "controller exposes capacity rejection as a stable category")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller holds an already-attached cable end")
	var rejected_move := controller.reattach_on(connection_id, "fluid", "contact")
	_check(not rejected_move.get("valid", true) and graph.snapshot() == before_move, "incompatible reattachment preserves the old connection atomically")
	_check(rejected_move.get("rejection_category") == "incompatible", "reattachment keeps its typed incompatibility category")
	_check(controller.begin_hold("cable", "end_a").get("valid", false), "controller can retry after rejected reattachment")
	var moved := controller.reattach_on(connection_id, "receiver_c", "contact")
	_check(moved.get("valid", false), "compatible reattachment succeeds")
	_check(str(moved.get("attachment", {}).get("connection_id", "")) == connection_id, "reattachment preserves physical connection identity")
	_check(graph.revision == revision_before_move + 1, "successful reattachment increments revision exactly once")
	_check(str(moved.get("previous_attachment", {}).get("b_component", "")) == "receiver_a", "reattachment reports previous endpoint")
	_check(str(graph.attachments[0].get("b_component", "")) == "receiver_c", "reattachment replaces only the selected remote endpoint")
	_check(graph.components["cable"]["internal_links"].size() == 1 and graph.attachments.size() == 2, "reattachment preserves cable continuity and unrelated attachment")
	var before_detach := graph.snapshot()
	var detached := controller.detach(connection_id)
	_check(detached.get("valid", false) and graph.attachments.size() == 1, "controller detaches by exact connection identity")
	_check(graph.components["cable"]["internal_links"].size() == 1, "external detach preserves cable internal continuity")
	_check(str(graph.attachments[0]["connection_id"]) == str(second["attachment"]["connection_id"]), "unrelated attachment remains after exact detach")
	_check(before_detach["attachments"].size() == 2, "snapshot captures both external attachments before detach")
	var replay_graph := PortTopologyGraph.new()
	replay_graph.register_component("cable", cable)
	replay_graph.register_component("receiver_a", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}})
	var replay_controller := CableInteractionController.new(replay_graph)
	replay_controller.begin_hold("cable", "end_a")
	replay_controller.release_on("receiver_a", "contact", 0.8)
	var repeat_graph := PortTopologyGraph.new()
	repeat_graph.register_component("cable", cable)
	repeat_graph.register_component("receiver_a", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}})
	var repeat_controller := CableInteractionController.new(repeat_graph)
	repeat_controller.begin_hold("cable", "end_a")
	repeat_controller.release_on("receiver_a", "contact", 0.8)
	_check(replay_controller.snapshot() == repeat_controller.snapshot(), "identical controller event sequences produce identical snapshots")
	_check(not controller.detach("missing-connection").get("valid", true), "controller rejects unknown connection identity")


func _test_physical_connection_is_reciprocal_and_single_identity() -> void:
	var graph = TopologyGraph.new({"A": {"port_type": "vibration"}, "B": {"port_type": "vibration"}, "C": {"port_type": "vibration"}, "D": {"port_type": "vibration"}})
	var created: Dictionary = graph.connect_nodes("A", "B")
	var duplicate_reverse: Dictionary = graph.connect_nodes("B", "A")
	_check(created.get("valid", false), "physical edge is created")
	_check(not duplicate_reverse.get("valid", true), "reverse endpoint order is the same physical edge")
	_check(graph.edges.size() == 1 and graph.edges[0].has("a") and graph.edges[0].has("b"), "physical connection has one identity and two endpoints")
	_check(graph.connect_nodes("A", "C").get("valid", false), "endpoint accepts its second physical connection")
	_check(not graph.connect_nodes("A", "D").get("valid", true), "capacity counts physical connections at endpoints")
	# Keep the reciprocity fixture to exactly one A-B edge; the A-C edge above
	# exists only to verify endpoint capacity and references no vibration node.
	graph.disconnect_edge(str(graph.edges[1]["edge_id"]))
	var nodes := {"A": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}, "B": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}}
	var from_a: Dictionary = VibrationModel.propagate(nodes, graph.edges, "A", 1.0, 1.591549)
	var from_b: Dictionary = VibrationModel.propagate(nodes, graph.edges, "B", 1.0, 1.591549)
	_check(from_a.get("amplitudes", {}).has("B"), "passive edge transmits A to B")
	_check(from_b.get("amplitudes", {}).has("A"), "same passive edge transmits B to A")
	graph.disconnect_edge(str(created.get("edge", {}).get("edge_id", "")))
	var after_a: Dictionary = VibrationModel.propagate(nodes, graph.edges, "A", 1.0, 1.591549)
	var after_b: Dictionary = VibrationModel.propagate(nodes, graph.edges, "B", 1.0, 1.591549)
	_check(not after_a.get("amplitudes", {}).has("B") and not after_b.get("amplitudes", {}).has("A"), "disconnect stops propagation in both directions")

func _test_topology_graph_validates_generic_operations() -> void:
	var graph = TopologyGraph.new({
		"S": {"port_type": "vibration"},
		"A": {"port_type": "vibration"},
		"B": {"port_type": "vibration"},
		"D": {"port_type": "vibration"},
		"X": {"port_type": "fluid"}
	})
	var first: Dictionary = graph.connect_nodes("S", "A")
	_check(first.get("valid", false), "topology graph accepts compatible physical connection")
	var first_id: String = first.get("edge", {}).get("edge_id", "")
	_check(first_id == "edge-000001", "topology graph allocates stable graph-owned edge identity")
	var revision_before: int = graph.revision
	_check(not graph.connect_nodes("S", "S").get("valid", true), "topology graph rejects self connection")
	_check(not graph.connect_nodes("S", "A").get("valid", true), "topology graph rejects duplicate physical connection")
	_check(not graph.connect_nodes("S", "X").get("valid", true), "topology graph rejects incompatible ports")
	_check(not graph.disconnect_edge("missing-edge").get("valid", true), "topology graph rejects unknown edge identity")
	_check(graph.revision == revision_before and graph.edges.size() == 1, "rejected topology operations leave graph and revision unchanged")
	var second: Dictionary = graph.connect_nodes("S", "B")
	_check(second.get("valid", false), "topology graph accepts a second compatible target")
	var third: Dictionary = graph.connect_nodes("S", "D")
	_check(not third.get("valid", true), "topology graph enforces endpoint capacity")
	var removed: Dictionary = graph.disconnect_edge(first_id)
	_check(removed.get("valid", false), "topology graph disconnects by edge identity")
	var replacement: Dictionary = graph.connect_nodes("S", "A")
	_check(replacement.get("edge", {}).get("edge_id", "") == "edge-000003", "edge identities are not reused after removal")
	_check(graph.edges.size() == 2, "disconnect and reconnect preserve expected graph size")
	_check(not graph.connect_nodes("missing", "A").get("valid", true), "topology graph rejects unknown node references")
	var incoming_graph = TopologyGraph.new({"S": {"port_type": "vibration"}, "T": {"port_type": "vibration"}, "U": {"port_type": "vibration"}, "A": {"port_type": "vibration"}})
	_check(incoming_graph.connect_nodes("S", "A").get("valid", false) and incoming_graph.connect_nodes("T", "A").get("valid", false), "topology graph accepts up to two physical endpoint connections")
	_check(not incoming_graph.connect_nodes("U", "A").get("valid", true), "topology graph enforces physical endpoint capacity")
	var snapshot: Dictionary = graph.snapshot()
	snapshot["edges"].clear()
	_check(graph.edges.size() == 2, "topology graph snapshot is deeply isolated")


func _test_topology_graph_supports_two_distinct_goals() -> void:
	var node_definitions := {
		"S": {"port_type": "vibration"},
		"A": {"port_type": "vibration"},
		"B": {"port_type": "vibration"},
		"C": {"port_type": "vibration"}
	}
	var physical_nodes := {
		"S": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"A": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"B": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"C": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
	}
	var goal_one = TopologyGraph.new(node_definitions)
	var one_edge: Dictionary = goal_one.connect_nodes("S", "A")
	var one_result: Dictionary = VibrationExperiment.perform_strike(physical_nodes, goal_one.edges, "S", 1.0, 1.591549)
	_check(one_edge.get("valid", false) and one_result.get("valid", false), "goal one builds and evaluates through generic operations")
	_check(one_result.get("model_result", {}).get("amplitudes", {}).has("A"), "goal one delivers signal to receiver A")
	_check(not one_result.get("model_result", {}).get("amplitudes", {}).has("B") and not one_result.get("model_result", {}).get("amplitudes", {}).has("C"), "goal one leaves receivers B and C undetected")
	var goal_one_counterfactual = TopologyGraph.new(node_definitions)
	goal_one_counterfactual.connect_nodes("S", "A")
	var required_one_id: String = goal_one_counterfactual.edges[0]["edge_id"]
	goal_one_counterfactual.disconnect_edge(required_one_id)
	var removed_one: Dictionary = VibrationExperiment.perform_strike(physical_nodes, goal_one_counterfactual.edges, "S", 1.0, 1.591549)
	_check(not removed_one.get("model_result", {}).get("amplitudes", {}).has("A"), "goal one fails when its required edge is removed")
	var unrelated = TopologyGraph.new(node_definitions)
	unrelated.connect_nodes("S", "B")
	var unrelated_result: Dictionary = VibrationExperiment.perform_strike(physical_nodes, unrelated.edges, "S", 1.0, 1.591549)
	_check(not unrelated_result.get("model_result", {}).get("amplitudes", {}).has("A"), "unrelated receiver connection does not satisfy goal one")

	var goal_two = TopologyGraph.new(node_definitions)
	var to_a: Dictionary = goal_two.connect_nodes("S", "A")
	var to_c: Dictionary = goal_two.connect_nodes("S", "C")
	var two_result: Dictionary = VibrationExperiment.perform_strike(physical_nodes, goal_two.edges, "S", 1.0, 1.591549)
	_check(to_a.get("valid", false) and to_c.get("valid", false), "goal two uses the same generic connection operation twice")
	_check(two_result.get("model_result", {}).get("amplitudes", {}).has("A") and two_result.get("model_result", {}).get("amplitudes", {}).has("C"), "goal two delivers signal to A and C")
	_check(not two_result.get("model_result", {}).get("amplitudes", {}).has("B"), "goal two leaves receiver B undetected")
	var goal_two_counterfactual = TopologyGraph.new(node_definitions)
	goal_two_counterfactual.connect_nodes("S", "A")
	var required_c: Dictionary = goal_two_counterfactual.connect_nodes("S", "C")
	goal_two_counterfactual.disconnect_edge(str(required_c.get("edge", {}).get("edge_id", "")))
	var removed_two: Dictionary = VibrationExperiment.perform_strike(physical_nodes, goal_two_counterfactual.edges, "S", 1.0, 1.591549)
	_check(removed_two.get("model_result", {}).get("amplitudes", {}).has("A") and not removed_two.get("model_result", {}).get("amplitudes", {}).has("C"), "goal two loses its C requirement when the prerequisite edge is removed")
	_check(goal_one.edges.size() == 1 and goal_two.edges.size() == 2, "two distinct goal structures use no goal-specific operation")


func _test_prediction_trial_requires_complete_forecasts() -> void:
	var required := ["cable", "weight", "isolated"]
	var incomplete := {"cable": "弱い反応", "weight": "反応なし", "isolated": "未予測"}
	var rejected: Dictionary = PredictionTrial.validate_forecast_coverage(incomplete, required)
	_check(not rejected.get("valid", true), "prediction trial rejects an untouched default forecast")
	var complete := {"cable": "弱い反応", "weight": "反応なし", "isolated": "反応なし"}
	var accepted: Dictionary = PredictionTrial.validate_forecast_coverage(complete, required)
	_check(accepted.get("valid", false), "prediction trial accepts explicit forecasts for every target")
	var missing := {"cable": "弱い反応", "weight": "反応なし"}
	_check(not PredictionTrial.validate_forecast_coverage(missing, required).get("valid", true), "prediction trial rejects omitted targets")
	var extra := {"cable": "弱い反応", "weight": "反応なし", "isolated": "反応なし", "hidden": "反応なし"}
	_check(not PredictionTrial.validate_forecast_coverage(extra, required).get("valid", true), "prediction trial rejects unregistered targets")


func _test_prediction_trial_compares_forecasts() -> void:
	var forecasts := {"cable": "弱い反応", "weight": "反応なし", "isolated": "反応なし"}
	var observations := [{"node_id": "cable", "intensity": "low"}, {"node_id": "weight", "intensity": "none"}]
	var result: Dictionary = PredictionTrial.compare(forecasts, observations)
	_check(result["total"] == 3 and result["correct"] == 3, "forecast comparison counts matching and absent-node observations")
	forecasts["weight"] = "強い反応"
	result = PredictionTrial.compare(forecasts, observations)
	_check(result["correct"] == 2, "forecast comparison detects a mismatch")
	_check(result["items"][1]["actual"] == "反応なし", "forecast comparison records observed category")
	result = PredictionTrial.compare({}, observations)
	_check(result["total"] == 0 and result["correct"] == 0, "empty forecasts do not receive artificial accuracy")

func _test_main_scene_starts() -> void:
	var packed_scene = load("res://scenes/main.tscn") as PackedScene
	_check(packed_scene != null, "main scene resource loads")
	if packed_scene == null:
		return
	var instance = packed_scene.instantiate()
	root.add_child(instance)
	await process_frame
	_check(instance.get_child_count() > 0, "main scene initializes its UI")
	var spatial_button: Button = instance.get("spatial_room_button")
	_check(spatial_button != null and spatial_button.text.contains("空間実験を開く"), "main scene exposes the spatial experiment entry point")
	var held_out_button: Button = instance.get("held_out_room_button")
	_check(held_out_button != null and held_out_button.text.contains("B単独デモ") and held_out_button.text.contains("AのCommitment"), "main scene exposes the held-out topology B entry point")
	_check(instance.get("active_phase") == "unprompted_exploration", "main scene starts in unprompted exploration")
	var prediction_row: HBoxContainer = instance.get("prediction_row")
	var prediction_title: Label = instance.get("prediction_title")
	_check(prediction_row != null and not prediction_row.visible and not prediction_title.visible, "forecast inputs are hidden during unprompted exploration")
	instance.call("_on_strike")
	var exploration_trace: Array = instance.get("vibration_trace")
	_check(exploration_trace.size() == 1 and exploration_trace[0].get("phase") == "unprompted_exploration", "player can strike and observe without entering forecasts")
	_check(exploration_trace[0].get("predictions", {}).is_empty(), "exploration observations contain no fabricated forecasts")
	instance.call("_on_advance_to_forecast")
	_check(instance.get("active_phase") == "forecast_trial" and prediction_row.visible, "explicit phase boundary reveals forecast inputs")
	instance.call("_on_strike")
	_check(instance.get("vibration_trace").size() == 1, "forecast trial refuses a strike until all forecasts are deliberate")
	var selectors: Dictionary = instance.get("prediction_selectors")
	for selector in selectors.values():
		(selector as OptionButton).select(1)
	instance.call("_on_strike")
	var forecast_trace: Array = instance.get("vibration_trace")
	_check(forecast_trace.size() == 2 and forecast_trace[1].get("phase") == "forecast_trial", "forecast trial records a separate phase-tagged result")
	var graph: TopologyGraph = instance.get("vibration_graph")
	_check(graph != null and graph.edges.size() == 2, "main scene builds its physical topology through TopologyGraph")
	var initial_edges: Array = instance.get("vibration_edges")
	_check(initial_edges.size() == 2 and initial_edges.all(func(edge): return edge.has("a") and edge.has("b") and not edge.has("from") and not edge.has("to")), "main scene passes undirected physical edges to vibration model")
	_check(initial_edges.all(func(edge): return is_equal_approx(float(edge.get("coupling", -1.0)), 0.8)), "main scene preserves the previous cable coupling values")
	instance.call("_on_toggle_weight_connection")
	var disconnected_edges: Array = instance.get("vibration_edges")
	_check(graph.edges.size() == 1 and disconnected_edges.size() == 1, "main scene disconnect removes the physical edge from both traversal directions")
	instance.call("_on_toggle_weight_connection")
	var reconnected_edges: Array = instance.get("vibration_edges")
	_check(graph.edges.size() == 2 and reconnected_edges.size() == 2, "main scene reconnect restores the physical edge")
	_check(str(reconnected_edges[1].get("edge_id", "")) != str(initial_edges[1].get("edge_id", "")), "main scene reconnect receives a fresh edge identity")
	_check(reconnected_edges.all(func(edge): return is_equal_approx(float(edge.get("coupling", -1.0)), 0.8)), "main scene reconnect preserves the original coupling")
	instance.call("_on_toggle_weight_connection")
	instance.call("_on_reset_vibration_connection")
	var reset_edges: Array = instance.get("vibration_edges")
	_check(reset_edges.size() == 2 and reset_edges.all(func(edge): return is_equal_approx(float(edge.get("coupling", -1.0)), 0.8)), "main scene reset restores both physical edges with original coupling")
	instance.queue_free()
	await process_frame


func _test_port_topology_owns_endpoint_identity_and_internal_transfer() -> void:
	var graph = PortTopologyGraph.new()
	var cable := {
		"ports": {
			"end_a": {"compatibility_class": "vibration", "capacity": 2},
			"end_b": {"compatibility_class": "vibration", "capacity": 1},
			"aux": {"compatibility_class": "vibration", "capacity": 1}
		},
		"internal_links": [{"a": "end_a", "b": "end_b", "coupling": 0.8}]
	}
	_check(graph.register_component("cable", cable).get("valid", false), "port graph registers a component with two ends and an internal link")
	_check(graph.register_component("metal", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 2}}}).get("valid", false), "port graph registers an external source component")
	_check(graph.register_component("weight", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "port graph registers an external receiver component")
	_check(graph.register_component("lamp", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "port graph registers another receiver component")
	_check(graph.register_component("fluid", {"ports": {"contact": {"compatibility_class": "fluid", "capacity": 1}}}).get("valid", false), "port graph registers an incompatible component")
	var source_attachment: Dictionary = graph.attach_ports("metal", "contact", "cable", "end_a", 0.8)
	var target_attachment: Dictionary = graph.attach_ports("cable", "end_b", "weight", "contact", 0.8)
	_check(source_attachment.get("valid", false) and target_attachment.get("valid", false), "external attachments connect distinct physical cable ends")
	_check(source_attachment.get("attachment", {}).get("a_port") == "contact" and source_attachment.get("attachment", {}).get("b_port") == "end_a", "attachment stores exact endpoint port identities")
	var revision_before_rejections: int = graph.revision
	var next_before_rejections: int = graph.next_attachment_number
	var occupied_end: Dictionary = graph.attach_ports("cable", "end_b", "lamp", "contact")
	_check(not occupied_end.get("valid", true), "occupied cable end enforces its own capacity")
	var incompatible: Dictionary = graph.attach_ports("cable", "aux", "fluid", "contact")
	_check(not incompatible.get("valid", true), "port graph rejects incompatible physical classes")
	var duplicate_reverse: Dictionary = graph.attach_ports("cable", "end_a", "metal", "contact", 0.8)
	_check(not duplicate_reverse.get("valid", true), "reversing endpoint order cannot duplicate an attachment")
	_check(graph.revision == revision_before_rejections and graph.next_attachment_number == next_before_rejections, "rejected attachments preserve revision and next identity")
	var auxiliary: Dictionary = graph.attach_ports("cable", "aux", "lamp", "contact")
	_check(auxiliary.get("valid", false), "a separate free port remains usable when another cable end is occupied")
	var projection: Dictionary = graph.topology_projection()
	_check(projection.get("nodes", {}).has(JSON.stringify(["cable", "end_a"])) and projection.get("nodes", {}).has(JSON.stringify(["cable", "end_b"])), "projection creates stable component-port vertices")
	var internal_edges: Array = projection.get("edges", []).filter(func(edge): return edge.get("kind") == "internal")
	_check(internal_edges.size() == 1 and is_equal_approx(float(internal_edges[0].get("coupling", -1.0)), 0.8), "projection preserves the cable-owned internal transfer link")
	var detached: Dictionary = graph.detach_attachment(str(source_attachment.get("attachment", {}).get("connection_id", "")))
	_check(detached.get("valid", false), "external attachment can be detached by exact connection identity")
	var after_detach: Dictionary = graph.topology_projection()
	_check(after_detach.get("edges", []).size() == 3, "detaching one end leaves the internal link and unrelated attachment")
	_check(after_detach.get("edges", []).any(func(edge): return edge.get("kind") == "internal"), "external detach does not delete component-internal continuity")
	var snapshot: Dictionary = graph.snapshot()
	snapshot["components"]["cable"]["internal_links"].clear()
	snapshot["attachments"].clear()
	_check(graph.components["cable"]["internal_links"].size() == 1 and graph.attachments.size() == 2, "port graph snapshot deeply isolates internal links and attachments")

	_check(not graph.detach_attachment("missing-connection").get("valid", true), "port graph rejects unknown connection identity")

	var reverse_graph = PortTopologyGraph.new()
	_check(reverse_graph.register_component("cable", cable).get("valid", false), "reverse-orientation fixture registers cable")
	_check(reverse_graph.register_component("receiver_a", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "reverse-orientation fixture registers first receiver")
	_check(reverse_graph.register_component("receiver_b", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "reverse-orientation fixture registers replacement receiver")
	var reverse_attachment: Dictionary = reverse_graph.attach_ports("receiver_a", "contact", "cable", "end_b")
	var reverse_controller := CableInteractionController.new(reverse_graph)
	_check(reverse_attachment.get("valid", false), "reverse-orientation attachment is created")
	_check(reverse_controller.begin_hold("cable", "end_b").get("valid", false), "controller holds B endpoint of reverse-oriented attachment")
	var reverse_move: Dictionary = reverse_controller.reattach_on(str(reverse_attachment.get("attachment", {}).get("connection_id", "")), "receiver_b", "contact")
	_check(reverse_move.get("valid", false), "reattachment succeeds when held endpoint is stored as B")
	_check(str(reverse_move.get("attachment", {}).get("a_component", "")) == "receiver_b" and str(reverse_move.get("attachment", {}).get("b_component", "")) == "cable", "reverse-oriented reattachment replaces only stored A endpoint")
	_check(reverse_graph.components["cable"]["internal_links"].size() == 1, "reverse-oriented reattachment preserves cable internal link")

	var capacity_graph = PortTopologyGraph.new()
	_check(capacity_graph.register_component("cable_a", {"ports": {"end": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "capacity fixture registers cable A")
	_check(capacity_graph.register_component("cable_b", {"ports": {"end": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "capacity fixture registers cable B")
	_check(capacity_graph.register_component("hub", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 2}}}).get("valid", false), "capacity fixture registers multi-capacity hub")
	var first_hub_edge: Dictionary = capacity_graph.attach_ports("cable_a", "end", "hub", "contact")
	var capacity_before_duplicate: Dictionary = capacity_graph.snapshot()
	var duplicate_with_free_capacity: Dictionary = capacity_graph.attach_ports("hub", "contact", "cable_a", "end")
	_check(not duplicate_with_free_capacity.get("valid", true) and capacity_graph.snapshot() == capacity_before_duplicate, "duplicate pair is rejected even when destination capacity remains")
	var second_hub_edge: Dictionary = capacity_graph.attach_ports("cable_b", "end", "hub", "contact")
	_check(first_hub_edge.get("valid", false) and second_hub_edge.get("valid", false), "multi-capacity hub accepts a distinct second cable")
	var before_second_duplicate: Dictionary = capacity_graph.snapshot()
	var second_duplicate: Dictionary = capacity_graph.attach_ports("hub", "contact", "cable_b", "end")
	_check(not second_duplicate.get("valid", true) and capacity_graph.snapshot() == before_second_duplicate, "reverse duplicate remains rejected after multi-capacity port is partially occupied")


func _test_port_vibration_adapter_preserves_component_transfer() -> void:
	var graph = PortTopologyGraph.new()
	_check(graph.register_component("cable", {
		"ports": {
			"end_a": {"compatibility_class": "vibration", "capacity": 1},
			"end_b": {"compatibility_class": "vibration", "capacity": 1}
		},
		"internal_links": [{"a": "end_a", "b": "end_b", "coupling": 0.8}]
	}).get("valid", false), "adapter fixture registers cable internal continuity")
	_check(graph.register_component("metal", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "adapter fixture registers source contact")
	_check(graph.register_component("weight", {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}).get("valid", false), "adapter fixture registers receiver contact")
	var source_attach: Dictionary = graph.attach_ports("metal", "contact", "cable", "end_a", 0.8)
	var target_attach: Dictionary = graph.attach_ports("cable", "end_b", "weight", "contact", 0.8)
	_check(source_attach.get("valid", false) and target_attach.get("valid", false), "adapter fixture attaches source and receiver to opposite cable ends")
	var projection: Dictionary = graph.topology_projection()
	var physical_nodes := {}
	for vertex_id in projection["nodes"]:
		physical_nodes[str(vertex_id)] = {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
	var adapted: Dictionary = PortVibrationAdapter.build(projection, physical_nodes)
	_check(adapted.get("valid", false), "port adapter creates explicit vibration node and edge records")
	_check(adapted.get("nodes", {}).size() == 4 and adapted.get("edges", []).size() == 3, "adapter preserves all four ports and three transfer links")
	_check(adapted.get("edges", []).all(func(edge): return edge.has("a") and edge.has("b") and not edge.has("from") and not edge.has("to")), "adapter maps every link to reciprocal physical edges")
	_check(adapted.get("edges", []).all(func(edge): return is_equal_approx(float(edge["coupling"]), 0.8)), "adapter preserves internal and external coupling values")
	var source_id := JSON.stringify(["metal", "contact"])
	var receiver_id := JSON.stringify(["weight", "contact"])
	var forward: Dictionary = VibrationModel.propagate(adapted["nodes"], adapted["edges"], source_id, 1.0, 1.591549)
	_check(forward.get("valid", false) and forward.get("amplitudes", {}).has(receiver_id), "signal traverses source contact, cable end A, internal link, end B and receiver")
	_check(forward.get("paths", {}).get(receiver_id, []).size() == 4, "adapter propagation records the complete component path")
	var reverse: Dictionary = VibrationModel.propagate(adapted["nodes"], adapted["edges"], receiver_id, 1.0, 1.591549)
	_check(reverse.get("valid", false) and reverse.get("amplitudes", {}).has(source_id), "passive component path propagates in reverse")
	var detached_source: Dictionary = graph.detach_attachment(str(source_attach["attachment"]["connection_id"]))
	var without_source: Dictionary = PortVibrationAdapter.build(graph.topology_projection(), physical_nodes)
	var blocked_source: Dictionary = VibrationModel.propagate(without_source["nodes"], without_source["edges"], source_id, 1.0, 1.591549)
	_check(detached_source.get("valid", false) and not blocked_source.get("amplitudes", {}).has(receiver_id), "detaching source attachment blocks only the dependent path")
	var restored_source: Dictionary = graph.attach_ports("metal", "contact", "cable", "end_a", 0.8)
	var detached_target: Dictionary = graph.detach_attachment(str(target_attach["attachment"]["connection_id"]))
	var without_target: Dictionary = PortVibrationAdapter.build(graph.topology_projection(), physical_nodes)
	var blocked_target: Dictionary = VibrationModel.propagate(without_target["nodes"], without_target["edges"], source_id, 1.0, 1.591549)
	_check(restored_source.get("valid", false) and detached_target.get("valid", false), "adapter fixture can independently restore source and detach receiver")
	_check(not blocked_target.get("amplitudes", {}).has(receiver_id), "detaching receiver attachment blocks the receiver path")
	var incomplete_nodes: Dictionary = physical_nodes.duplicate(true)
	incomplete_nodes.erase(JSON.stringify(["cable", "end_b"]))
	var invalid: Dictionary = PortVibrationAdapter.build(projection, incomplete_nodes)
	_check(not invalid.get("valid", true), "adapter rejects missing physical parameters instead of inventing defaults")

func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)

func _test_water_then_battery_interaction() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var first: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
	_check(world.apply_result(first), "water-metal proposal applies")
	_check(world.objects["metal_plate"]["wet"] == true, "metal plate becomes wet")
	_check(world.objects["water"]["amount"] == 2, "water amount decreases after pouring")
	var second: Dictionary = resolver.resolve("電池を金属板につなぐ", world.snapshot())
	_check(world.apply_result(second), "battery-metal proposal applies after wetting")
	_check(world.objects["metal_plate"]["connected"] == true, "metal plate becomes connected")
	_check(world.objects["battery"]["charge"] == 1, "battery charge decreases after wet connection")
	_check(world.history.size() == 2, "both interactions persist in history")
	_check(world.revision == 2, "each state-changing proposal advances the world revision")

func _test_water_is_consumed_and_cannot_be_reused() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	for attempt in range(3):
		var proposal: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
		_check(world.apply_result(proposal), "water pour %d is recorded" % (attempt + 1))
	_check(world.objects["water"]["amount"] == 0, "water is depleted after three pours")
	var exhausted: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
	_check(world.apply_result(exhausted), "attempt with no water is recorded as a no-op")
	_check(exhausted["changes"].is_empty(), "empty water container cannot change the world")
	_check(world.objects["water"]["amount"] == 0, "water amount cannot become negative")

func _test_rope_and_wood_interaction() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var proposal: Dictionary = resolver.resolve("ロープを木材に結ぶ", world.snapshot())
	_check(world.apply_result(proposal), "rope-wood proposal applies")
	_check(world.objects["rope"]["tied_to"] == "wood", "rope retains wood attachment")

func _test_snapshot_is_deep_copy() -> void:
	var world = WorldState.new()
	var copy: Dictionary = world.snapshot()
	copy["metal_plate"]["wet"] = true
	_check(world.objects["metal_plate"]["wet"] == false, "snapshot mutation does not mutate world")
	_check(copy["__revision"] == 0, "snapshot exposes its source revision")

func _test_invalid_change_is_atomic() -> void:
	var world = WorldState.new()
	var proposal := _proposal("malformed", [
		{"object_id": "metal_plate", "property": "wet", "value": true},
		{"object_id": "missing_object", "property": "wet", "value": true}
	])
	_check(not world.apply_result(proposal), "proposal with unknown object is rejected")
	_check(world.objects["metal_plate"]["wet"] == false, "rejected proposal applies no partial changes")
	_check(world.history.is_empty(), "rejected proposal is not recorded")

func _test_rejects_invalid_values() -> void:
	var world = WorldState.new()
	_check(not world.apply_result(_proposal("negative charge", [{"object_id": "battery", "property": "charge", "value": -1}])), "negative battery charge rejected")
	_check(not world.apply_result(_proposal("wrong type", [{"object_id": "metal_plate", "property": "wet", "value": "yes"}])), "wrong property type rejected")
	_check(not world.apply_result(_proposal("metadata edit", [{"object_id": "battery", "property": "name", "value": "infinite"}])), "immutable metadata cannot be changed")

func _test_rejects_duplicate_property_changes() -> void:
	var world = WorldState.new()
	var proposal := _proposal("contradictory changes", [
		{"object_id": "metal_plate", "property": "wet", "value": true},
		{"object_id": "metal_plate", "property": "wet", "value": false}
	])
	_check(not world.apply_result(proposal), "duplicate changes to one property rejected")
	_check(world.objects["metal_plate"]["wet"] == false, "duplicate proposal leaves state unchanged")

func _test_unknown_action_is_recorded_without_state_change() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var before: Dictionary = world.snapshot()
	var proposal: Dictionary = resolver.resolve("未知の装置を起動する", before)
	_check(world.apply_result(proposal), "unrecognized action can be recorded as a no-op")
	_check(world.snapshot() == before, "unrecognized action does not alter world state")
	_check(world.history.size() == 1, "no-op attempt remains visible in history")

func _test_rejects_malformed_proposal_envelopes() -> void:
	var world = WorldState.new()
	_check(not world.apply_result(["not", "a proposal"]), "non-object proposal payload rejected")
	_check(not world.apply_result({"changes": []}), "missing proposal envelope fields rejected")
	var unsupported := _proposal("future format", [])
	unsupported["schema_version"] = 99
	_check(not world.apply_result(unsupported), "unsupported schema version rejected")
	var extra_field := _proposal("extra field", [])
	extra_field["freeform_state"] = {"battery": "infinite"}
	_check(not world.apply_result(extra_field), "unrecognized top-level fields rejected")
	var malformed_change := _proposal("malformed change", [{"object_id": "metal_plate", "property": "wet", "value": true, "reason": "bypass"}])
	_check(not world.apply_result(malformed_change), "unrecognized change fields rejected")
	_check(world.revision == 0 and world.history.is_empty(), "malformed envelopes leave state and history untouched")

func _test_rejects_stale_proposals_and_replays() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var stale: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
	var current: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
	_check(world.apply_result(current), "first proposal from current revision applies")
	_check(not world.apply_result(stale), "proposal from an outdated revision is rejected")
	_check(world.objects["water"]["amount"] == 2, "stale proposal cannot consume resources twice")
	_check(world.history.size() == 1, "stale proposal is not added to history")

func _test_resolver_is_deterministic_for_same_snapshot() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var snapshot: Dictionary = world.snapshot()
	var first: Dictionary = resolver.resolve("水を金属板にかける", snapshot)
	var second: Dictionary = resolver.resolve("水を金属板にかける", snapshot)
	_check(first == second, "deterministic test double returns identical proposals for identical inputs")

func _test_history_records_revision_and_changes() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var proposal: Dictionary = resolver.resolve("水を金属板にかける", world.snapshot())
	_check(world.apply_result(proposal), "proposal applies for history inspection")
	_check(world.history[0]["schema_version"] == InteractionProposal.SCHEMA_VERSION, "history stores protocol version")
	_check(world.history[0]["base_revision"] == 0, "history stores the proposal's source revision")
	_check(world.history[0]["changes"].size() == 2, "history preserves the exact accepted changes")

func _test_data_driven_property_registration() -> void:
	var world = WorldState.new()
	var stale_before_registration := _proposal("stale before schema change", [{"object_id": "wood", "property": "wet", "value": true}])
	_check(world.register_property("wood", "conducts_heat", {"type": TYPE_BOOL}, false), "new property can be registered from a data specification")
	_check(world.revision == 1, "property registration advances world revision")
	_check(world.history.size() == 1, "property registration is recorded in history")
	_check(not world.apply_result(stale_before_registration), "proposal from before property registration is rejected as stale")
	var proposal := _proposal_at_revision(world.revision, "heat transfer", [{"object_id": "wood", "property": "conducts_heat", "value": true}])
	_check(world.apply_result(proposal), "registered property accepts a proposal without a new interaction rule")
	_check(world.objects["wood"]["conducts_heat"] == true, "registered property persists in world state")
	_check(world.snapshot()["wood"]["conducts_heat"] == true, "registered property appears in snapshots")
	_check(not world.register_property("wood", "conducts_heat", {"type": TYPE_BOOL}, false), "duplicate property registration is rejected")
	_check(not world.apply_result(_proposal("bad type", [{"object_id": "wood", "property": "conducts_heat", "value": "yes"}])), "registered property still enforces its declared type")
	_check(not world.register_property("wood", "invalid_range", {"type": TYPE_INT, "min": 2, "max": 1}, 1), "invalid property specification is rejected")
	_check(not world.register_property("wood", "bad_min_type", {"type": TYPE_INT, "min": "zero"}, 1), "property specification rejects a mismatched minimum type")
	_check(not world.register_property("wood", "bad_allowed_values", {"type": TYPE_INT, "allowed_values": [1, "two"]}, 1), "property specification rejects mismatched allowed-value types")
	_check(not world.register_property("wood", "bad_allowed_container", {"type": TYPE_INT, "allowed_values": "1"}, 1), "property specification rejects a non-array allowed-values field")


func _test_multistage_causal_chain_enables_new_action() -> void:
	var world = WorldState.new()
	_check(world.register_property("wood", "heat_level", {"type": TYPE_INT, "min": 0, "max": 2}, 0), "causal scenario registers heat state")
	_check(world.register_property("rope", "tension", {"type": TYPE_INT, "min": 0, "max": 1}, 0), "causal scenario registers rope tension")
	_check(world.register_property("metal_plate", "released", {"type": TYPE_BOOL}, false), "causal scenario registers a new outcome state")

	# Stage 1: an environmental action changes the wood's state.
	var heat := _proposal_at_revision(world.revision, "warm the wood", [
		{"object_id": "wood", "property": "heat_level", "value": 1}
	])
	_check(world.apply_result(heat), "first causal transition applies")
	_check(world.objects["wood"]["heat_level"] == 1, "first transition persists in world state")

	# Stage 2: the next proposal is conditional on the persisted intermediate state.
	var tension_applied := false
	if world.objects["wood"]["heat_level"] >= 1:
		var tension := _proposal_at_revision(world.revision, "use warmed wood to tighten rope", [
			{"object_id": "rope", "property": "tension", "value": 1}
		])
		tension_applied = world.apply_result(tension)
	_check(tension_applied, "second transition can depend on the persisted first result")
	_check(world.objects["rope"]["tension"] == 1, "intermediate causal state persists")

	# Stage 3: the accumulated state enables an outcome absent from the initial state.
	var released := false
	if world.objects["rope"]["tension"] == 1:
		var outcome := _proposal_at_revision(world.revision, "release the plate through the tightened rope", [
			{"object_id": "metal_plate", "property": "released", "value": true}
		])
		released = world.apply_result(outcome)
	_check(released, "third transition applies after its prerequisite")
	_check(world.objects["metal_plate"]["released"], "causal chain reaches a previously unavailable outcome")
	_check(world.history.size() == 6, "schema and causal transitions are all preserved in history")

	var control := WorldState.new()
	_check(control.register_property("wood", "heat_level", {"type": TYPE_INT, "min": 0, "max": 2}, 0), "control scenario registers heat state")
	_check(control.register_property("rope", "tension", {"type": TYPE_INT, "min": 0, "max": 1}, 0), "control scenario registers rope tension")
	var blocked := false
	if control.objects["wood"]["heat_level"] >= 1:
		blocked = control.apply_result(_proposal_at_revision(control.revision, "invalid control transition", [
			{"object_id": "rope", "property": "tension", "value": 1}
		]))
	_check(not blocked, "without the prerequisite state the next causal transition is unavailable")
	_check(control.objects["rope"]["tension"] == 0, "counterfactual control retains its initial state")

func _test_world_deep_clone_preserves_baseline_and_isolation() -> void:
	var source = WorldState.new()
	_check(source.register_property("wood", "heat_level", {"type": TYPE_INT, "min": 0, "max": 3}, 1), "clone fixture registers dynamic schema")
	var seed_proposal := _proposal_at_revision(source.revision, "seed history", [
		{"object_id": "wood", "property": "heat_level", "value": 2}
	])
	_check(source.apply_result(seed_proposal), "clone fixture creates history and nonzero revision")
	var clone := source.deep_clone()
	var sibling := source.deep_clone()
	_check(clone.snapshot() == source.snapshot(), "clone preserves the exact initial snapshot and revision")
	_check(clone.property_specs == source.property_specs, "clone preserves dynamic property schema")
	_check(clone.history == source.history, "clone preserves the complete history baseline")
	_check(clone.history == sibling.history, "independent clones begin with equivalent history")
	clone.objects["wood"]["heat_level"] = 3
	clone.property_specs["wood"]["heat_level"]["max"] = 9
	clone.history[1]["changes"][0]["value"] = 99
	clone.history.append({"action": "clone-only"})
	_check(source.objects["wood"]["heat_level"] == 2, "clone object mutation does not affect source")
	_check(sibling.objects["wood"]["heat_level"] == 2, "clone object mutation does not affect sibling")
	_check(source.property_specs["wood"]["heat_level"]["max"] == 3, "nested schema mutation does not affect source")
	_check(source.history[1]["changes"][0]["value"] == 2, "nested history mutation does not affect source")
	_check(sibling.history[1]["changes"][0]["value"] == 2, "nested history mutation does not affect sibling")
	_check(sibling.history.size() == source.history.size(), "history append does not affect sibling")


func _test_matched_trial_runner_isolates_intervention_arms() -> void:
	var baseline := WorldState.new()
	_check(baseline.register_property("wood", "heat_level", {"type": TYPE_INT, "min": 0, "max": 1}, 0), "matched trial baseline registers candidate property")
	var interventions := {
		"treatment": Callable(self, "_apply_trial_property").bind("heat_level", 1),
		"control": Callable(self, "_apply_trial_noop"),
		"negative_control": Callable(self, "_apply_trial_property").bind("wet", true)
	}
	var result: Dictionary = MatchedTrialRunner.run(baseline, interventions)
	_check(result.get("valid", false), "matched trial runner accepts three callable arms")
	if not result.get("valid", false):
		return
	var arms: Dictionary = result["arms"]
	var treatment: WorldState = arms["treatment"]["world"]
	var control: WorldState = arms["control"]["world"]
	var negative: WorldState = arms["negative_control"]["world"]
	_check(arms["treatment"]["initial_snapshot"] == arms["control"]["initial_snapshot"], "treatment and control share identical initial snapshots")
	_check(arms["control"]["initial_snapshot"] == arms["negative_control"]["initial_snapshot"], "control and negative control share identical initial snapshots")
	_check(arms["treatment"]["initial_schema"] == arms["negative_control"]["initial_schema"], "all trial arms share the same initial schema")
	_check(treatment.objects["wood"]["heat_level"] == 1, "treatment applies the candidate intervention")
	_check(control.objects["wood"]["heat_level"] == 0, "control leaves the candidate property unchanged")
	_check(negative.objects["wood"]["heat_level"] == 0, "negative control leaves the candidate property unchanged")
	_check(negative.objects["wood"]["wet"], "negative control changes only the unrelated property")
	_check(baseline.objects["wood"]["heat_level"] == 0 and not baseline.objects["wood"]["wet"], "trial interventions do not mutate the frozen baseline")
	_check(treatment != control and control != negative, "trial arms retain independent world instances")

var _last_blind_context: Dictionary = {}

func _test_blind_resolver_receives_only_public_trial_inputs() -> void:
	var baseline := WorldState.new()
	_check(baseline.register_property("wood", "heat_level", {"type": TYPE_BOOL}, false), "blind trial baseline registers candidate state")
	var contexts := {
		"treatment": {"observations": {"target": "wood", "property": "heat_level", "value": true}, "available_primitives": ["set_property"]},
		"control": {"observations": {"target": "wood", "property": "", "value": false}, "available_primitives": ["set_property"]},
		"negative_control": {"observations": {"target": "wood", "property": "wet", "value": true}, "available_primitives": ["set_property"]}
	}
	var result := MatchedTrialRunner.run_blind(baseline, Callable(self, "_blind_resolver"), contexts)
	_check(result.get("valid", false), "blind runner executes three public-context arms")
	if not result.get("valid", false):
		return
	_check(result["arms"]["treatment"]["accepted"], "blind treatment proposal is validated and applied")
	_check(result["arms"]["control"]["accepted"], "blind control no-op proposal is accepted")
	_check(result["arms"]["negative_control"]["accepted"], "blind negative-control proposal is validated and applied")
	_check(result["arms"]["treatment"]["result_snapshot"]["wood"]["heat_level"], "blind treatment changes the candidate state")
	_check(not result["arms"]["control"]["result_snapshot"]["wood"]["heat_level"], "blind control retains candidate state")
	_check(result["arms"]["negative_control"]["result_snapshot"]["wood"]["wet"], "blind negative control changes unrelated state")
	_check(not _last_blind_context.has("arm") and not _last_blind_context.has("expected_outcome") and not _last_blind_context.has("answer_key"), "resolver context excludes evaluator labels and answer keys")
	_check(not baseline.objects["wood"]["heat_level"], "blind trials leave frozen baseline unchanged")

func _test_blind_runner_rejects_evaluator_fields() -> void:
	var baseline := WorldState.new()
	var contexts := {
		"treatment": {"observations": {}, "available_primitives": [], "answer_key": {"outcome": true}},
		"control": {"observations": {}, "available_primitives": []},
		"negative_control": {"observations": {}, "available_primitives": []}
	}
	var result := MatchedTrialRunner.run_blind(baseline, Callable(self, "_blind_resolver"), contexts)
	_check(not result.get("valid", false), "blind runner rejects evaluator-only fields in public context")

func _blind_resolver(snapshot: Dictionary, public_context: Dictionary) -> Dictionary:
	_last_blind_context = public_context.duplicate(true)
	var observations: Dictionary = public_context["observations"]
	var changes: Array = []
	if not str(observations.get("property", "")).is_empty():
		changes.append({"object_id": observations["target"], "property": observations["property"], "value": observations["value"]})
	return _proposal_at_revision(snapshot["__revision"], "blind candidate", changes)

func _apply_trial_property(world: WorldState, property_name: String, value: Variant) -> bool:
	return world.apply_result(_proposal_at_revision(world.revision, "trial intervention", [
		{"object_id": "wood", "property": property_name, "value": value}
	]))

func _apply_trial_noop(world: WorldState) -> bool:
	return true

func _proposal(action: String, changes: Array) -> Dictionary:
	return _proposal_at_revision(0, action, changes)

func _proposal_at_revision(base_revision: int, action: String, changes: Array) -> Dictionary:
	return {
		"schema_version": InteractionProposal.SCHEMA_VERSION,
		"base_revision": base_revision,
		"action": action,
		"explanation": "test proposal",
		"changes": changes
	}

func _test_vibration_model_transfers_signal_through_connected_nodes() -> void:
	var nodes := {
		"source": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"middle": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"target": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"isolated": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1}
	}
	var edges := [
		{"from": "source", "to": "middle", "coupling": 0.8},
		{"from": "middle", "to": "target", "coupling": 0.8}
	]
	var result := VibrationModel.propagate(nodes, edges, "source", 1.0, 1.0, 4)
	_check(result["valid"], "vibration model accepts a valid network")
	_check(result["amplitudes"].has("middle"), "vibration reaches a directly connected node")
	_check(result["amplitudes"].has("target"), "vibration reaches a second connected node")
	_check(not result["amplitudes"].has("isolated"), "vibration does not reach a disconnected node")
	_check(result["amplitudes"]["target"] < result["amplitudes"]["middle"], "signal attenuates along successive connections")
	_check(result["paths"]["target"] == ["source", "middle", "target"], "propagation records the causal path")

func _test_vibration_model_respects_damping_and_frequency() -> void:
	var nodes := {
		"source": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"low_damping": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"high_damping": {"mass": 1.0, "stiffness": 39.4784, "damping": 1.5}
	}
	var edges := [
		{"from": "source", "to": "low_damping", "coupling": 1.0},
		{"from": "source", "to": "high_damping", "coupling": 1.0}
	]
	var matched := VibrationModel.propagate(nodes, edges, "source", 1.0, 1.0, 1)
	var mismatched := VibrationModel.propagate(nodes, edges, "source", 1.0, 4.0, 1)
	_check(matched["amplitudes"]["low_damping"] > matched["amplitudes"]["high_damping"], "higher damping reduces received amplitude")
	_check(matched["amplitudes"]["low_damping"] > mismatched["amplitudes"]["low_damping"], "frequency mismatch reduces received amplitude")

func _test_vibration_model_rejects_invalid_inputs() -> void:
	var nodes := {"source": {"mass": 0.0, "stiffness": 39.4784, "damping": 0.1}}
	var invalid_node := VibrationModel.propagate(nodes, [], "source", 1.0, 1.0)
	var unknown_source := VibrationModel.propagate({}, [], "missing", 1.0, 1.0)
	var invalid_edge := VibrationModel.propagate(
		{"a": {"mass": 1.0, "stiffness": 1.0, "damping": 0.0}},
		[{"a": "a", "b": "missing", "coupling": 1.0}],
		"a", 1.0, 1.0
	)
	_check(not invalid_node["valid"], "non-positive mass is rejected")
	_check(not unknown_source["valid"], "unknown source is rejected")
	_check(not invalid_edge["valid"], "edge references to missing nodes are rejected")
	_check(is_equal_approx(VibrationModel.natural_frequency({"mass": 1.0, "stiffness": 39.4784}), 1.0), "natural frequency is derived from mass and stiffness")

func _test_vibration_strike_produces_replayable_observation_trace() -> void:
	var nodes := {
		"metal": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"cable": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"weight": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
		"isolated": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
	}
	var edges := [
		{"a": "metal", "b": "cable", "coupling": 0.9},
		{"a": "cable", "b": "weight", "coupling": 0.9}
	]
	var first: Dictionary = VibrationExperiment.perform_strike(nodes, edges, "metal", 1.0, 1.591549)
	var second: Dictionary = VibrationExperiment.perform_strike(nodes, edges, "metal", 1.0, 1.591549)
	_check(first.get("valid", false), "strike action is accepted by the vibration experiment adapter")
	_check(first.get("trace", []).size() == 2, "strike produces an action and observation trace")
	_check(first.get("trace", [])[0].get("kind") == "action", "trace records the player action first")
	_check(first.get("trace", [])[1].get("kind") == "observation", "trace records observations after the action")
	_check(first.get("observations", []).size() == 3, "observations include reached nodes but exclude disconnected nodes")
	_check(first.get("model_result", {}).get("amplitudes", {}).has("weight"), "strike observation includes the second-hop target")
	_check(not first.get("model_result", {}).get("amplitudes", {}).has("isolated"), "strike does not invent an observation for a disconnected node")
	_check(first == second, "identical strike inputs produce an identical replayable trace")
	var invalid: Dictionary = VibrationExperiment.perform_strike(nodes, edges, "missing", 1.0, 1.0)
	_check(not invalid.get("valid", true) and invalid.get("trace", []).is_empty(), "invalid strike produces no misleading trace")
	var bad_threshold: Dictionary = VibrationExperiment.perform_strike(nodes, edges, "metal", 1.0, 1.0, -1.0)
	_check(not bad_threshold.get("valid", true), "negative observation threshold is rejected")


func _test_rejects_non_finite_physics_values() -> void:
	var vertex_id := JSON.stringify(["component", "port"])
	var projection := {"nodes": {vertex_id: {}}, "edges": [], "revision": 1}
	var nan_result: Dictionary = PortVibrationAdapter.build(projection, {vertex_id: {"mass": NAN, "stiffness": 100.0, "damping": 0.1}})
	_check(not nan_result.get("valid", true), "port adapter rejects NaN physical parameters")
	var infinite_result: Dictionary = PortVibrationAdapter.build(projection, {vertex_id: {"mass": 1.0, "stiffness": INF, "damping": 0.1}})
	_check(not infinite_result.get("valid", true), "port adapter rejects infinite physical parameters")
	var edge_projection := {"nodes": {vertex_id: {}}, "edges": [{"edge_id": "edge-1", "a": vertex_id, "b": vertex_id, "coupling": NAN}], "revision": 1}
	var edge_result: Dictionary = PortVibrationAdapter.build(edge_projection, {vertex_id: {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}})
	_check(not edge_result.get("valid", true), "port adapter rejects non-finite coupling")
	var valid_nodes := {"A": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}}
	var infinite_input: Dictionary = VibrationModel.propagate(valid_nodes, [], "A", INF, 1.0)
	_check(not infinite_input.get("valid", true), "vibration model rejects infinite input amplitude")
	var nan_frequency: Dictionary = VibrationModel.propagate(valid_nodes, [], "A", 1.0, NAN)
	_check(not nan_frequency.get("valid", true), "vibration model rejects NaN input frequency")
	var nan_model: Dictionary = VibrationModel.propagate({"A": {"mass": 1.0, "stiffness": 100.0, "damping": NAN}}, [], "A", 1.0, 1.0)
	_check(not nan_model.get("valid", true), "vibration model rejects non-finite node parameters")


func _test_vibration_model_parameter_identifiability_limits() -> void:
	var nodes := {
		"source": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.1},
		"target_a": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.2},
		"target_b": {"mass": 4.0, "stiffness": 157.9136, "damping": 0.2},
		"target_c": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.6},
		"target_d": {"mass": 1.0, "stiffness": 39.4784, "damping": 0.0}
	}
	var edges := [
		{"a": "source", "b": "target_a", "coupling": 1.0},
		{"a": "source", "b": "target_b", "coupling": 1.0},
		{"a": "source", "b": "target_c", "coupling": 0.8},
		{"a": "source", "b": "target_d", "coupling": 0.5}
	]
	var result: Dictionary = VibrationModel.propagate(nodes, edges, "source", 1.0, 1.0, 1)
	var amplitudes: Dictionary = result.get("amplitudes", {})
	_check(result.get("valid", false), "identifiability fixture is accepted")
	_check(is_equal_approx(amplitudes.get("target_a", -1.0), amplitudes.get("target_b", -2.0)), "mass and stiffness scaled together are observationally equivalent")
	_check(is_equal_approx(amplitudes.get("target_c", -1.0), amplitudes.get("target_d", -2.0)), "edge coupling and damping can compensate to produce the same response")
	var changed_source := nodes.duplicate(true)
	changed_source["source"] = {"mass": 100.0, "stiffness": 1.0, "damping": 9.0}
	var source_changed: Dictionary = VibrationModel.propagate(changed_source, edges, "source", 1.0, 1.0, 1)
	_check(is_equal_approx(amplitudes.get("target_a", -1.0), source_changed.get("amplitudes", {}).get("target_a", -2.0)), "source-node physical parameters do not affect the initial strike response")


func _test_session_event_recorder_integrity() -> void:
	var recorder = SessionEventRecorder.new("session-test")
	var start_payload := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "baseline"}
	var started: Dictionary = recorder.append_event("session_started", 0, start_payload)
	_check(started.get("valid", false) and started.get("event", {}).get("sequence") == 0, "session recorder starts sequence at zero")
	var invalid: Dictionary = recorder.append_event("unknown_event", 1, {})
	_check(not invalid.get("valid", true) and recorder.get_events().size() == 1, "invalid event does not consume a sequence")
	var attempt_payload := {"intent": "strike", "object_ids": ["metal"]}
	var attempt: Dictionary = recorder.append_event("action_attempted", 10, attempt_payload)
	attempt_payload["object_ids"].append("mutated")
	_check(attempt.get("valid", false) and recorder.get_events()[1]["payload"]["object_ids"].size() == 1, "recorder deep-copies payload on append")
	var resolved: Dictionary = recorder.append_event("action_resolved", 11, {
		"attempt_sequence": 1,
		"accepted": false,
		"rejection_category": "invalid_target",
		"resulting_world_revision": 0
	})
	_check(resolved.get("valid", false) and recorder.get_events().size() == 3, "action attempt and rejected resolution remain separate events")
	var duplicate_resolution: Dictionary = recorder.append_event("action_resolved", 12, {
		"attempt_sequence": 1,
		"accepted": false,
		"rejection_category": "invalid_target",
		"resulting_world_revision": 0
	})
	_check(not duplicate_resolution.get("valid", true), "an action attempt cannot be resolved twice")
	var out_of_order: Dictionary = recorder.append_event("observation_exposed", 9, {"observation_id": "obs-1", "content": {"detected": true}})
	_check(not out_of_order.get("valid", true), "event elapsed time must be monotonic")
	var exposed: Dictionary = recorder.append_event("observation_exposed", 12, {"observation_id": "obs-1", "content": {"detected": true}})
	_check(exposed.get("valid", false), "valid exposed observation is recorded")
	var exported_events: Array = recorder.get_events()
	exported_events[1]["payload"]["intent"] = "tampered"
	_check(recorder.get_events()[1]["payload"]["intent"] == "strike", "event retrieval returns a deep copy")
	var unprompted_forecast: Dictionary = recorder.append_event("forecast_committed", 13, {"forecasts": {"weight": {"kind": "probability", "probability": 0.8}}})
	_check(not unprompted_forecast.get("valid", true), "forecast is rejected during unprompted exploration")

	var trial = SessionEventRecorder.new("forecast-session", "forecast_trial")
	_check(trial.append_event("session_started", 0, start_payload).get("valid", false), "forecast trial session starts")
	var forecast: Dictionary = trial.append_event("forecast_committed", 5, {"forecasts": {"weight": {"kind": "probability", "probability": 0.8}, "panel": {"kind": "probability", "probability": 0.2}}})
	_check(forecast.get("valid", false) and forecast.get("event", {}).get("sequence") == 1, "forecast is committed before outcome")
	var wrong_targets: Dictionary = trial.append_event("outcome_revealed", 6, {"forecast_sequence": 1, "outcomes": {"weight": "detected"}})
	_check(not wrong_targets.get("valid", true), "outcome with mismatched targets is rejected atomically")
	var outcome: Dictionary = trial.append_event("outcome_revealed", 6, {"forecast_sequence": 1, "outcomes": {"weight": "detected", "panel": "absent"}})
	_check(outcome.get("valid", false), "outcome references an earlier matching forecast")
	var duplicate_outcome: Dictionary = trial.append_event("outcome_revealed", 7, {"forecast_sequence": 1, "outcomes": {"weight": "detected", "panel": "absent"}})
	_check(not duplicate_outcome.get("valid", true), "forecast outcome cannot be revealed twice")

	var categorical = SessionEventRecorder.new("categorical-session", "forecast_trial")
	_check(categorical.append_event("session_started", 0, start_payload).get("valid", false), "categorical forecast session starts")
	var categorical_forecast: Dictionary = categorical.append_event("forecast_committed", 1, {"forecasts": {"weight": {"kind": "categorical", "category": "strong", "confidence": 4}, "panel": {"kind": "categorical", "category": "none"}}})
	_check(categorical_forecast.get("valid", false), "categorical forecast stores category and optional ordinal confidence")
	var invalid_confidence: Dictionary = categorical.append_event("forecast_committed", 2, {"forecasts": {"weight": {"kind": "categorical", "category": "strong", "confidence": 6}}})
	_check(not invalid_confidence.get("valid", true) and categorical.get_events().size() == 2, "out-of-range confidence is rejected atomically")
	var missing_kind: Dictionary = categorical.append_event("forecast_committed", 2, {"forecasts": {"weight": {"category": "strong"}}})
	_check(not missing_kind.get("valid", true), "forecast without kind is rejected rather than guessed")
	var legacy_events := [{"schema_version": 1, "session_id": "legacy-session", "sequence": 0, "elapsed_ms": 0, "phase": "forecast_trial", "event_type": "session_started", "payload": start_payload}, {"schema_version": 1, "session_id": "legacy-session", "sequence": 1, "elapsed_ms": 1, "phase": "forecast_trial", "event_type": "forecast_committed", "payload": {"forecasts": {"weight": {"probability": 0.75}}}}]
	var legacy_json := JSON.stringify({"schema_version": 1, "session_id": "legacy-session", "phase": "forecast_trial", "events": legacy_events})
	var legacy_recorder = SessionEventRecorder.new("legacy-session", "forecast_trial")
	var legacy_loaded: Dictionary = legacy_recorder.load_json(legacy_json)
	var migrated_forecast: Dictionary = legacy_recorder.get_events()[1]["payload"]["forecasts"]["weight"] if legacy_loaded.get("valid", false) else {}
	_check(legacy_loaded.get("valid", false) and migrated_forecast == {"kind": "probability", "probability": 0.75}, "schema v1 traces migrate to explicit v3 probability forecasts")
	_check(JSON.parse_string(legacy_recorder.to_json()).get("schema_version") == 5 and JSON.parse_string(legacy_recorder.to_json()).get("protocol_profile") == "generic_v1", "legacy trace re-exports as schema v5 with generic profile")

	var v2_events := [
		{"schema_version": 2, "session_id": "v2-session", "sequence": 0, "elapsed_ms": 0, "phase": "forecast_trial", "event_type": "session_started", "payload": start_payload},
		{"schema_version": 2, "session_id": "v2-session", "sequence": 1, "elapsed_ms": 1, "phase": "forecast_trial", "event_type": "forecast_committed", "payload": {"forecasts": {"weight": {"kind": "categorical", "category": "weak"}}}}
	]
	var v2_recorder = SessionEventRecorder.new("v2-session", "forecast_trial")
	var v2_loaded: Dictionary = v2_recorder.load_json(JSON.stringify({"schema_version": 2, "session_id": "v2-session", "phase": "forecast_trial", "events": v2_events}))
	_check(v2_loaded.get("valid", false) and v2_recorder.get_events().size() == 2, "schema v2 trace remains loadable under schema v3")
	var legacy_transition_events := [
		{"schema_version": 2, "session_id": "v2-transition", "sequence": 0, "elapsed_ms": 0, "phase": "forecast_trial", "event_type": "session_started", "payload": start_payload},
		{"schema_version": 2, "session_id": "v2-transition", "sequence": 1, "elapsed_ms": 1, "phase": "forecast_trial", "event_type": "phase_changed", "payload": {"from_phase": "forecast_trial", "to_phase": "holdout_transfer"}}
	]
	var legacy_transition_recorder = SessionEventRecorder.new("v2-transition", "forecast_trial")
	var legacy_transition_load: Dictionary = legacy_transition_recorder.load_json(JSON.stringify({"schema_version": 2, "session_id": "v2-transition", "phase": "forecast_trial", "events": legacy_transition_events}))
	_check(not legacy_transition_load.get("valid", true) and legacy_transition_recorder.get_events().is_empty(), "legacy schema rejects phase transition events atomically")

	var phased = SessionEventRecorder.new("phased-session")
	_check(phased.append_event("session_started", 0, start_payload).get("valid", false), "phased session starts in unprompted exploration")
	_check(not phased.append_event("forecast_committed", 1, {"forecasts": {"weight": {"kind": "categorical", "category": "weak"}}}).get("valid", true), "forecast remains forbidden before explicit phase transition")
	_check(not phased.transition_phase("holdout_transfer", 2).get("valid", true), "phase transition rejects skipping forecast trial")
	var to_forecast: Dictionary = phased.transition_phase("forecast_trial", 2)
	_check(to_forecast.get("valid", false) and to_forecast.get("event", {}).get("phase") == "unprompted_exploration" and phased.phase == "forecast_trial", "phase transition is recorded under the phase being exited")
	_check(not phased.transition_phase("unprompted_exploration", 3).get("valid", true), "phase transition rejects backward movement")
	_check(phased.get_events().size() == 2 and phased.phase == "forecast_trial", "rejected transitions do not mutate phase or consume sequence")
	var phased_forecast: Dictionary = phased.append_event("forecast_committed", 4, {"forecasts": {"weight": {"kind": "categorical", "category": "weak"}}})
	_check(phased_forecast.get("valid", false), "forecast is accepted after entering forecast trial")
	var to_holdout: Dictionary = phased.transition_phase("holdout_transfer", 5)
	_check(to_holdout.get("valid", false) and to_holdout.get("event", {}).get("phase") == "forecast_trial" and phased.phase == "holdout_transfer", "second transition preserves forecast-trial event phase")
	_check(not phased.transition_phase("holdout_transfer", 6).get("valid", true), "phase transition rejects repeating the final phase")
	var phased_outcome: Dictionary = phased.append_event("outcome_revealed", 6, {"forecast_sequence": 2, "outcomes": {"weight": "weak"}})
	_check(phased_outcome.get("valid", false) and phased_outcome.get("event", {}).get("phase") == "holdout_transfer", "forecast outcome can be revealed after the transfer intervention phase begins")
	_check(int(phased_outcome.get("event", {}).get("sequence", -1)) > int(phased_forecast.get("event", {}).get("sequence", -1)), "transfer outcome remains ordered after its committed forecast")
	var phased_events := phased.get_events()
	var phased_json := phased.to_json()
	var phased_restored = SessionEventRecorder.new("phased-session")
	var phased_load: Dictionary = phased_restored.load_json(phased_json)
	if not phased_load.get("valid", false) or phased_restored.get_events() != phased_events:
		print("PHASE ROUND-TRIP DIAGNOSTIC: loaded=%s phase=%s expected_phase=holdout_transfer events=%s expected=%s" % [str(phased_load), phased_restored.phase, str(phased_restored.get_events()), str(phased_events)])
	_check(phased_load.get("valid", false) and phased_restored.phase == "holdout_transfer" and phased_restored.get_events() == phased_events, "schema v3 round-trip preserves historical phases and final active phase")
	var tampered_envelope = JSON.parse_string(phased_json)
	tampered_envelope["phase"] = "forecast_trial"
	var tampered_recorder = SessionEventRecorder.new("phased-session")
	var tampered_load: Dictionary = tampered_recorder.load_json(JSON.stringify(tampered_envelope))
	_check(not tampered_load.get("valid", true) and tampered_recorder.get_events().is_empty(), "invalid final phase envelope is rejected atomically")

	var json_text: String = trial.to_json()
	var restored = SessionEventRecorder.new("forecast-session", "forecast_trial")
	var loaded: Dictionary = restored.load_json(json_text)
	if not loaded.get("valid", false) or restored.get_events() != trial.get_events():
		print("RECORDER ROUND-TRIP DIAGNOSTIC: loaded=%s expected=%s actual=%s" % [str(loaded), str(trial.get_events()), str(restored.get_events())])
	_check(loaded.get("valid", false) and restored.get_events() == trial.get_events(), "session trace survives JSON round-trip")
	var world = WorldState.new()
	var before: Dictionary = world.snapshot()
	var revision_before: int = world.revision
	var passive = SessionEventRecorder.new("passive-session")
	passive.append_event("session_started", 0, {"build": "test", "initial_world_revision": revision_before, "topology_fingerprint": "baseline"})
	passive.append_event("action_attempted", 1, {"intent": "inspect", "object_ids": []})
	_check(world.snapshot() == before and world.revision == revision_before, "passive recording does not mutate world state")



func _valid_a_to_b_forecasts() -> Dictionary:
	var forecasts: Dictionary = {}
	for target in ["object_01", "object_02", "object_03", "object_04", "object_05"]:
		forecasts[target] = {"kind": "categorical", "category": "weak"}
	return forecasts

func _test_terminal_review_uses_first_visible_observation() -> void:
	var events: Array[Dictionary] = [
		{"sequence": 0, "phase": "unprompted_exploration", "event_type": "session_started", "payload": {}},
		{"sequence": 1, "phase": "unprompted_exploration", "event_type": "model_committed", "payload": {}},
		{"sequence": 2, "phase": "forecast_trial", "event_type": "forecast_committed", "payload": {"forecasts": {
			"object_01": {"kind": "categorical", "category": "weak"},
			"object_02": {"kind": "categorical", "category": "strong"},
			"object_03": {"kind": "categorical", "category": "none"},
			"object_04": {"kind": "categorical", "category": "medium"},
			"object_05": {"kind": "categorical", "category": "weak"}
		}}},
		{"sequence": 3, "phase": "holdout_transfer", "event_type": "observation_exposed", "payload": {"observation_id": "object_01", "content": "low"}},
		{"sequence": 4, "phase": "holdout_transfer", "event_type": "observation_exposed", "payload": {"observation_id": "object_01", "content": "strong"}},
		{"sequence": 5, "phase": "holdout_transfer", "event_type": "observation_exposed", "payload": {"observation_id": "object_02", "content": "low"}}
	]
	var review: Dictionary = HeldOutRoom.build_terminal_review(events)
	_check(review.get("valid", false), "terminal review builds from participant events")
	_check(int(review.get("observed_count", 0)) == 2, "terminal review counts only targets with a displayed observation")
	_check(int(review.get("exact_matches", 0)) == 1, "terminal review maps forecast weak to displayed low")
	_check(int(review.get("unobserved_count", 0)) == 3, "terminal review keeps missing observations separate from none")
	var rows: Array = review.get("rows", [])
	_check(rows.size() == 5 and rows[0].get("observation") == "low", "terminal review uses the first displayed observation, not later feedback")
	_check(not rows[2].get("observed", true), "terminal review does not score an unobserved target as a negative result")


func _test_evaluator_sentinel_excluded_from_terminal_and_export() -> void:
	const sentinel := "EVALUATOR_ONLY_SENTINEL_7F31"
	const session_id := "evaluator-sentinel-exclusion"
	var fs := MemoryTraceFileSystem.new()
	var owner := ExperimentSessionOwner.new(SessionTraceStore.new(fs))
	root.add_child(owner)
	var started: Dictionary = owner.begin_recording(true, session_id, {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "sentinel-fixture"
	})
	_check(started.get("ok", false), "sentinel exclusion fixture starts")
	_check(owner.record_model_commitment({
		"causal_claim": "A connection transmits vibration",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection, the receiver remains unchanged"
	}).get("valid", false), "sentinel exclusion fixture commits the participant model")
	_check(owner.reveal_b().get("valid", false), "sentinel exclusion fixture reveals B")
	_check(owner.commit_forecast(_valid_a_to_b_forecasts()).get("valid", false), "sentinel exclusion fixture commits the blind forecast")
	_check(owner.begin_holdout_transfer().get("valid", false), "sentinel exclusion fixture enters holdout transfer")
	var recorder: SessionEventRecorder = owner.coordinator.recording_session._recorder
	var producer: ParticipantEventProducer = owner.get_event_producer()
	var before_rejected_inputs := recorder.get_events().size()
	var rejected_action: Dictionary = recorder.append_event("action_attempted", owner.elapsed_ms(), {
		"intent": "reattach_cable",
		"object_ids": ["object_02"],
		"evaluator_sentinel": sentinel
	})
	_check(not rejected_action.get("valid", true) and recorder.get_events().size() == before_rejected_inputs, "recorder rejects evaluator-only sentinel fields on participant actions")
	var rejected_observation: Dictionary = recorder.append_event("observation_exposed", owner.elapsed_ms(), {
		"observation_id": "object_01",
		"content": "low",
		"evaluator_sentinel": sentinel
	})
	_check(not rejected_observation.get("valid", true) and recorder.get_events().size() == before_rejected_inputs, "recorder rejects evaluator-only sentinel fields on participant observations")
	_check(producer.record_observation_shown("object_01", "low", owner.elapsed_ms()).get("valid", false), "sentinel fixture records a valid participant-visible observation")
	var tainted_events: Array[Dictionary] = recorder.get_events()
	tainted_events[0]["evaluator_sentinel"] = sentinel
	var forecast_index := -1
	for index in range(tainted_events.size()):
		if str(tainted_events[index].get("event_type", "")) == "forecast_committed":
			forecast_index = index
			break
	if forecast_index >= 0:
		tainted_events[forecast_index]["payload"]["evaluator_sentinel"] = sentinel
	var review: Dictionary = HeldOutRoom.build_terminal_review(tainted_events)
	_check(review.get("valid", false) and not JSON.stringify(review).contains(sentinel), "terminal review output excludes evaluator-only sentinel fields")
	var finished: Dictionary = owner.finish()
	_check(finished.get("ok", false), "sentinel exclusion fixture finishes")
	var saved: Dictionary = owner.save_completed_trace(true)
	_check(saved.get("ok", false), "sentinel exclusion fixture saves with explicit export consent")
	var exported_text := ""
	for file_content in fs.files.values():
		exported_text += str(file_content)
	_check(not exported_text.contains(sentinel), "exported participant trace excludes evaluator-only sentinel fields")
	var loaded: Dictionary = owner.load_saved_trace(session_id)
	_check(loaded.get("ok", false), "sentinel exclusion fixture reloads exported trace")
	if loaded.get("ok", false):
		var restored: SessionEventRecorder = loaded.get("recorder")
		_check(restored.get_events() == recorder.get_events(), "sentinel-free export preserves the exact participant event sequence")
	_check(owner.reset_session().get("ok", false), "sentinel exclusion fixture resets after export")
	owner.queue_free()
	await process_frame

func _test_a_to_b_forecast_gate_and_intervention_order() -> void:
	var recorder := SessionEventRecorder.new("a-to-b-forecast-gate", "unprompted_exploration", "a_to_b_transfer_v3")
	var start := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"}
	_check(recorder.append_event("session_started", 0, start).get("valid", false), "A-to-B forecast fixture starts")
	_check(recorder.append_event("model_committed", 1, {"causal_claim": "A transmits the signal", "alternative_hypothesis": "A and B share a hidden cause", "counterfactual": "Without A the signal is absent"}).get("valid", false), "A-to-B forecast fixture commits a causal model")
	_check(recorder.transition_phase("forecast_trial", 2).get("valid", false), "A-to-B forecast phase begins after Commitment")
	var early_observation := recorder.append_event("observation_exposed", 3, {"observation_id": "object_01", "content": "weak"})
	_check(not early_observation.get("valid", true) and recorder.get_events().size() == 3, "B observation is rejected before the forecast")
	var early_action := recorder.append_event("action_attempted", 3, {"intent": "reattach_cable", "object_ids": ["object_02"]})
	_check(not early_action.get("valid", true) and recorder.get_events().size() == 3, "B intervention is rejected before the forecast")
	_check(not recorder.transition_phase("holdout_transfer", 3).get("valid", true), "holdout transfer is blocked until a forecast is committed")
	var incomplete := recorder.append_event("forecast_committed", 3, {"forecasts": {"object_01": {"kind": "categorical", "category": "weak"}}})
	_check(not incomplete.get("valid", true) and recorder.get_events().size() == 3, "incomplete target coverage is rejected atomically")
	var committed_forecast := recorder.append_event("forecast_committed", 3, {"forecasts": _valid_a_to_b_forecasts()})
	_check(committed_forecast.get("valid", false), "complete categorical forecasts for all five neutral targets are committed")
	var duplicate_forecast := recorder.append_event("forecast_committed", 4, {"forecasts": _valid_a_to_b_forecasts()})
	_check(not duplicate_forecast.get("valid", true), "A-to-B forecast can only be committed once")
	_check(recorder.transition_phase("holdout_transfer", 4).get("valid", false), "holdout transfer begins only after the complete forecast")
	var rejected_attempt := recorder.append_event("action_attempted", 5, {"intent": "reattach_cable", "object_ids": ["object_02"]})
	var rejected_resolution := recorder.append_event("action_resolved", 6, {"attempt_sequence": int(rejected_attempt.get("event", {}).get("sequence", -1)), "accepted": false, "rejection_category": "invalid_target", "resulting_world_revision": 0, "interaction_stage": "rejected_attempt"})
	_check(rejected_attempt.get("valid", false) and rejected_resolution.get("valid", false), "rejected first attempt is recorded without claiming an intervention")
	_check(recorder.get_holdout_intervention_count() == 0, "rejected attempt does not increment accepted intervention count")
	var first_attempt := recorder.append_event("action_attempted", 7, {"intent": "reattach_cable", "object_ids": ["object_02"]})
	var wrong_first_stage := recorder.append_event("action_resolved", 8, {"attempt_sequence": int(first_attempt.get("event", {}).get("sequence", -1)), "accepted": true, "rejection_category": "none", "resulting_world_revision": 1, "interaction_stage": "adaptation"})
	_check(not wrong_first_stage.get("valid", true), "first accepted topology intervention cannot be mislabeled as adaptation")
	var first_resolution := recorder.append_event("action_resolved", 8, {"attempt_sequence": int(first_attempt.get("event", {}).get("sequence", -1)), "accepted": true, "rejection_category": "none", "resulting_world_revision": 1, "interaction_stage": "first_accepted_intervention"})
	_check(first_attempt.get("valid", false) and first_resolution.get("valid", false), "first accepted B intervention is tagged on resolution")
	_check(recorder.get_holdout_intervention_count() == 1, "only accepted B resolution increments intervention count")
	var later_rejected_attempt := recorder.append_event("action_attempted", 9, {"intent": "reattach_cable", "object_ids": ["object_02"]})
	var later_rejected := recorder.append_event("action_resolved", 10, {"attempt_sequence": int(later_rejected_attempt.get("event", {}).get("sequence", -1)), "accepted": false, "rejection_category": "occupied", "resulting_world_revision": 1, "interaction_stage": "rejected_attempt"})
	_check(later_rejected.get("valid", false) and recorder.get_holdout_intervention_count() == 1, "later rejected attempt remains distinct from adaptation")
	var adaptation_attempt := recorder.append_event("action_attempted", 11, {"intent": "reattach_cable", "object_ids": ["object_02"]})
	var adaptation := recorder.append_event("action_resolved", 12, {"attempt_sequence": int(adaptation_attempt.get("event", {}).get("sequence", -1)), "accepted": true, "rejection_category": "none", "resulting_world_revision": 2, "interaction_stage": "adaptation"})
	_check(adaptation_attempt.get("valid", false) and adaptation.get("valid", false), "later accepted B intervention is tagged as adaptation")
	_check(recorder.get_holdout_intervention_count() == 2, "accepted intervention count excludes rejected attempts")
	var restored := SessionEventRecorder.new("a-to-b-forecast-gate")
	var replayed := restored.load_json(recorder.to_json())
	_check(replayed.get("valid", false) and restored.get_holdout_intervention_count() == 2, "serialized trace replay preserves accepted intervention count and ordering")

func _test_a_to_b_v2_legacy_attempt_stage() -> void:
	var recorder := SessionEventRecorder.new("a-to-b-v2-legacy", "unprompted_exploration", "a_to_b_transfer_v2")
	var start := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "legacy-fixture"}
	_check(recorder.append_event("session_started", 0, start).get("valid", false), "legacy v2 profile remains readable")
	_check(recorder.append_event("model_committed", 1, {"causal_claim": "A causes B", "alternative_hypothesis": "shared cause", "counterfactual": "Without A, B changes"}).get("valid", false), "legacy v2 Commitment remains valid")
	_check(recorder.transition_phase("forecast_trial", 2).get("valid", false), "legacy v2 forecast phase remains valid")
	_check(recorder.append_event("forecast_committed", 3, {"forecasts": _valid_a_to_b_forecasts()}).get("valid", false), "legacy v2 forecast remains valid")
	_check(recorder.transition_phase("holdout_transfer", 4).get("valid", false), "legacy v2 enters holdout transfer")
	var first := recorder.append_event("action_attempted", 5, {"intent": "reattach_cable", "object_ids": ["object_02"], "interaction_stage": "first_intervention"})
	var later := recorder.append_event("action_attempted", 6, {"intent": "reattach_cable", "object_ids": ["object_02"], "interaction_stage": "adaptation"})
	_check(first.get("valid", false) and later.get("valid", false), "legacy v2 retains attempt-time first_intervention and adaptation tags")
	_check(recorder.get_holdout_intervention_count() == 2, "legacy v2 retains its historical attempt counter semantics")
	var restored := SessionEventRecorder.new("a-to-b-v2-legacy")
	var replayed := restored.load_json(recorder.to_json())
	_check(replayed.get("valid", false) and restored.get_holdout_intervention_count() == 2, "legacy v2 traces replay with their original interaction semantics")

func _test_schema_v5_protocol_commitment_and_v4_compatibility() -> void:
	var start_payload := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"}
	var generic = SessionEventRecorder.new("v4-generic")
	var generic_start: Dictionary = generic.append_event("session_started", 0, start_payload)
	_check(generic_start.get("valid", false) and generic_start["event"]["payload"]["protocol_profile"] == "generic_v1", "schema v5 retains explicit generic protocol profiles")
	_check(generic.transition_phase("forecast_trial", 1).get("valid", false), "generic profile preserves existing phase transition behavior")
	_check(not generic.append_event("model_committed", 2, {"causal_claim": "x", "alternative_hypothesis": "y", "counterfactual": "z"}).get("valid", true), "generic profile rejects causal model commitment")
	var skipped = SessionEventRecorder.new("v4-skipped", "forecast_trial", "a_to_b_transfer_v1")
	_check(not skipped.append_event("session_started", 0, start_payload).get("valid", true), "A-to-B profile cannot start after the exploration phase")
	var transfer = SessionEventRecorder.new("v4-transfer", "unprompted_exploration", "a_to_b_transfer_v1")
	_check(transfer.append_event("session_started", 0, start_payload).get("valid", false), "A-to-B profile starts with explicit profile")
	_check(not transfer.transition_phase("forecast_trial", 1).get("valid", true), "A-to-B cannot enter forecast trial before commitment")
	_check(not transfer.append_event("model_committed", 1, {"causal_claim": " ", "alternative_hypothesis": "alt", "counterfactual": "if"}).get("valid", true), "blank causal claim is rejected")
	_check(transfer.get_events().size() == 1, "invalid commitment leaves trace unchanged")
	_check(not transfer.append_event("model_committed", 1, {"causal_claim": "x".repeat(1001), "alternative_hypothesis": "alt", "counterfactual": "if"}).get("valid", true), "overlong causal claim is rejected")
	var commitment: Dictionary = transfer.append_event("model_committed", 1, {"causal_claim": "  A causes B  ", "alternative_hypothesis": "  common cause  ", "counterfactual": "  Without A, B would not change.  "})
	_check(commitment.get("valid", false), "A-to-B accepts one complete causal commitment")
	if commitment.get("valid", false):
		_check(commitment["event"]["payload"]["causal_claim"] == "A causes B", "commitment text is trimmed before persistence")
	_check(not transfer.append_event("model_committed", 2, {"causal_claim": "again", "alternative_hypothesis": "alt", "counterfactual": "if"}).get("valid", true), "A-to-B rejects duplicate commitment")
	_check(transfer.transition_phase("forecast_trial", 2).get("valid", false), "A-to-B permits forecast trial after commitment")
	var legacy_v4_envelope = JSON.parse_string(transfer.to_json())
	legacy_v4_envelope["schema_version"] = 4
	for legacy_event in legacy_v4_envelope["events"]:
		legacy_event["schema_version"] = 4
	var v4_restored := SessionEventRecorder.new("v4-transfer")
	var v4_result: Dictionary = v4_restored.load_json(JSON.stringify(legacy_v4_envelope))
	_check(v4_result.get("valid", false) and v4_restored.protocol_profile == "a_to_b_transfer_v1" and v4_restored.get_events()[0].get("schema_version") == 5, "schema v4 traces migrate without losing their protocol profile")
	var restored = SessionEventRecorder.new("v4-transfer")
	var restored_result: Dictionary = restored.load_json(transfer.to_json())
	_check(restored_result.get("valid", false) and restored.protocol_profile == "a_to_b_transfer_v1" and restored.get_events() == transfer.get_events(), "schema v5 replay preserves profile and commitment")
	var tampered = JSON.parse_string(transfer.to_json())
	tampered["events"] = tampered["events"].filter(func(event): return event.get("event_type") != "model_committed")
	var atomic = SessionEventRecorder.new("v4-transfer")
	var rejected_replay: Dictionary = atomic.load_json(JSON.stringify(tampered))
	_check(not rejected_replay.get("valid", true) and atomic.get_events().is_empty() and atomic.phase == "unprompted_exploration" and atomic.protocol_profile == "generic_v1" and atomic._last_elapsed_ms == -1 and atomic._model_committed_sequence == -1, "A-to-B replay rejects missing commitment without mutating destination state")
	var mismatched_envelope = JSON.parse_string(transfer.to_json())
	mismatched_envelope["protocol_profile"] = "generic_v1"
	var mismatch_target = SessionEventRecorder.new("v4-transfer")
	_check(not mismatch_target.load_json(JSON.stringify(mismatched_envelope)).get("valid", true) and mismatch_target.get_events().is_empty(), "schema v5 replay rejects a profile mismatch between envelope and start event")
	var missing_start_profile = JSON.parse_string(transfer.to_json())
	missing_start_profile["events"][0]["payload"].erase("protocol_profile")
	var missing_profile_target = SessionEventRecorder.new("v4-transfer")
	_check(not missing_profile_target.load_json(JSON.stringify(missing_start_profile)).get("valid", true) and missing_profile_target.get_events().is_empty(), "schema v5 replay rejects a missing start-event profile")
	var legacy_events := [{"schema_version": 3, "session_id": "v3-session", "sequence": 0, "elapsed_ms": 0, "phase": "unprompted_exploration", "event_type": "session_started", "payload": start_payload}]
	var legacy = SessionEventRecorder.new("v3-session")
	var legacy_result: Dictionary = legacy.load_json(JSON.stringify({"schema_version": 3, "session_id": "v3-session", "phase": "unprompted_exploration", "events": legacy_events}))
	_check(legacy_result.get("valid", false) and legacy.protocol_profile == "generic_v1", "schema v3 imports as generic profile")
	_check(not legacy.get_events().any(func(event): return event.get("event_type") == "model_committed"), "schema v3 migration never fabricates participant commitment")

func _test_post_feedback_belief_revision() -> void:
	var owner := ExperimentSessionOwner.new()
	root.add_child(owner)
	var started: Dictionary = owner.begin_recording(true, "belief-revision-test", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "belief-revision"
	})
	_check(started.get("ok", false), "belief revision fixture starts with explicit recording consent")
	var producer: ParticipantEventProducer = owner.get_event_producer()
	var a_observation: Dictionary = producer.record_observation_shown("object_01", "low", owner.elapsed_ms())
	_check(a_observation.get("valid", false), "belief revision fixture records an A observation")
	var a_observation_sequence := int(a_observation.get("event", {}).get("sequence", -1))
	var original_commitment := {
		"causal_claim": "The connected cable transmits vibration",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection, the receiver remains unchanged"
	}
	_check(owner.record_model_commitment(original_commitment).get("valid", false), "belief revision fixture records the original Commitment")
	_check(owner.reveal_b().get("valid", false), "belief revision fixture enters B forecast phase")
	var original_forecasts := _valid_a_to_b_forecasts()
	_check(owner.commit_forecast(original_forecasts).get("valid", false), "belief revision fixture freezes the original five-target Forecast")
	_check(owner.begin_holdout_transfer().get("valid", false), "belief revision fixture enters holdout transfer")
	var recorder: SessionEventRecorder = owner.coordinator.recording_session._recorder
	var original_commitment_event := recorder.get_events()[2]
	var original_forecast_event := recorder.get_events()[4]
	var no_observation: Dictionary = owner.record_post_feedback_belief_revision([], {
		"causal_claim": "The connection position affects signal strength",
		"alternative_hypothesis": "The receiver has a nonlinear threshold",
		"counterfactual": "Moving the connection would change the received intensity"
	})
	_check(not no_observation.get("valid", true), "belief revision is rejected before any B observation")
	var a_only: Dictionary = owner.record_post_feedback_belief_revision([a_observation_sequence], {
		"causal_claim": "The connection position affects signal strength",
		"alternative_hypothesis": "The receiver has a nonlinear threshold",
		"counterfactual": "Moving the connection would change the received intensity"
	})
	_check(not a_only.get("valid", true), "belief revision cannot cite an A observation as post-feedback B evidence")
	var first_observation: Dictionary = producer.record_observation_shown("object_02", "medium", owner.elapsed_ms())
	_check(first_observation.get("valid", false), "belief revision fixture records its first B observation")
	var first_observation_sequence := int(first_observation.get("event", {}).get("sequence", -1))
	var sentinel_revision: Dictionary = owner.record_post_feedback_belief_revision([first_observation_sequence], {
		"causal_claim": "The connection position affects signal strength",
		"alternative_hypothesis": "The receiver has a nonlinear threshold",
		"counterfactual": "Moving the connection would change the received intensity",
		"evaluator_sentinel": "must-be-rejected"
	})
	_check(not sentinel_revision.get("valid", true), "belief revision rejects evaluator-only and unknown fields")
	var first_revision: Dictionary = owner.record_post_feedback_belief_revision([first_observation_sequence], {
		"causal_claim": "Connection position affects signal strength",
		"alternative_hypothesis": "The receiver has a nonlinear threshold",
		"counterfactual": "Moving the connection would change the received intensity"
	})
	_check(first_revision.get("valid", false) and first_revision.get("event", {}).get("event_type") == "belief_revised", "first post-feedback belief revision is appended as a new event")
	_check(first_revision.get("event", {}).get("payload", {}).get("revision_index") == 1, "first belief revision receives revision index one")
	_check(first_revision.get("event", {}).get("payload", {}).get("commitment_sequence") == original_commitment_event.get("sequence"), "belief revision explicitly references the original Commitment sequence")
	var second_observation: Dictionary = producer.record_observation_shown("object_03", "strong", owner.elapsed_ms())
	_check(second_observation.get("valid", false), "belief revision fixture records a second B observation")
	var second_observation_sequence := int(second_observation.get("event", {}).get("sequence", -1))
	var second_revision: Dictionary = owner.record_post_feedback_belief_revision([first_observation_sequence, second_observation_sequence], {
		"causal_claim": "Connection position and receiver threshold jointly affect signal strength",
		"alternative_hypothesis": "The observed change may depend on both connection and strike force",
		"counterfactual": "Changing only the connection while holding strike force fixed would isolate its contribution"
	})
	_check(second_revision.get("valid", false) and second_revision.get("event", {}).get("payload", {}).get("revision_index") == 2, "subsequent belief revisions append with a monotonic index")
	var recorder_events := recorder.get_events()
	_check(recorder.get_belief_revision_count() == 2, "recorder indexes both appended belief revisions")
	_check(recorder_events[2].get("payload") == original_commitment_event.get("payload"), "post-feedback revisions never mutate the original Commitment")
	_check(recorder_events[4].get("payload") == original_forecast_event.get("payload"), "post-feedback revisions never mutate the original five-target Forecast")
	_check(recorder_events[first_revision.get("event", {}).get("sequence", -1)].get("payload", {}).get("observation_sequences") == [first_observation_sequence], "first revision preserves its exact B observation reference")
	var restored := SessionEventRecorder.new("belief-revision-test")
	var revision_json := recorder.to_json()
	var replayed: Dictionary = restored.load_json(revision_json)
	if not replayed.get("valid", false) or restored.get_events() != recorder_events or restored.get_belief_revision_count() != 2:
		var restored_events := restored.get_events()
		var expected_types: Array = recorder_events.map(func(event): return event.get("event_type"))
		var actual_types: Array = restored_events.map(func(event): return event.get("event_type"))
		print("BELIEF REVISION REPLAY DIAGNOSTIC: result=%s expected_count=2 actual_count=%d expected_types=%s actual_types=%s json_equal=%s" % [str(replayed), restored.get_belief_revision_count(), str(expected_types), str(actual_types), str(JSON.stringify(recorder_events) == JSON.stringify(restored_events))])
		for event_index in range(mini(recorder_events.size(), restored_events.size())):
			if recorder_events[event_index] != restored_events[event_index]:
				print("BELIEF REVISION EVENT DIFF %d: expected=%s actual=%s" % [event_index, str(recorder_events[event_index]), str(restored_events[event_index])])
	_check(replayed.get("valid", false) and restored.get_events() == recorder_events and restored.get_belief_revision_count() == 2, "schema v5 JSON replay preserves append-only belief revisions and indexes")
	var downgraded_envelope = JSON.parse_string(recorder.to_json())
	downgraded_envelope["schema_version"] = 4
	for downgraded_event in downgraded_envelope["events"]:
		downgraded_event["schema_version"] = 4
	var downgraded_target := SessionEventRecorder.new("belief-revision-test")
	var downgraded_result: Dictionary = downgraded_target.load_json(JSON.stringify(downgraded_envelope))
	_check(not downgraded_result.get("valid", true) and downgraded_target.get_events().is_empty(), "schema v4 replay rejects a v5 belief revision event atomically")
	owner.abandon()
	owner.reset_session()
	owner.queue_free()
	await process_frame


func _test_session_trace_store_consent_round_trip_and_recovery() -> void:
	var fs := MemoryTraceFileSystem.new()
	var store := SessionTraceStore.new(fs)
	var recorder = SessionEventRecorder.new("trace-test")
	recorder.append_event("session_started", 0, {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"})
	var denied: Dictionary = store.save_trace(recorder, false)
	_check(not denied.get("ok", true) and fs.files.is_empty(), "trace store performs no write without explicit consent")
	var saved: Dictionary = store.save_trace(recorder, true)
	_check(saved.get("ok", false), "trace store saves a consented participant trace")
	var loaded: Dictionary = store.load_trace("trace-test")
	_check(loaded.get("ok", false), "trace store restores a saved trace into a fresh recorder")
	if loaded.get("ok", false):
		_check(loaded["recorder"].get_events() == recorder.get_events(), "saved trace preserves ordered events")
	var final_path := "user://session_traces/trace-test.json"
	var original_bytes: String = fs.files.get(final_path, "")
	recorder.append_event("action_attempted", 1, {"intent": "inspect", "object_ids": []})
	fs.fail_rename_source_suffix = ".tmp"
	var failed_replace: Dictionary = store.save_trace(recorder, true)
	_check(not failed_replace.get("ok", true), "trace store reports a failed staged replacement")
	_check(fs.files.get(final_path, "") == original_bytes, "failed replacement preserves the previous valid trace")
	_check(not fs.files.has(final_path + ".tmp") and not fs.files.has(final_path + ".bak"), "failed replacement cleans temporary files after successful recovery")
	fs.fail_rename_source_suffix = ""
	fs.fail_write = true
	var failed_write: Dictionary = store.save_trace(recorder, true)
	_check(not failed_write.get("ok", true), "trace store reports write failure")
	_check(fs.files.get(final_path, "") == original_bytes, "write failure leaves the previous valid trace unchanged")
	_check(not store.load_trace("../trace-test").get("ok", true), "trace store rejects path traversal in session identifiers")

	var export_denied: Dictionary = store.export_trace(recorder, false)
	_check(not export_denied.get("ok", true), "trace export requires separate explicit consent")
	var exported: Dictionary = store.export_trace(recorder, true)
	_check(exported.get("ok", false) and exported.get("file_name", "") == "trace-test.json", "explicit export returns a portable participant trace")
	_check(str(exported.get("content", "")).contains("action_attempted") and not str(exported.get("content", "")).contains("evaluator_secret"), "export serializes participant events without evaluator-only fixture data")
	_check(recorder.get_events().size() == 2, "export does not mutate the source recorder")
	var denied_delete: Dictionary = store.delete_trace("trace-test", false)
	_check(not denied_delete.get("ok", true) and fs.files.has(final_path), "trace deletion requires separate explicit consent")
	fs.files[final_path + ".tmp"] = "stale"
	fs.files[final_path + ".bak"] = "backup"
	var deleted: Dictionary = store.delete_trace("trace-test", true)
	_check(deleted.get("ok", false) and not fs.exists(final_path) and not fs.exists(final_path + ".tmp") and not fs.exists(final_path + ".bak"), "delete removes final, temporary and backup files and verifies absence")
	var repeated_delete: Dictionary = store.delete_trace("trace-test", true)
	_check(repeated_delete.get("ok", false), "deleting an already absent trace is idempotent")
	fs.files[final_path] = original_bytes
	fs.fail_remove_path = final_path
	var failed_delete: Dictionary = store.delete_trace("trace-test", true)
	_check(not failed_delete.get("ok", true) and fs.exists(final_path), "delete failure is surfaced without claiming success")
	fs.fail_remove_path = ""
	var cleaned: Dictionary = store.delete_trace("trace-test", true)
	_check(cleaned.get("ok", false) and not fs.exists(final_path), "trace can be deleted after the injected failure is removed")


func _test_session_trace_store_discovery_validation_and_ordering() -> void:
	var fs := MemoryTraceFileSystem.new()
	var store := SessionTraceStore.new(fs)
	var empty: Dictionary = store.list_traces()
	_check(empty.get("ok", false) and empty.get("traces", []).is_empty(), "trace discovery handles an empty directory")
	for session_id in ["zeta", "alpha", "forecast"]:
		var phase := "forecast_trial" if session_id == "forecast" else "unprompted_exploration"
		var recorder = SessionEventRecorder.new(session_id, phase)
		recorder.append_event("session_started", 0, {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"})
		recorder.append_event("action_attempted", 125, {"intent": "inspect", "object_ids": []})
		_check(store.save_trace(recorder, true).get("ok", false), "trace discovery fixture is saved: " + session_id)
	fs.files["user://session_traces/corrupt.json"] = "{not-json"
	fs.files["user://session_traces/large.json"] = "x".repeat(SessionTraceStore.MAX_TRACE_BYTES + 1)
	fs.files["user://session_traces/bad name.json"] = "{}"
	fs.files["user://session_traces/alpha.json.tmp"] = "temporary"
	fs.files["user://session_traces/zeta.json.bak"] = "backup"
	fs.files["user://session_traces/nested/hidden.json"] = fs.files["user://session_traces/alpha.json"]
	var unreadable = SessionEventRecorder.new("unreadable")
	unreadable.append_event("session_started", 0, {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"})
	store.save_trace(unreadable, true)
	fs.fail_read_path = "user://session_traces/unreadable.json"
	var listed: Dictionary = store.list_traces()
	_check(listed.get("ok", false), "trace discovery succeeds with mixed directory contents")
	var ids: Array[String] = []
	for summary in listed.get("traces", []):
		ids.append(str(summary.get("session_id", "")))
	_check(ids == ["alpha", "forecast", "zeta"], "trace discovery returns only valid direct-child records in deterministic order")
	_check(listed.get("invalid", []).size() == 3, "trace discovery reports malformed, oversized and unreadable candidate records")
	var safe_summary: Dictionary = listed.get("traces", [])[0] if not listed.get("traces", []).is_empty() else {}
	_check(safe_summary.keys().size() == 4 and safe_summary.has("event_count") and not safe_summary.has("events"), "trace discovery exposes only participant-safe summary fields")
	_check(safe_summary.get("duration_ms", -1) == 125, "trace discovery reports duration from validated event timestamps")
	fs.fail_list = true
	var failed_listing: Dictionary = store.list_traces()
	_check(not failed_listing.get("ok", true), "trace discovery surfaces filesystem listing failure")
	fs.fail_list = false
	for index in range(SessionTraceStore.MAX_TRACE_ENTRIES + 1):
		fs.files["user://session_traces/bulk-%03d.tmp" % index] = "temporary"
	var overflow: Dictionary = store.list_traces()
	_check(not overflow.get("ok", true) and overflow.get("limit", 0) == SessionTraceStore.MAX_TRACE_ENTRIES, "trace discovery rejects directories exceeding the entry limit")



func _test_session_trace_store_aggregate_scan_budget() -> void:
	var fs := MemoryTraceFileSystem.new()
	var store := SessionTraceStore.new(fs)
	for index in range(17):
		var session_id := "budget-%02d" % index
		fs.files["user://session_traces/" + session_id + ".json"] = JSON.stringify("x".repeat(SessionTraceStore.MAX_TRACE_BYTES - 2))
	var reads_before := fs.read_count
	var result: Dictionary = store.list_traces()
	_check(not result.get("ok", true), "trace discovery rejects aggregate candidate bytes above its budget")
	_check(result.get("limit_bytes", 0) == SessionTraceStore.MAX_TRACE_TOTAL_BYTES, "aggregate trace scan reports its byte ceiling")
	_check(result.get("observed_bytes", 0) > SessionTraceStore.MAX_TRACE_TOTAL_BYTES, "aggregate trace scan reports the first over-budget total")
	_check(not result.has("traces"), "aggregate overflow does not return a misleading partial overview")
	_check(fs.read_count == reads_before, "aggregate overflow is rejected before any candidate file is read")


func _test_session_recording_consent_gate() -> void:
	var session := SessionRecordingSession.new()
	var denied: Dictionary = session.start(false, "consent-denied", "unprompted_exploration", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"
	})
	_check(not denied.get("ok", true), "recording session refuses to start without recording consent")
	_check(not session.is_recording(), "declined recording consent creates no active recorder")
	var denied_event: Dictionary = session.record_event("action_attempted", 1, {"intent": "inspect", "object_ids": []})
	_check(not denied_event.get("valid", true), "event capture is rejected when recording consent is absent")
	var denied_transition: Dictionary = session.transition_phase("forecast_trial", 2)
	_check(not denied_transition.get("valid", true), "phase transition is rejected when recording consent is absent")

	var started: Dictionary = session.start(true, "consent-granted", "unprompted_exploration", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"
	})
	_check(started.get("ok", false) and session.is_recording(), "explicit recording consent starts a session")
	var recorded: Dictionary = session.record_event("action_attempted", 1, {"intent": "inspect", "object_ids": []})
	_check(recorded.get("valid", false), "consented session accepts an event through the lifecycle gate")
	var transitioned: Dictionary = session.transition_phase("forecast_trial", 2)
	_check(transitioned.get("valid", false), "consented session accepts a phase transition through the lifecycle gate")
	var completed: Dictionary = session.finish()
	_check(completed.get("ok", false) and not session.is_recording(), "finish closes the recording gate")
	_check(completed.get("recorder").get_events().size() == 4, "completed session retains its participant trace for explicit persistence")
	var after_finish: Dictionary = session.record_event("action_attempted", 2, {"intent": "inspect", "object_ids": []})
	_check(not after_finish.get("valid", true), "event capture is rejected after session completion")



func _test_session_recording_profile_lifecycle() -> void:
	var session := SessionRecordingSession.new()
	var start_payload := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"}
	var started: Dictionary = session.start(true, "lifecycle-transfer", "unprompted_exploration", start_payload, "a_to_b_transfer_v1")
	_check(started.get("ok", false), "recording lifecycle starts an explicitly consented A-to-B profile")
	_check(not session.transition_phase("forecast_trial", 1).get("valid", true), "recording lifecycle enforces A-to-B commitment gate")
	var commitment: Dictionary = session.record_event("model_committed", 1, {"causal_claim": "A causes B", "alternative_hypothesis": "shared cause", "counterfactual": "Without A, B would not change"})
	_check(commitment.get("valid", false), "recording lifecycle accepts a valid causal commitment")
	_check(session.transition_phase("forecast_trial", 2).get("valid", false), "recording lifecycle permits phase transition after commitment")
	var transferred: Dictionary = session.transition_phase("holdout_transfer", 3)
	_check(transferred.get("valid", false), "A-to-B lifecycle enters holdout transfer before completion")
	var finished: Dictionary = session.finish()
	_check(finished.get("ok", false) and finished["recorder"].protocol_profile == "a_to_b_transfer_v1" and finished["recorder"].get_terminal_outcome() == "completed", "finished lifecycle preserves the A-to-B profile and terminal outcome")
func _test_participant_projection_is_allowlisted() -> void:
	var packed := load("res://scenes/held_out_room.tscn") as PackedScene
	if packed == null:
		_check(false, "participant projection fixture scene loads")
		return
	var room := packed.instantiate() as HeldOutRoom
	root.add_child(room)
	await process_frame
	var projection: Dictionary = room.participant_projection
	_check(projection.get("valid", false) and projection.get("nodes", {}).size() == 8, "participant projection builds eight visible neutral ports")
	_check(projection.get("revision", -1) == room.graph.revision, "participant projection tracks the authoritative graph revision")
	var safe_fields := true
	for node in projection.get("nodes", {}).values():
		if node.has("component_id") or node.has("compatibility_class") or node.has("capacity"):
			safe_fields = false
	_check(safe_fields, "participant nodes expose no graph component metadata or port constraints")
	var edge_fields_safe := true
	for edge in projection.get("edges", []):
		if edge.has("coupling") or edge.has("edge_id") or edge.keys().size() != 3:
			edge_fields_safe = false
	_check(edge_fields_safe, "participant edges expose only endpoints and visible edge kind")
	var poisoned: Dictionary = room.render_projection.duplicate(true)
	poisoned["evaluator_secret"] = "answer-key-sentinel"
	var first_key: String = poisoned["nodes"].keys()[0]
	poisoned["nodes"][first_key]["evaluator_secret"] = "answer-key-sentinel"
	var first_edge: Dictionary = poisoned["edges"][0]
	first_edge["evaluator_secret"] = "answer-key-sentinel"
	poisoned["edges"][0] = first_edge
	var rebuilt: Dictionary = ParticipantProjection.build(poisoned, HeldOutRoom.PORT_POSITIONS, HeldOutRoom.LABELS)
	var serialized := JSON.stringify(rebuilt)
	_check(rebuilt.get("valid", false) and not serialized.contains("answer-key-sentinel"), "participant projection strips evaluator-only sentinel fields at every input level")
	_check(room.participant_projection.get("nodes", {}).size() == room.render_projection.get("nodes", {}).size(), "room rendering projection preserves all visible port nodes")
	room.queue_free()
	await process_frame

func _test_participant_observation_presentation_is_safe() -> void:
	var labels := {"object_01": "部品A", "object_03": "部品C"}
	var raw := {
		"node_id": JSON.stringify(["object_03", "contact"]),
		"intensity": "medium",
		"amplitude": 0.8125,
		"path": ["private-node-a", "private-node-b"],
		"evaluator_secret": "sentinel"
	}
	var presentation: Dictionary = ParticipantObservationPresentation.from_model_observation(raw, labels)
	_check(presentation.get("valid", false), "participant observation presentation accepts an allowlisted qualitative result")
	_check(presentation.get("display_text", "") == "部品C：中程度", "participant observation DTO produces the exact player-facing qualitative text")
	_check(presentation.get("observation_id", "") == "object_03" and presentation.get("intensity", "") == "medium", "participant observation DTO retains only the neutral ID and displayed category")
	_check(not presentation.has("amplitude") and not presentation.has("path") and not presentation.has("evaluator_secret"), "participant observation DTO excludes physical and evaluator-only fields")
	_check(not ParticipantObservationPresentation.from_model_observation({"node_id": "not-json", "intensity": "low"}, labels).get("valid", true), "participant observation DTO rejects malformed node identity")
	_check(not ParticipantObservationPresentation.from_model_observation({"node_id": JSON.stringify(["suspended_plate", "contact"]), "intensity": "low"}, labels).get("valid", true), "participant observation DTO rejects evaluator-semantic object IDs")
	_check(not ParticipantObservationPresentation.from_model_observation({"node_id": JSON.stringify(["object_03", "contact"]), "intensity": "target_reached"}, labels).get("valid", true), "participant observation DTO rejects unrecognized qualitative categories")




func _test_terminal_outcome_is_durable() -> void:
	var start_payload := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "terminal-fixture"}
	var premature := SessionRecordingSession.new()
	_check(premature.start(true, "terminal-premature", "unprompted_exploration", start_payload, "a_to_b_transfer_v1").get("ok", false), "terminal fixture starts with consent")
	var premature_finish: Dictionary = premature.finish("completed")
	_check(not premature_finish.get("ok", true) and premature.is_recording(), "completed outcome is rejected before holdout transfer without closing the session")
	_check(premature._recorder.get_terminal_outcome().is_empty(), "rejected completion does not append a terminal event")

	var abandoned := SessionRecordingSession.new()
	_check(abandoned.start(true, "terminal-abandoned", "unprompted_exploration", start_payload).get("ok", false), "abandonment fixture starts")
	var abandoned_finish: Dictionary = abandoned.finish("abandoned")
	_check(abandoned_finish.get("ok", false) and abandoned_finish.get("outcome") == "abandoned", "abandonment appends a durable terminal outcome")
	var abandoned_recorder: SessionEventRecorder = abandoned_finish.get("recorder")
	_check(abandoned_recorder.get_terminal_outcome() == "abandoned" and abandoned_recorder.get_events().size() == 2, "abandoned trace contains session_started and session_ended")
	var after_terminal: Dictionary = abandoned_recorder.append_event("action_attempted", 10, {"intent": "inspect", "object_ids": []})
	_check(not after_terminal.get("valid", true), "terminal trace rejects subsequent participant events")
	var restored := SessionEventRecorder.new("terminal-abandoned")
	var reload: Dictionary = restored.load_json(abandoned_recorder.to_json())
	_check(reload.get("valid", false) and restored.get_terminal_outcome() == "abandoned", "terminal outcome survives JSON reload")
	var tampered_envelope: Dictionary = JSON.parse_string(abandoned_recorder.to_json())
	tampered_envelope["terminal_outcome"] = "completed"
	var tampered_target := SessionEventRecorder.new("terminal-abandoned")
	var tampered_result: Dictionary = tampered_target.load_json(JSON.stringify(tampered_envelope))
	_check(not tampered_result.get("valid", true) and tampered_target.get_events().is_empty(), "terminal envelope mismatch is rejected atomically")

	var completed := SessionRecordingSession.new()
	_check(completed.start(true, "terminal-completed", "holdout_transfer", start_payload).get("ok", false), "completion fixture starts in holdout transfer")
	var completed_finish: Dictionary = completed.finish("completed")
	_check(completed_finish.get("ok", false) and completed_finish["recorder"].get_terminal_outcome() == "completed", "completed outcome is durably recorded only in transfer phase")

	var failed := SessionRecordingSession.new()
	_check(failed.start(true, "terminal-failed", "unprompted_exploration", start_payload).get("ok", false), "failure fixture starts")
	var failed_finish: Dictionary = failed.finish("failed")
	_check(failed_finish.get("ok", false) and failed_finish["recorder"].get_terminal_outcome() == "failed", "system failure outcome can be persisted before close")


func _test_experiment_session_coordinator() -> void:
	var denied := ExperimentSessionCoordinator.new()
	var denied_result: Dictionary = denied.decide_recording_consent(false, "coordinator-denied", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "fixture"
	})
	_check(not denied_result.get("ok", true) and denied.state == "declined", "coordinator records an explicit consent denial without creating a session")
	_check(not denied.is_recording() and denied.recording_session == null, "declined coordinator has no recorder")
	_check(not denied.decide_recording_consent(true, "retry", {}).get("ok", true), "coordinator cannot reverse a prior consent decision")

	var coordinator := ExperimentSessionCoordinator.new()
	var start_payload := {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"}
	var started: Dictionary = coordinator.decide_recording_consent(true, "coordinator-transfer", start_payload)
	_check(started.get("ok", false) and coordinator.state == "exploring", "coordinator starts A-to-B recording only after explicit consent")
	_check(coordinator.recording_session._recorder.protocol_profile == "a_to_b_transfer_v3", "coordinator owns the outcome-based A-to-B v3 profile from the first event")
	_check(not coordinator.reveal_b(1).get("valid", true), "coordinator keeps B locked before commitment")
	_check(coordinator.recording_session._recorder.get_events().size() == 1, "rejected early B reveal does not mutate the trace")
	var premature_finish: Dictionary = coordinator.finish()
	_check(not premature_finish.get("ok", true) and coordinator.is_recording() and coordinator.state == "exploring", "coordinator cannot mark an unfinished exploration as completed")

	var invalid_commitment: Dictionary = coordinator.record_model_commitment({"causal_claim": " ", "alternative_hypothesis": "shared cause", "counterfactual": "No A, no B"}, 2)
	_check(not invalid_commitment.get("valid", true) and not coordinator.model_committed, "invalid commitment does not unlock B")
	var commitment: Dictionary = coordinator.record_model_commitment({
		"causal_claim": "A changes the transmission path",
		"alternative_hypothesis": "Both outcomes share an unobserved cause",
		"counterfactual": "Without A, the downstream response would not change"
	}, 3)
	_check(commitment.get("valid", false) and coordinator.model_committed, "coordinator commits the participant's three-part causal model")
	_check(not coordinator.record_model_commitment({
		"causal_claim": "second", "alternative_hypothesis": "second", "counterfactual": "second"
	}, 4).get("valid", true), "coordinator rejects a second model commitment")

	var reveal: Dictionary = coordinator.reveal_b(5)
	_check(reveal.get("valid", false) and coordinator.state == "forecast" and coordinator.b_revealed, "B becomes available only after commitment is appended")
	_check(not coordinator.reveal_b(6).get("valid", true), "coordinator cannot reveal B twice")
	var forecast: Dictionary = coordinator.commit_forecast(_valid_a_to_b_forecasts(), 6)
	_check(forecast.get("valid", false), "coordinator commits the complete B forecast before transfer")
	var transfer: Dictionary = coordinator.begin_holdout_transfer(7)
	_check(transfer.get("valid", false) and coordinator.state == "transfer", "coordinator advances the same session into holdout transfer")
	var recorder: SessionEventRecorder = coordinator.recording_session._recorder
	var events: Array[Dictionary] = recorder.get_events()
	_check(events.size() == 5 and events[0].get("event_type") == "session_started" and events[1].get("event_type") == "model_committed" and events[2].get("event_type") == "phase_changed" and events[3].get("event_type") == "forecast_committed" and events[4].get("event_type") == "phase_changed", "A commitment, complete B forecast and transfer remain in one ordered participant trace")
	_check(events[2].get("payload", {}).get("to_phase") == "forecast_trial" and events[4].get("payload", {}).get("to_phase") == "holdout_transfer", "coordinator preserves the forecast-before-transfer phase order")
	var finished: Dictionary = coordinator.finish()
	_check(finished.get("ok", false) and coordinator.state == "completed" and not coordinator.is_recording(), "coordinator finishes and closes the shared recording lifecycle")

	var abandoned := ExperimentSessionCoordinator.new()
	_check(abandoned.decide_recording_consent(true, "coordinator-abandoned", start_payload).get("ok", false), "abandonment fixture starts after consent")
	var abandoned_result: Dictionary = abandoned.abandon()
	_check(abandoned_result.get("ok", false) and abandoned.state == "abandoned" and not abandoned.is_recording(), "early exit closes the trace as abandoned rather than completed")
	_check(abandoned_result.get("recorder").get_terminal_outcome() == "abandoned", "coordinator abandonment is present in the exported recorder")




func _test_commitment_room_and_injected_b_session() -> void:
	var owner := ExperimentSessionOwner.new()
	root.add_child(owner)
	var started := owner.begin_recording(true, "commitment-room-transfer", {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"})
	_check(started.get("ok", false), "vertical slice starts one owner-backed A-to-B session")
	var packed_commitment := load("res://scenes/commitment_room.tscn") as PackedScene
	_check(packed_commitment != null, "player-facing Commitment scene loads")
	if packed_commitment == null:
		owner.queue_free()
		await process_frame
		return
	var commitment_room := packed_commitment.instantiate() as CommitmentRoom
	root.add_child(commitment_room)
	await process_frame
	commitment_room.configure_owner(owner)
	var invalid := commitment_room.submit_commitment({"causal_claim": " ", "alternative_hypothesis": "shared cause", "counterfactual": "No connection, no response"}, false)
	_check(not invalid.get("ok", true) and owner.coordinator.state == "exploring" and not owner.coordinator.b_revealed, "invalid Commitment keeps B locked and leaves the A session active")
	var valid := commitment_room.submit_commitment({"causal_claim": "The cable transfers vibration between connected endpoints", "alternative_hypothesis": "Both responses are driven by a shared hidden source", "counterfactual": "If the cable is disconnected, the receiver response will disappear"}, false)
	_check(valid.get("ok", false) and owner.coordinator.state == "forecast" and owner.coordinator.b_revealed, "valid three-part Commitment is appended before B is revealed")
	_check(owner.has_holdout_entry_authorization(), "successful Commitment explicitly authorizes the next B scene entry")
	commitment_room.queue_free()
	await process_frame
	var packed_b := load("res://scenes/held_out_room.tscn") as PackedScene
	var room := packed_b.instantiate() as HeldOutRoom
	root.add_child(room)
	await process_frame
	var injected := room.configure_injected_session(owner)
	_check(injected.get("ok", false) and not owner.has_holdout_entry_authorization(), "HeldOutRoom consumes the one-time authorized A-to-B scene entry")
	_check(room.recording_session == owner.coordinator.recording_session and room.event_producer == owner.get_event_producer(), "HeldOutRoom reuses the exact Recorder and Producer without creating a second session")
	_check(room.recording_session._recorder.session_id == "commitment-room-transfer", "A and B retain the same session id")
	var unapproved_owner := ExperimentSessionOwner.new()
	root.add_child(unapproved_owner)
	_check(unapproved_owner.begin_recording(true, "unapproved-b-entry", {"build": "test", "initial_world_revision": 0, "topology_fingerprint": "A-fixture"}).get("ok", false), "standalone-route guard fixture starts")
	_check(unapproved_owner.record_model_commitment({"causal_claim": "A changes B", "alternative_hypothesis": "A and B share a cause", "counterfactual": "Without A, B does not change"}).get("valid", false), "standalone-route guard fixture commits a model")
	_check(unapproved_owner.reveal_b().get("valid", false), "standalone-route guard fixture reaches forecast state")
	_check(unapproved_owner.commit_forecast(_valid_a_to_b_forecasts()).get("valid", false), "standalone-route guard fixture records a complete forecast")
	_check(not room.configure_injected_session(unapproved_owner).get("ok", true) and room.recording_session == owner.coordinator.recording_session, "a direct standalone B entry cannot inject an unrelated forecast session without the one-time authorization")
	unapproved_owner.abandon()
	unapproved_owner.queue_free()
	_check(room.forecast_gate_active and not room.is_participant_topology_visible(), "injected B hides topology behind the pre-feedback forecast gate")
	_check(not room.strike().get("valid", true), "B observation is unavailable before the forecast is committed")
	_check(room.forecast_selectors.size() == 5, "forecast gate presents one selector for every required neutral target")
	var selector_index := 0
	for target in room.forecast_selectors:
		var selector: OptionButton = room.forecast_selectors[target]
		if selector_index < 4:
			selector.select(2)
		selector_index += 1
	room._on_submit_pre_feedback_forecast()
	_check(room.forecast_gate_active, "incomplete UI forecast keeps B topology hidden")
	var final_selector: OptionButton = room.forecast_selectors["object_05"]
	final_selector.select(2)
	room._on_submit_pre_feedback_forecast()
	_check(not room.forecast_gate_active and owner.coordinator.state == "transfer", "complete UI forecast is appended before B topology is revealed and transfer begins")
	var strike_result := room.strike()
	_check(strike_result.get("valid", false), "injected B permits observations after the forecast gate is committed")
	var rejected_result := {"resolution_outcome": CableInteractionController.RESOLUTION_REJECTED, "rejection_category": CableInteractionController.REJECTION_INVALID_TARGET, "revision": room.graph.revision}
	room.record_drag_resolution("object_04", "port_02", "object_05", "contact", rejected_result, owner.elapsed_ms())
	var after_rejection: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var rejected_resolution_event: Dictionary = after_rejection.back()
	_check(rejected_resolution_event.get("event_type") == "action_resolved" and rejected_resolution_event.get("payload", {}).get("interaction_stage") == "rejected_attempt", "injected B labels a rejected first attempt without claiming an intervention")
	_check(owner.coordinator.recording_session._recorder.get_holdout_intervention_count() == 0, "rejected B attempt does not consume the first accepted intervention slot")
	var revision_before_accept: int = int(room.graph.revision)
	var accepted_result: Dictionary = room.connect_transfer_endpoint("object_05", "contact")
	_check(accepted_result.get("valid", false) and accepted_result.get("resolution_outcome") == CableInteractionController.RESOLUTION_ACCEPTED and room.graph.revision > revision_before_accept, "injected B test performs an accepted topology-changing intervention")
	room.record_drag_resolution("object_04", "port_02", "object_05", "contact", accepted_result, owner.elapsed_ms())
	var events: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var accepted_resolution_event: Dictionary = events.back()
	_check(accepted_resolution_event.get("event_type") == "action_resolved" and accepted_resolution_event.get("payload", {}).get("interaction_stage") == "first_accepted_intervention", "first accepted B topology change is classified at resolution rather than at attempt")
	_check(events.any(func(event): return event.get("event_type") == "model_committed") and events.any(func(event): return event.get("event_type") == "forecast_committed") and events.any(func(event): return event.get("event_type") == "observation_exposed") and events.any(func(event): return event.get("event_type") == "action_attempted"), "A Commitment, B forecast and B interaction events remain in one ordered trace")
	_check(owner.abandon().get("ok", false), "integrated B session can be closed as abandoned")
	room.queue_free()
	owner.queue_free()
	await process_frame

func _test_spatial_room_participant_endpoint_mapping() -> void:
	var session := SessionRecordingSession.new()
	var started: Dictionary = session.start(true, "spatial-adapter-test", "holdout_transfer", {
		"build": "test",
		"initial_world_revision": 0,
		"topology_fingerprint": "public-fixture"
	})
	_check(started.get("ok", false), "spatial adapter fixture starts only with explicit consent")
	if not started.get("ok", false):
		return
	var producer := ParticipantEventProducer.new(session)
	var room := SpatialRoom.new()
	root.add_child(room)
	await process_frame
	room.event_producer = producer
	var live_projection: Dictionary = room.build_live_participant_projection()
	var fingerprint_a: Dictionary = ParticipantProjectionFingerprint.build(live_projection)
	var fingerprint_b: Dictionary = ParticipantProjectionFingerprint.build(room.build_live_participant_projection())
	_check(fingerprint_a.get("valid", false) and fingerprint_a == fingerprint_b, "A fingerprint is stable when built from the live participant projection")
	var changed_projection: Dictionary = live_projection.duplicate(true)
	if not changed_projection.get("edges", []).is_empty():
		changed_projection["edges"].pop_back()
	var changed_fingerprint: Dictionary = ParticipantProjectionFingerprint.build(changed_projection)
	_check(changed_fingerprint.get("valid", false) and changed_fingerprint.get("fingerprint") != fingerprint_a.get("fingerprint"), "A fingerprint changes when the actual participant-visible topology changes")
	var denied_capture: Dictionary = room.record_participant_drag("cable", "end_a", "receiver", "contact", {
		"resolution_outcome": "accepted", "rejection_category": "none", "revision": 1
	}, 1)
	_check(not denied_capture.get("valid", true) and session._recorder.get_events().size() == 1, "SpatialRoom helper records nothing before its consent gate is opened")
	room.recording_consent_decided = true
	var source_a: Dictionary = SpatialRoomParticipantAdapter.map_endpoint("cable", "end_a")
	var source_b: Dictionary = SpatialRoomParticipantAdapter.map_endpoint("cable", "end_b")
	var target: Dictionary = SpatialRoomParticipantAdapter.map_endpoint("receiver", "contact")
	var panel: Dictionary = SpatialRoomParticipantAdapter.map_endpoint("panel", "contact")
	_check(source_a.get("valid", false) and source_b.get("valid", false), "A cable endpoints map to neutral participant endpoints")
	_check(source_a.get("endpoint", {}).get("object_id", "") == "object_02" and source_a.get("endpoint", {}).get("port_id", "") == "port_01", "A cable end_a maps to object_02 port_01")
	_check(source_b.get("endpoint", {}).get("object_id", "") == "object_02" and source_b.get("endpoint", {}).get("port_id", "") == "port_02", "A cable end_b maps to object_02 port_02")
	_check(source_a.get("endpoint", {}) != source_b.get("endpoint", {}), "distinct A cable ports remain distinct after neutral mapping")
	_check(target.get("endpoint", {}).get("object_id", "") == "object_03" and target.get("endpoint", {}).get("port_id", "") == "contact", "A receiver contact maps to the neutral receiver endpoint")
	_check(panel.get("endpoint", {}).get("object_id", "") == "object_04" and panel.get("endpoint", {}).get("port_id", "") == "port_01", "A panel contact maps explicitly rather than by enumeration order")
	_check(not SpatialRoomParticipantAdapter.map_endpoint("cable", "internal_link").get("valid", true), "A adapter rejects unknown semantic ports")
	var accepted := {
		"valid": true,
		"resolution_outcome": "accepted",
		"rejection_category": "none",
		"revision": 1
	}
	var recorded: Dictionary = room.record_participant_drag(
		"cable", "end_a", "receiver", "contact", accepted, 1
	)
	_check(recorded.get("valid", false), "A adapter records a drag using neutral endpoint identities")
	var observations: Array = [
		{"node_id": JSON.stringify(["cable", "end_a"]), "intensity": "low"},
		{"node_id": JSON.stringify(["cable", "end_b"]), "intensity": "medium"}
	]
	var shown: Dictionary = room.record_participant_observations(observations, 3)
	_check(shown.get("valid", false) and int(shown.get("recorded", 0)) == 2, "A adapter records both displayed cable-end observations")
	var finished: Dictionary = session.finish("completed", 5)
	var recorder: SessionEventRecorder = finished.get("recorder")
	var events: Array[Dictionary] = recorder.get_events()
	var attempt_payload: Dictionary = events[1].get("payload", {})
	_check(attempt_payload.get("source_endpoint", {}).get("port_id", "") == "port_01" and attempt_payload.get("target_endpoint", {}).get("port_id", "") == "contact", "A adapter preserves source and target ports in the participant trace")
	var exposed: Array[String] = []
	for event in events:
		if str(event.get("event_type", "")) == "observation_exposed":
			exposed.append(str(event.get("payload", {}).get("content", "")))
	_check(exposed == ["low", "medium"], "A adapter preserves the qualitative observations in display order")
	var serialized := recorder.to_json()
	_check(not serialized.contains("\"cable\"") and not serialized.contains("\"end_a\"") and not serialized.contains("\"end_b\""), "A adapter keeps semantic component and port identifiers out of participant traces")
	room.queue_free()
	await process_frame

func _test_spatial_room_consent_starts_owner() -> void:
	var owner: Variant = root.get_node_or_null("/root/ExperimentSessionOwner")
	_check(owner != null, "SpatialRoom consent integration has an Autoload owner")
	if owner == null:
		return
	if owner.coordinator != null and not owner.is_recording():
		owner.reset_session()
	var unavailable_room := SpatialRoom.new()
	root.add_child(unavailable_room)
	await process_frame
	unavailable_room._configure_recording_gate(null)
	_check(not unavailable_room.recording_consent_decided and unavailable_room.event_producer == null, "missing owner fails closed behind the explicit consent decision")
	_check(unavailable_room.status_text.contains("Nで明示的に記録なし"), "missing owner explains the explicit unrecorded demo choice")
	unavailable_room.decline_recording_consent()
	_check(unavailable_room.recording_consent_decided and unavailable_room.event_producer == null, "unrecorded demo starts only after explicit decline")
	unavailable_room.queue_free()
	await process_frame
	var room := SpatialRoom.new()
	root.add_child(room)
	await process_frame
	_check(not room.recording_consent_decided and room.event_producer == null, "SpatialRoom hides participant topology until a consent decision")
	var granted: Dictionary = room.grant_recording_consent()
	_check(granted.get("ok", false) and owner.is_recording(), "SpatialRoom starts the persistent owner only after explicit consent")
	_check(room.event_producer == owner.get_event_producer(), "SpatialRoom receives the owner's shared participant producer")
	var live_a_projection: Dictionary = room.build_live_participant_projection()
	var live_a_fingerprint: Dictionary = ParticipantProjectionFingerprint.build(live_a_projection)
	var started_events: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	_check(live_a_projection.get("valid", false) and live_a_fingerprint.get("valid", false), "A builds a participant projection from the live topology graph")
	_check(started_events[0].get("payload", {}).get("topology_fingerprint", "") == live_a_fingerprint.get("fingerprint", ""), "A session fingerprint matches the exact live participant projection")
	var touch_start := InputEventScreenTouch.new()
	touch_start.index = 0
	touch_start.position = room.port_positions[JSON.stringify(["cable", "end_b"])]
	touch_start.pressed = true
	room._unhandled_input(touch_start)
	var touch_end := InputEventScreenTouch.new()
	touch_end.index = 0
	touch_end.position = room.port_positions[JSON.stringify(["panel", "contact"])]
	touch_end.pressed = false
	room._unhandled_input(touch_end)
	var after_drag: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var live_attempt: Dictionary = {}
	var live_resolution: Dictionary = {}
	for event in after_drag:
		if event.get("event_type") == "action_attempted":
			live_attempt = event
		elif event.get("event_type") == "action_resolved":
			live_resolution = event
	_check(not live_attempt.is_empty() and live_attempt.get("payload", {}).get("source_endpoint", {}).get("port_id", "") == "port_02" and live_attempt.get("payload", {}).get("target_endpoint", {}).get("object_id", "") == "object_04", "live touch drag records neutral source and target endpoints")
	_check(not live_resolution.is_empty() and bool(live_resolution.get("payload", {}).get("accepted", false)), "live touch drag records its committed resolution")
	var cancel_start := InputEventScreenTouch.new()
	cancel_start.index = 0
	cancel_start.position = room.port_positions[JSON.stringify(["cable", "end_a"])]
	cancel_start.pressed = true
	room._unhandled_input(cancel_start)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	room._unhandled_input(escape)
	var after_cancel: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var cancellation_recorded := false
	for event in after_cancel:
		if event.get("event_type") == "action_resolved" and event.get("payload", {}).get("rejection_category", "") == "cancelled":
			cancellation_recorded = true
	_check(cancellation_recorded, "live Escape cancellation is preserved as a distinct participant outcome")
	var strike_result: Dictionary = room.strike()
	var exposed_count := 0
	for event in owner.coordinator.recording_session._recorder.get_events():
		if event.get("event_type") == "observation_exposed":
			exposed_count += 1
	_check(strike_result.get("valid", false) and exposed_count == room.last_observations.size() and exposed_count > 0, "live strike records exactly the qualitative observations shown")
	var participant_json: String = owner.coordinator.recording_session._recorder.to_json()
	_check(not participant_json.contains(JSON.stringify("cable")) and not participant_json.contains(JSON.stringify("end_a")) and not participant_json.contains(JSON.stringify("end_b")), "live A trace excludes semantic component and port identifiers")
	var events: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var actual_a_projection: Dictionary = room.build_live_participant_projection()
	var actual_a_fingerprint: Dictionary = ParticipantProjectionFingerprint.build(actual_a_projection)
	_check(not events.is_empty() and live_a_fingerprint.get("valid", false) and events[0].get("event_type") == "session_started" and events[0].get("payload", {}).get("topology_fingerprint", "") == live_a_fingerprint.get("fingerprint", ""), "A session start records the initial live participant projection fingerprint")
	room.queue_free()
	await process_frame
	var abandoned: Dictionary = owner.abandon()
	_check(abandoned.get("ok", false) and abandoned.get("recorder").get_terminal_outcome() == "abandoned", "leaving the live A room closes its recording as abandoned")
	owner.reset_session()


func _test_held_out_terminal_ui_export_callbacks() -> void:
	var decline_fs := MemoryTraceFileSystem.new()
	var decline_owner := ExperimentSessionOwner.new(SessionTraceStore.new(decline_fs))
	root.add_child(decline_owner)
	var decline_started := decline_owner.begin_recording(true, "terminal-ui-decline", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "terminal-ui"
	})
	_check(decline_started.get("ok", false), "terminal UI decline fixture starts")
	_check(decline_owner.record_model_commitment({
		"causal_claim": "A connection transmits the signal",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection the receiver remains unchanged"
	}).get("valid", false), "terminal UI decline fixture commits its model")
	_check(decline_owner.reveal_b().get("valid", false), "terminal UI decline fixture reveals B")
	_check(decline_owner.authorize_holdout_entry().get("ok", false), "terminal UI decline fixture authorizes B")
	var decline_room := HeldOutRoom.new()
	root.add_child(decline_room)
	await process_frame
	_check(decline_room.configure_injected_session(decline_owner).get("ok", false), "terminal UI decline fixture injects the shared owner")
	_check(decline_room.commit_pre_feedback_forecast(_valid_a_to_b_forecasts()).get("ok", false), "terminal UI decline fixture commits forecasts and enters transfer")
	var finish_key := InputEventKey.new()
	finish_key.pressed = true
	finish_key.keycode = KEY_F
	decline_room._unhandled_input(finish_key)
	_check(decline_room.belief_revision_active and not decline_room.terminal_review_active, "F-key opens the optional post-feedback revision stage before terminal closure")
	decline_room.belief_revision_skip_button.pressed.emit()
	_check(decline_room.terminal_review_active and not decline_owner.is_recording(), "skipping belief revision finishes and opens the terminal review")
	_check(decline_owner._completed_recorder.get_events().all(func(event): return event.get("event_type") != "belief_revised"), "skipping revision creates no belief_revised event")
	_check(decline_room.export_decline_button != null and decline_room.export_save_button != null, "terminal review exposes both explicit export choices")
	decline_room.export_decline_button.pressed.emit()
	_check(decline_room.export_decision_finalized and decline_fs.files.is_empty(), "decline button finalizes no-export decision without writing a file")
	decline_room.export_save_button.pressed.emit()
	_check(decline_fs.files.is_empty(), "affirmative callback after final decline cannot write a trace")
	_check(decline_room.export_status_label.text.contains("ファイルは作成していません"), "decline status accurately reports no export")
	decline_room.queue_free()
	decline_owner.reset_session()
	decline_owner.queue_free()
	await process_frame

	var retry_fs := MemoryTraceFileSystem.new()
	var retry_owner := ExperimentSessionOwner.new(SessionTraceStore.new(retry_fs))
	root.add_child(retry_owner)
	var retry_started := retry_owner.begin_recording(true, "terminal-ui-retry", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "terminal-ui"
	})
	_check(retry_started.get("ok", false), "terminal UI retry fixture starts")
	_check(retry_owner.record_model_commitment({
		"causal_claim": "A connection transmits the signal",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection the receiver remains unchanged"
	}).get("valid", false), "terminal UI retry fixture commits its model")
	_check(retry_owner.reveal_b().get("valid", false), "terminal UI retry fixture reveals B")
	_check(retry_owner.authorize_holdout_entry().get("ok", false), "terminal UI retry fixture authorizes B")
	var retry_room := HeldOutRoom.new()
	root.add_child(retry_room)
	await process_frame
	_check(retry_room.configure_injected_session(retry_owner).get("ok", false), "terminal UI retry fixture injects the shared owner")
	_check(retry_room.commit_pre_feedback_forecast(_valid_a_to_b_forecasts()).get("ok", false), "terminal UI retry fixture enters transfer")
	var retry_finish_key := InputEventKey.new()
	retry_finish_key.pressed = true
	retry_finish_key.keycode = KEY_F
	retry_room._unhandled_input(retry_finish_key)
	_check(retry_room.belief_revision_active, "retry fixture opens the optional revision stage via F-key")
	retry_room.belief_revision_skip_button.pressed.emit()
	_check(retry_room.terminal_review_active, "skipping revision opens terminal review for export retry")
	_check(retry_owner._completed_recorder.get_events().all(func(event): return event.get("event_type") != "belief_revised"), "retry fixture skip leaves the trace without a revision event")
	retry_fs.fail_write = true
	retry_room.export_save_button.pressed.emit()
	_check(retry_room.export_consent_granted and not retry_room.export_decision_finalized, "affirmative export consent is retained after a write failure")
	_check(retry_room.export_status_label.text.contains("再試行できます"), "write failure exposes retry messaging")
	_check(retry_room.export_decline_button.disabled, "decline is disabled after affirmative consent")
	retry_fs.fail_write = false
	retry_room.export_save_button.pressed.emit()
	_check(retry_room.export_decision_finalized and retry_fs.files.size() == 1, "retry saves exactly one trace after transient write failure")
	_check(retry_room.export_status_label.text.contains("保存と読み戻しを確認しました"), "UI reports success only after exact read-back")
	var retry_loaded := retry_owner.load_saved_trace("terminal-ui-retry")
	_check(retry_loaded.get("ok", false), "skipped-revision trace can be loaded after export retry")
	if retry_loaded.get("ok", false):
		var retry_restored: SessionEventRecorder = retry_loaded.get("recorder")
		_check(retry_restored.get_events() == retry_owner._completed_recorder.get_events(), "skipped-revision export read-back preserves the exact event sequence")
	_check(retry_room.export_save_button.disabled, "verified export cannot be submitted again")
	retry_room.export_decline_button.pressed.emit()
	_check(retry_room.export_status_label.text.contains("保存と読み戻しを確認しました"), "decline after granted consent cannot overwrite the verified status")
	retry_room.queue_free()
	retry_owner.reset_session()
	retry_owner.queue_free()
	await process_frame


	var readback_fs := MemoryTraceFileSystem.new()
	var readback_owner := ExperimentSessionOwner.new(SessionTraceStore.new(readback_fs))
	root.add_child(readback_owner)
	var readback_started := readback_owner.begin_recording(true, "terminal-ui-readback", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "terminal-ui"
	})
	_check(readback_started.get("ok", false), "terminal UI read-back fixture starts")
	_check(readback_owner.record_model_commitment({
		"causal_claim": "A connection transmits the signal",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection the receiver remains unchanged"
	}).get("valid", false), "terminal UI read-back fixture commits its model")
	_check(readback_owner.reveal_b().get("valid", false), "terminal UI read-back fixture reveals B")
	_check(readback_owner.authorize_holdout_entry().get("ok", false), "terminal UI read-back fixture authorizes B")
	var readback_room := HeldOutRoom.new()
	root.add_child(readback_room)
	await process_frame
	_check(readback_room.configure_injected_session(readback_owner).get("ok", false), "terminal UI read-back fixture injects the shared owner")
	_check(readback_room.commit_pre_feedback_forecast(_valid_a_to_b_forecasts()).get("ok", false), "terminal UI read-back fixture enters transfer")
	var readback_finish_key := InputEventKey.new()
	readback_finish_key.pressed = true
	readback_finish_key.keycode = KEY_F
	readback_room._unhandled_input(readback_finish_key)
	_check(readback_room.belief_revision_active, "read-back failure fixture opens the optional revision stage")
	readback_room.belief_revision_skip_button.pressed.emit()
	_check(readback_room.terminal_review_active, "skipping revision opens terminal review for read-back failure test")
	readback_fs.fail_read_path = "user://session_traces/terminal-ui-readback.json"
	readback_room.export_save_button.pressed.emit()
	_check(readback_room.export_consent_granted and not readback_room.export_decision_finalized, "read-back failure retains affirmative consent without finalizing export")
	_check(readback_room.export_status_label.text.contains("読み戻しに失敗"), "read-back failure is shown without a success message")
	_check(readback_room.export_save_button.disabled == false and readback_room.export_decline_button.disabled, "read-back failure permits retry but not consent reversal")
	readback_fs.fail_read_path = ""
	readback_room.export_save_button.pressed.emit()
	_check(readback_room.export_decision_finalized and readback_room.export_status_label.text.contains("保存と読み戻しを確認しました"), "read-back retry succeeds and only then confirms export")
	_check(readback_fs.files.size() == 1, "read-back retry leaves exactly one final trace")
	readback_room.queue_free()
	readback_owner.reset_session()
	readback_owner.queue_free()
	await process_frame


func _test_experiment_session_owner_export_consent_and_durable_save() -> void:
	var fs := MemoryTraceFileSystem.new()
	var store := SessionTraceStore.new(fs)
	var owner := ExperimentSessionOwner.new(store)
	root.add_child(owner)
	var start := owner.begin_recording(true, "owner-export-consent", {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "export-fixture"
	})
	_check(start.get("ok", false), "export fixture starts after recording consent")
	_check(not owner.save_completed_trace(true).get("ok", true), "active session cannot be exported before terminal closure")
	var commitment := owner.record_model_commitment({
		"causal_claim": "A connection transmits vibration",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection, the receiver remains unchanged"
	})
	_check(commitment.get("valid", false), "export fixture commits a valid causal model")
	_check(owner.reveal_b().get("valid", false), "export fixture enters forecast phase")
	_check(owner.commit_forecast(_valid_a_to_b_forecasts()).get("valid", false), "export fixture records the pre-feedback forecast")
	_check(owner.begin_holdout_transfer().get("valid", false), "export fixture enters transfer phase")
	var finished := owner.finish()
	_check(finished.get("ok", false) and owner._completed_recorder != null, "owner retains terminal recorder for a separate export decision")
	var declined := owner.save_completed_trace(false)
	_check(not declined.get("ok", true) and fs.files.is_empty(), "declining export consent writes no trace file")
	var saved := owner.save_completed_trace(true)
	_check(saved.get("ok", false) and fs.files.size() == 1, "explicit export consent persists the terminal trace")
	var loaded := owner.load_saved_trace("owner-export-consent")
	_check(loaded.get("ok", false), "owner loads the explicitly saved trace")
	if loaded.get("ok", false):
		var restored: SessionEventRecorder = loaded.get("recorder")
		_check(restored.get_terminal_outcome() == "completed", "saved trace retains its completed terminal outcome")
		_check(restored.get_events() == owner._completed_recorder.get_events(), "saved trace read-back exactly matches the completed in-memory event sequence")
	_check(owner.reset_session().get("ok", false), "owner can reset after trace persistence")
	owner.queue_free()
	await process_frame



func _test_experiment_session_owner_real_filesystem_round_trip() -> void:
	const session_id := "owner-real-fs-round-trip"
	var store := SessionTraceStore.new()
	store.delete_trace(session_id, true)
	var owner := ExperimentSessionOwner.new(store)
	root.add_child(owner)
	var started := owner.begin_recording(true, session_id, {
		"build": "test", "initial_world_revision": 0, "topology_fingerprint": "real-fs-fixture"
	})
	_check(started.get("ok", false), "real filesystem owner fixture starts")
	var commitment := owner.record_model_commitment({
		"causal_claim": "The connection transmits the signal",
		"alternative_hypothesis": "Both responses share a hidden cause",
		"counterfactual": "Without the connection the receiver remains unchanged"
	})
	_check(commitment.get("valid", false), "real filesystem fixture records Commitment")
	_check(owner.reveal_b().get("valid", false), "real filesystem fixture reveals B after Commitment")
	_check(owner.commit_forecast(_valid_a_to_b_forecasts()).get("valid", false), "real filesystem fixture records the pre-feedback forecast")
	_check(owner.begin_holdout_transfer().get("valid", false), "real filesystem fixture enters transfer")
	var finished := owner.finish()
	_check(finished.get("ok", false), "real filesystem fixture reaches terminal outcome")
	var saved := owner.save_completed_trace(true)
	_check(saved.get("ok", false), "owner saves terminal trace through the real user filesystem")
	var loaded := owner.load_saved_trace(session_id)
	_check(loaded.get("ok", false), "owner reloads trace from the real user filesystem")
	if loaded.get("ok", false):
		var restored: SessionEventRecorder = loaded.get("recorder")
		_check(restored.get_events() == owner._completed_recorder.get_events(), "real filesystem round trip preserves the exact ordered event sequence")
		_check(restored.get_terminal_outcome() == "completed", "real filesystem round trip preserves terminal outcome")
	var deleted := store.delete_trace(session_id, true)
	_check(deleted.get("ok", false), "real filesystem fixture removes its trace after verification")
	owner.queue_free()
	await process_frame




func _test_full_main_to_export_scene_flow() -> void:
	var owner: Variant = root.get_node_or_null("/root/ExperimentSessionOwner")
	_check(owner != null, "full scene flow has the project Autoload owner")
	if owner == null:
		return
	if owner.is_recording():
		owner.abandon()
	if owner.coordinator != null:
		owner.reset_session()
	var main_packed := load("res://scenes/main.tscn") as PackedScene
	_check(main_packed != null, "full scene flow loads the actual Main scene")
	if main_packed == null:
		return
	var main_instance := main_packed.instantiate()
	root.add_child(main_instance)
	current_scene = main_instance
	await process_frame
	var start_button: Button = main_instance.get("spatial_room_button")
	_check(start_button != null and start_button.text.contains("研究セッション開始"), "full scene flow starts through the player-facing Main button")
	if start_button == null:
		main_instance.queue_free()
		await process_frame
		return
	start_button.pressed.emit()
	await process_frame
	await process_frame
	var a_room := current_scene as SpatialRoom
	_check(a_room != null, "Main button navigates to the actual A exploration scene")
	if a_room == null:
		if current_scene != null:
			current_scene.queue_free()
			await process_frame
		return
	var consent_key := InputEventKey.new()
	consent_key.pressed = true
	consent_key.keycode = KEY_Y
	a_room._unhandled_input(consent_key)
	_check(owner.is_recording() and a_room.event_producer == owner.get_event_producer(), "A Y-key consent starts the Autoload-owned recording")
	# Exercise a real participant-visible A topology change and observation before Commitment.
	var a_drag_start := InputEventScreenTouch.new()
	a_drag_start.index = 0
	a_drag_start.position = a_room.port_positions[JSON.stringify(["cable", "end_b"])]
	a_drag_start.pressed = true
	a_room._unhandled_input(a_drag_start)
	var a_drag_end := InputEventScreenTouch.new()
	a_drag_end.index = 0
	a_drag_end.position = a_room.port_positions[JSON.stringify(["panel", "contact"])]
	a_drag_end.pressed = false
	a_room._unhandled_input(a_drag_end)
	var a_events_before_commitment: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	_check(a_events_before_commitment.any(func(event): return event.get("event_type") == "action_resolved" and event.get("phase") == "unprompted_exploration" and event.get("payload", {}).get("accepted", false)), "full scene flow records an accepted physical A topology change before Commitment")
	var a_strike_key := InputEventKey.new()
	a_strike_key.pressed = true
	a_strike_key.keycode = KEY_SPACE
	a_room._unhandled_input(a_strike_key)
	var a_observations_before_commitment: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events().filter(func(event): return event.get("event_type") == "observation_exposed" and event.get("phase") == "unprompted_exploration")
	_check(not a_observations_before_commitment.is_empty(), "full scene flow records an actual A observation before Commitment")
	var commitment_key := InputEventKey.new()
	commitment_key.pressed = true
	commitment_key.keycode = KEY_C
	a_room._unhandled_input(commitment_key)
	await process_frame
	await process_frame
	var commitment_room := current_scene as CommitmentRoom
	_check(commitment_room != null, "A C-key navigation opens the actual Commitment scene")
	if commitment_room == null:
		if owner.is_recording():
			owner.abandon()
		owner.reset_session()
		if current_scene != null:
			current_scene.queue_free()
			await process_frame
		return
	commitment_room.causal_claim_input.text = "接続されたケーブルが振動を伝える"
	commitment_room.alternative_input.text = "両方の反応は共通の隠れた原因による"
	commitment_room.counterfactual_input.text = "接続を外せば受信側の反応は消える"
	commitment_room.submit_button.pressed.emit()
	await process_frame
	await process_frame
	var b_room := current_scene as HeldOutRoom
	_check(b_room != null, "Commitment submit button navigates to the actual injected B scene")
	if b_room == null:
		if owner.is_recording():
			owner.abandon()
		owner.reset_session()
		if current_scene != null:
			current_scene.queue_free()
			await process_frame
		return
	_check(b_room.injected_session_owner == owner and b_room.forecast_gate_active, "B receives the same Owner and begins behind the blind forecast gate")
	for selector_value in b_room.forecast_selectors.values():
		(selector_value as OptionButton).select(2)
	var forecast_panel := b_room.forecast_gate_layer.get_child(0) as PanelContainer
	var forecast_layout := forecast_panel.get_child(0) as VBoxContainer
	var forecast_submit := forecast_layout.get_child(7) as Button
	forecast_submit.pressed.emit()
	_check(not b_room.forecast_gate_active and owner.coordinator.state == "transfer", "actual B forecast button commits five predictions before revealing transfer")
	# Exercise an accepted physical B drag after the blind forecast has been committed.
	var b_drag_start := InputEventMouseButton.new()
	b_drag_start.button_index = MOUSE_BUTTON_LEFT
	b_drag_start.pressed = true
	b_drag_start.position = b_room.PORT_POSITIONS[JSON.stringify(["object_04", "port_02"])]
	b_room._unhandled_input(b_drag_start)
	var b_drag_end := InputEventMouseButton.new()
	b_drag_end.button_index = MOUSE_BUTTON_LEFT
	b_drag_end.pressed = false
	b_drag_end.position = b_room.PORT_POSITIONS[JSON.stringify(["object_05", "contact"])]
	b_room._unhandled_input(b_drag_end)
	var b_action_events: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events().filter(func(event): return event.get("event_type") == "action_resolved" and event.get("phase") == "holdout_transfer")
	var b_first_accepted: Dictionary = b_action_events.back() if not b_action_events.is_empty() else {}
	_check(not b_first_accepted.is_empty() and b_first_accepted.get("payload", {}).get("accepted", false) and b_first_accepted.get("payload", {}).get("interaction_stage") == "first_accepted_intervention", "full scene flow records the first accepted physical B topology intervention after forecast")
	var strike_key := InputEventKey.new()
	strike_key.pressed = true
	strike_key.keycode = KEY_SPACE
	b_room._unhandled_input(strike_key)
	_check(owner.coordinator.recording_session._recorder.get_events().any(func(event): return event.get("event_type") == "observation_exposed"), "B Space input records an observation displayed to the participant")
	var original_events_before_revision: Array[Dictionary] = owner.coordinator.recording_session._recorder.get_events()
	var original_commitment_payload: Dictionary = original_events_before_revision.filter(func(event): return event.get("event_type") == "model_committed")[0].get("payload", {}).duplicate(true)
	var original_forecast_payload: Dictionary = original_events_before_revision.filter(func(event): return event.get("event_type") == "forecast_committed")[0].get("payload", {}).duplicate(true)
	var finish_key := InputEventKey.new()
	finish_key.pressed = true
	finish_key.keycode = KEY_F
	b_room._unhandled_input(finish_key)
	_check(b_room.belief_revision_active and owner.is_recording(), "B F-key opens post-feedback revision capture before terminal closure")
	_check(b_room.belief_revision_forecast_label != null, "revision stage displays the frozen five-target forecast beside the original Commitment")
	if b_room.belief_revision_forecast_label != null:
		var forecast_text := b_room.belief_revision_forecast_label.text
		_check(forecast_text.contains("確定済みForecast（変更されません）"), "revision forecast is explicitly labeled immutable")
		var forecast_labels := {"none": "反応なし", "weak": "弱い反応", "medium": "中程度の反応", "strong": "強い反応"}
		for target in ["object_01", "object_02", "object_03", "object_04", "object_05"]:
			var category := str(original_forecast_payload.get("forecasts", {}).get(target, {}).get("category", ""))
			var expected_line := "%s：%s" % [str(b_room.LABELS.get(target, target)), str(forecast_labels.get(category, "予測なし"))]
			_check(forecast_text.contains(expected_line), "revision UI shows the exact committed forecast for %s" % target)
	_check(b_room.belief_revision_evidence_checks.size() > 0, "revision UI offers participant-visible B observations as evidence")
	_check(b_room.belief_revision_scroll != null and b_room.belief_revision_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO, "revision evidence list is contained in a vertically scrollable region")
	for evidence_item in b_room.belief_revision_evidence_checks:
		var evidence_control: CheckBox = evidence_item.get("control")
		_check(evidence_control != null and evidence_control.focus_mode == Control.FOCUS_ALL, "revision evidence choice is keyboard-focusable")
	_check(b_room.belief_revision_focus_order.size() == b_room.belief_revision_evidence_checks.size() + 5, "revision focus order includes evidence, three text fields and both actions")
	for focus_index in range(b_room.belief_revision_focus_order.size()):
		var focus_control: Control = b_room.belief_revision_focus_order[focus_index]
		var next_focus: Control = b_room.belief_revision_focus_order[(focus_index + 1) % b_room.belief_revision_focus_order.size()]
		var previous_focus: Control = b_room.belief_revision_focus_order[(focus_index - 1 + b_room.belief_revision_focus_order.size()) % b_room.belief_revision_focus_order.size()]
		_check(focus_control.get_node_or_null(focus_control.focus_next) == next_focus, "revision Tab focus has an explicit next control at index %d" % focus_index)
		_check(focus_control.get_node_or_null(focus_control.focus_previous) == previous_focus, "revision reverse focus has an explicit previous control at index %d" % focus_index)

	# Exercise actual GUI Tab/Shift+Tab dispatch, not only focus NodePath wiring.
	if b_room.belief_revision_focus_order.size() >= 2:
		var first_focus: Control = b_room.belief_revision_focus_order[0]
		var second_focus: Control = b_room.belief_revision_focus_order[1]
		first_focus.grab_focus()
		await process_frame
		_check(b_room.get_viewport().gui_get_focus_owner() == first_focus, "revision first evidence control receives actual GUI focus")
		var tab_event := InputEventKey.new()
		tab_event.pressed = true
		tab_event.keycode = KEY_TAB
		Input.parse_input_event(tab_event)
		await process_frame
		_check(b_room.get_viewport().gui_get_focus_owner() == second_focus, "actual Tab dispatch advances to the next revision control")
		var reverse_tab_event := InputEventKey.new()
		reverse_tab_event.pressed = true
		reverse_tab_event.keycode = KEY_TAB
		reverse_tab_event.shift_pressed = true
		Input.parse_input_event(reverse_tab_event)
		await process_frame
		_check(b_room.get_viewport().gui_get_focus_owner() == first_focus, "actual Shift+Tab dispatch returns to the previous revision control")
	var expected_revision_rect := HeldOutRoom.calculate_belief_revision_panel_rect(b_room.get_viewport_rect().size)
	_check(b_room.belief_revision_panel.position == expected_revision_rect.position and b_room.belief_revision_panel.custom_minimum_size == expected_revision_rect.size, "revision panel applies the viewport-constrained geometry helper")
	var original_viewport_size: Vector2 = b_room.get_viewport().size
	var live_viewport_sizes: Array[Vector2] = [
		Vector2(320, 240),
		Vector2(640, 480),
		Vector2(1024, 768),
		Vector2(1920, 1080)
	]
	for live_size in live_viewport_sizes:
		b_room.get_viewport().size = live_size
		await process_frame
		await process_frame
		var live_rect := HeldOutRoom.calculate_belief_revision_panel_rect(live_size)
		_check(b_room.belief_revision_panel.position == live_rect.position and b_room.belief_revision_panel.custom_minimum_size == live_rect.size, "live revision panel follows viewport resize to %s" % str(live_size))
		_check(b_room.belief_revision_scroll.custom_minimum_size == Vector2(maxf(0.0, live_rect.size.x - 10.0), maxf(0.0, live_rect.size.y - 10.0)), "live revision scroll minimum follows viewport %s" % str(live_size))
		var panel_bounds := b_room.belief_revision_panel.get_global_rect()
		var scroll_bounds := b_room.belief_revision_scroll.get_global_rect()
		_check(scroll_bounds.position.x >= panel_bounds.position.x and scroll_bounds.position.y >= panel_bounds.position.y, "revision scroll content starts within panel at %s" % str(live_size))
		_check(scroll_bounds.end.x <= panel_bounds.end.x + 1.0 and scroll_bounds.end.y <= panel_bounds.end.y + 1.0, "revision scroll viewport does not exceed panel bounds at %s" % str(live_size))
	b_room.get_viewport().size = original_viewport_size
	await process_frame
	await process_frame
	var restored_rect := HeldOutRoom.calculate_belief_revision_panel_rect(original_viewport_size)
	_check(b_room.belief_revision_panel.position == restored_rect.position and b_room.belief_revision_panel.custom_minimum_size == restored_rect.size, "revision panel restores original viewport geometry")
	b_room.belief_revision_submit_button.pressed.emit()
	_check(b_room.belief_revision_active and owner.is_recording(), "revision submission without evidence keeps the capture stage open")
	_check(owner.coordinator.recording_session._recorder.get_events().all(func(event): return event.get("event_type") != "belief_revised"), "missing evidence does not append a belief revision")
	if not b_room.belief_revision_evidence_checks.is_empty():
		var first_evidence: CheckBox = b_room.belief_revision_evidence_checks[0].get("control")
		first_evidence.button_pressed = true
	b_room.belief_revision_submit_button.pressed.emit()
	_check(b_room.belief_revision_active and owner.is_recording(), "incomplete revised-model fields keep the capture stage open")
	_check(owner.coordinator.recording_session._recorder.get_events().all(func(event): return event.get("event_type") != "belief_revised"), "incomplete revised-model fields do not append an event")
	b_room.belief_revision_causal_claim.text = "接続位置も受信強度に影響する"
	b_room.belief_revision_alternative.text = "受信側の閾値が反応を決める可能性がある"
	b_room.belief_revision_counterfactual.text = "接続位置だけを変えれば強度も変わると予測する"
	b_room.belief_revision_submit_button.pressed.emit()
	_check(b_room.terminal_review_active and not owner.is_recording(), "revision submit appends the revised model and then completes the session")
	var completed_events: Array[Dictionary] = owner._completed_recorder.get_events()
	var revision_events: Array[Dictionary] = completed_events.filter(func(event): return event.get("event_type") == "belief_revised")
	_check(revision_events.size() == 1, "full scene flow appends exactly one player-authored belief revision")
	if not revision_events.is_empty():
		var revision_payload: Dictionary = revision_events[0].get("payload", {})
		_check(revision_payload.get("observation_sequences", []).size() == 1, "player revision cites the selected B observation")
		_check(revision_payload.get("causal_claim") == "接続位置も受信強度に影響する", "player revision preserves the submitted revised causal claim")
	var restored_commitment_payload: Dictionary = completed_events.filter(func(event): return event.get("event_type") == "model_committed")[0].get("payload", {})
	var restored_forecast_payload: Dictionary = completed_events.filter(func(event): return event.get("event_type") == "forecast_committed")[0].get("payload", {})
	_check(restored_commitment_payload == original_commitment_payload, "player-facing revision leaves original Commitment payload unchanged")
	_check(restored_forecast_payload == original_forecast_payload, "player-facing revision leaves original five-target Forecast unchanged")
	_check(b_room.export_save_button != null and not b_room.export_save_button.disabled, "Terminal Review exposes the explicit export action after revision")
	var session_id := str(owner._completed_recorder.session_id) if owner._completed_recorder != null else ""
	b_room.export_save_button.pressed.emit()
	_check(b_room.export_decision_finalized and b_room.export_status_label.text.contains("保存と読み戻しを確認しました"), "affirmative UI consent saves and verifies the real user:// trace")
	var loaded: Dictionary = owner.load_saved_trace(session_id)
	_check(loaded.get("ok", false), "full scene flow reads the saved trace through the Owner API")
	if loaded.get("ok", false) and owner._completed_recorder != null:
		var restored: SessionEventRecorder = loaded.get("recorder")
		_check(restored.get_events() == owner._completed_recorder.get_events(), "full scene export exactly matches the original ordered event sequence")
	var deletion: Dictionary = owner._trace_store.call("delete_trace", session_id, true) if not session_id.is_empty() else {"ok": false}
	_check(deletion.get("ok", false), "full scene flow removes its isolated user:// fixture after verification")
	owner.reset_session()
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
