class_name HeldOutRoom
extends Node2D

const HeldOutTransferFixture = preload("res://scripts/held_out_transfer_fixture.gd")
const CableInteractionController = preload("res://scripts/cable_interaction_controller.gd")
const PortVibrationAdapter = preload("res://scripts/port_vibration_adapter.gd")
const VibrationExperiment = preload("res://scripts/vibration_experiment.gd")
const ParticipantProjection = preload("res://scripts/participant_projection.gd")
const ParticipantObservationPresentation = preload("res://scripts/participant_observation_presentation.gd")
const SessionRecordingSession = preload("res://scripts/session_recording_session.gd")
const ParticipantEventProducer = preload("res://scripts/participant_event_producer.gd")
const ParticipantProjectionFingerprint = preload("res://scripts/participant_projection_fingerprint.gd")

const PORT_POSITIONS := {
	"[\"object_01\",\"contact\"]": Vector2(105, 250),
	"[\"object_02\",\"port_01\"]": Vector2(330, 250),
	"[\"object_02\",\"port_02\"]": Vector2(330, 385),
	"[\"object_02\",\"port_03\"]": Vector2(330, 115),
	"[\"object_03\",\"contact\"]": Vector2(555, 115),
	"[\"object_04\",\"port_01\"]": Vector2(490, 385),
	"[\"object_04\",\"port_02\"]": Vector2(650, 385),
	"[\"object_05\",\"contact\"]": Vector2(805, 385)
}
const LABELS := {
	"object_01": "部品A",
	"object_02": "部品B",
	"object_03": "部品C",
	"object_04": "部品D",
	"object_05": "部品E"
}
const FORECAST_TARGETS := ["object_01", "object_02", "object_03", "object_04", "object_05"]
const FORECAST_CATEGORIES := ["none", "weak", "medium", "strong"]

var graph
var fixture_source_vertex := ""
var physical_nodes: Dictionary = {}
var controller: CableInteractionController
var render_projection: Dictionary = {}
var participant_projection: Dictionary = {}
var vibration_input: Dictionary = {}
var rendered_revision := -1
var adapted_revision := -1
var status_text := "自由端をドラッグして接続し、Spaceで振動を観測します。"
var observation_text := "観測：まだ叩いていません。"
var preview_position := Vector2.ZERO
var preview_target: Dictionary = {}
var held_component := ""
var held_port := ""
var drag_origin := Vector2.ZERO
var recording_consent_decided := false
var recording_session: SessionRecordingSession
var event_producer: ParticipantEventProducer
var recording_started_ms := 0
var drag_started_elapsed_ms := -1
var injected_session_owner: Variant
var forecast_gate_active := false
var forecast_gate_layer: CanvasLayer
var forecast_selectors: Dictionary = {}
var terminal_review_active := false
var terminal_layer: CanvasLayer
var export_status_label: Label
var export_save_button: Button
var export_decline_button: Button
var export_consent_granted := false
var export_decision_finalized := false

var belief_revision_active := false
var belief_revision_layer: CanvasLayer
var belief_revision_evidence_checks: Array[Dictionary] = []
var belief_revision_causal_claim: TextEdit
var belief_revision_alternative: TextEdit
var belief_revision_counterfactual: TextEdit
var belief_revision_status: Label
var belief_revision_forecast_label: Label
var belief_revision_scroll: ScrollContainer
var belief_revision_skip_button: Button
var belief_revision_submit_button: Button
var belief_revision_panel: PanelContainer
var belief_revision_focus_order: Array[Control] = []

func _ready() -> void:
	var fixture: Dictionary = HeldOutTransferFixture.build_participant_definition()
	if not fixture.get("valid", false):
		push_error("Held-out room fixture failed: %s" % fixture.get("errors", []))
		return
	graph = fixture["graph"]
	physical_nodes = fixture["physical_nodes"]
	fixture_source_vertex = str(fixture["source_vertex"])
	controller = CableInteractionController.new(graph)
	_refresh_shared_state()
	set_process_unhandled_input(true)
	var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
	if owner != null and owner.has_holdout_entry_authorization():
		configure_injected_session(owner)

func _refresh_shared_state() -> void:
	render_projection = graph.topology_projection()
	participant_projection = ParticipantProjection.build(render_projection, PORT_POSITIONS, LABELS)
	if not participant_projection.get("valid", false):
		push_error("Participant projection failed: %s" % participant_projection.get("errors", []))
	vibration_input = PortVibrationAdapter.build(render_projection, physical_nodes)
	rendered_revision = int(participant_projection.get("revision", -1))
	adapted_revision = int(vibration_input.get("revision", -2)) if vibration_input.get("valid", false) else -1
	queue_redraw()

func configure_injected_session(owner: Variant) -> Dictionary:
	if owner == null or not owner.has_holdout_entry_authorization():
		return {"ok": false, "error": "explicit A-to-B scene-entry authorization is required"}
	if not owner.is_recording() or owner.coordinator == null or owner.coordinator.state != "forecast":
		return {"ok": false, "error": "an active A-to-B forecast session is required"}
	if not owner.consume_holdout_entry_authorization():
		return {"ok": false, "error": "A-to-B scene-entry authorization was already consumed"}
	var shared_session = owner.coordinator.recording_session
	var shared_producer = owner.get_event_producer()
	if shared_session == null or shared_producer == null:
		return {"ok": false, "error": "the shared recorder and producer are unavailable"}
	injected_session_owner = owner
	recording_session = shared_session
	event_producer = shared_producer
	recording_consent_decided = true
	status_text = "Aの記録セッションを引き継ぎました。"
	forecast_gate_active = true
	_build_forecast_gate()
	queue_redraw()
	return {"ok": true, "session_id": recording_session._recorder.session_id}

func commit_pre_feedback_forecast(forecasts: Dictionary) -> Dictionary:
	if injected_session_owner == null or not forecast_gate_active:
		return {"ok": false, "errors": ["the injected B forecast gate is not active"]}
	var committed: Dictionary = injected_session_owner.commit_forecast(forecasts)
	if not committed.get("valid", false):
		return {"ok": false, "errors": committed.get("errors", [])}
	var transferred: Dictionary = injected_session_owner.begin_holdout_transfer()
	if not transferred.get("valid", false):
		return {"ok": false, "errors": transferred.get("errors", [])}
	forecast_gate_active = false
	if forecast_gate_layer != null:
		forecast_gate_layer.visible = false
	status_text = "事前予測を確定しました。Bの構造と観測を利用できます。"
	queue_redraw()
	return {"ok": true, "forecast_event": committed.get("event", {}), "phase_event": transferred.get("event", {})}

func _build_forecast_gate() -> void:
	if forecast_gate_layer != null:
		return
	forecast_gate_layer = CanvasLayer.new()
	add_child(forecast_gate_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(160, 42)
	panel.custom_minimum_size = Vector2(600, 420)
	forecast_gate_layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	panel.add_child(layout)
	var heading := Label.new()
	heading.text = "Bの結果を見る前に予測してください"
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)
	var explanation := Label.new()
	explanation.text = "5つの中立対象それぞれについて反応を予測します。確定するまでBの構造・観測は表示されません。"
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(explanation)
	for target in FORECAST_TARGETS:
		var row := HBoxContainer.new()
		layout.add_child(row)
		var label := Label.new()
		label.text = str(LABELS[target])
		label.custom_minimum_size.x = 120
		row.add_child(label)
		var selector := OptionButton.new()
		selector.add_item("未予測")
		selector.add_item("反応なし")
		selector.add_item("弱い反応")
		selector.add_item("中程度の反応")
		selector.add_item("強い反応")
		selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(selector)
		forecast_selectors[target] = selector
	var submit := Button.new()
	submit.text = "5対象の予測を確定してBを開始"
	submit.pressed.connect(_on_submit_pre_feedback_forecast)
	layout.add_child(submit)
	var note := Label.new()
	note.text = "確定後は予測を変更できません。"
	layout.add_child(note)

func _on_submit_pre_feedback_forecast() -> void:
	var forecasts: Dictionary = {}
	for target in FORECAST_TARGETS:
		var selector: OptionButton = forecast_selectors[target]
		var selected := selector.get_selected()
		if selected <= 0:
			status_text = "5対象すべてを予測してから確定してください。"
			return
		forecasts[target] = {"kind": "categorical", "category": FORECAST_CATEGORIES[selected - 1]}
	var result := commit_pre_feedback_forecast(forecasts)
	if not result.get("ok", false):
		status_text = "予測を確定できませんでした：%s" % str(result.get("errors", []))
		queue_redraw()

func grant_recording_consent() -> Dictionary:
	if recording_consent_decided:
		return {"ok": false, "error": "recording consent has already been decided"}
	var fingerprint: Dictionary = ParticipantProjectionFingerprint.build(participant_projection)
	if not fingerprint.get("valid", false):
		return {"ok": false, "error": "participant topology fingerprint is unavailable"}
	var candidate := SessionRecordingSession.new()
	var started: Dictionary = candidate.start(true, "heldout-%d" % Time.get_ticks_usec(), "holdout_transfer", {
		"build": "exp001-heldout-v1",
		"initial_world_revision": int(participant_projection.get("revision", 0)),
		"topology_fingerprint": str(fingerprint.get("fingerprint", ""))
	})
	if not started.get("ok", false):
		return started
	recording_session = candidate
	event_producer = ParticipantEventProducer.new(recording_session)
	recording_started_ms = Time.get_ticks_msec()
	recording_consent_decided = true
	status_text = "記録に同意しました。操作と表示された観測を記録します。"
	queue_redraw()
	return {"ok": true}

func decline_recording_consent() -> void:
	if recording_consent_decided:
		return
	recording_consent_decided = true
	recording_session = null
	event_producer = null
	status_text = "記録せずにプレイします。"
	queue_redraw()

func _recording_elapsed_ms() -> int:
	if injected_session_owner != null:
		return injected_session_owner.elapsed_ms()
	if event_producer == null or recording_session == null or not recording_session.is_recording():
		return 0
	return maxi(0, Time.get_ticks_msec() - recording_started_ms)

func record_drag_resolution(source_component: String, source_port: String, target_component: String, target_port: String, result: Dictionary, attempt_elapsed_ms: int = -1) -> void:
	if event_producer == null or recording_session == null or not recording_session.is_recording():
		return
	var object_ids: Array[String] = [source_component]
	if not target_component.is_empty() and target_component != source_component:
		object_ids.append(target_component)
	var attempt_time := _recording_elapsed_ms() if attempt_elapsed_ms < 0 else attempt_elapsed_ms
	var source_endpoint := {"object_id": source_component, "port_id": source_port}
	var target_endpoint := {"object_id": target_component, "port_id": target_port} if not target_component.is_empty() and not target_port.is_empty() else {}
	var attempt: Dictionary = event_producer.record_action_attempt("reattach_cable", object_ids, attempt_time, source_endpoint, target_endpoint)
	if not attempt.get("valid", false):
		push_warning("Participant drag attempt was not recorded: %s" % attempt.get("errors", []))
		return
	var outcome := str(result.get("resolution_outcome", CableInteractionController.RESOLUTION_REJECTED))
	var accepted := outcome == CableInteractionController.RESOLUTION_ACCEPTED
	var rejection := str(result.get("rejection_category", CableInteractionController.REJECTION_INVALID_TARGET))
	var resolved: Dictionary = event_producer.record_action_resolution(
		int(attempt.get("event", {}).get("sequence", -1)), accepted,
		CableInteractionController.REJECTION_NONE if accepted else rejection,
		int(result.get("revision", graph.revision)), _recording_elapsed_ms()
	)
	if not resolved.get("valid", false):
		push_warning("Participant drag resolution was not recorded: %s" % resolved.get("errors", []))

func connect_transfer_endpoint(target_component: String, target_port: String) -> Dictionary:
	if forecast_gate_active:
		return {"valid": false, "errors": ["B topology is hidden until the forecast is committed"]}
	var begun: Dictionary = controller.begin_hold("object_04", "port_02")
	if not begun.get("valid", false):
		return begun
	var connection_id := _connection_for_transfer_endpoint()
	var result: Dictionary
	if connection_id.is_empty():
		result = controller.release_on(target_component, target_port, 0.8)
	else:
		result = controller.reattach_on(connection_id, target_component, target_port)
	if result.get("valid", false):
		_refresh_shared_state()
	return result

func _connection_for_transfer_endpoint() -> String:
	for attachment in graph.attachments:
		var matches_a := str(attachment.get("a_component", "")) == "object_04" and str(attachment.get("a_port", "")) == "port_02"
		var matches_b := str(attachment.get("b_component", "")) == "object_04" and str(attachment.get("b_port", "")) == "port_02"
		if matches_a or matches_b:
			return str(attachment.get("connection_id", ""))
	return ""

func strike() -> Dictionary:
	if forecast_gate_active:
		return {"valid": false, "errors": ["B observations are hidden until the forecast is committed"]}
	if not vibration_input.get("valid", false):
		return {"valid": false, "errors": vibration_input.get("errors", [])}
	var result: Dictionary = VibrationExperiment.perform_strike(
		vibration_input["nodes"], vibration_input["edges"],
		fixture_source_vertex, 1.0, 1.6
	)
	var lines: Array[String] = []
	if result.get("valid", false):
		for item in result.get("observations", []):
			var decoded: Variant = JSON.parse_string(str(item.get("node_id", "[]")))
			if typeof(decoded) != TYPE_ARRAY or decoded.size() != 2:
				continue
			var presentation: Dictionary = ParticipantObservationPresentation.from_model_observation(item, LABELS)
			if not presentation.get("valid", false):
				continue
			lines.append(str(presentation["display_text"]))
			if event_producer != null and recording_session != null and recording_session.is_recording():
				var recorded: Dictionary = event_producer.record_observation_shown(str(presentation["observation_id"]), str(presentation["intensity"]), _recording_elapsed_ms())
				if not recorded.get("valid", false):
					push_warning("Displayed participant observation was not recorded: %s" % recorded.get("errors", []))
	observation_text = "観測： " + " / ".join(lines) if not lines.is_empty() else "観測：反応なし"
	queue_redraw()
	return result

func _unhandled_input(event: InputEvent) -> void:
	if terminal_review_active:
		return
	if forecast_gate_active:
		return
	if not recording_consent_decided:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_Y:
				grant_recording_consent()
			elif event.keycode == KEY_N:
				decline_recording_consent()
			else:
				return
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			var result := strike()
			status_text = "観測を更新しました。" if result.get("valid", false) else "観測に失敗しました。"
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F and injected_session_owner != null:
			finish_injected_trial()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_BACKSPACE:
			if injected_session_owner != null and injected_session_owner.is_recording():
				injected_session_owner.abandon()
				get_tree().change_scene_to_file("res://scenes/main.tscn")
			else:
				get_tree().change_scene_to_file("res://scenes/spatial_room.tscn")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and controller.held_component_id != "":
			var cancelled_source := controller.held_component_id
			var cancelled_result: Dictionary = controller.cancel_hold()
			record_drag_resolution(cancelled_source, held_port, "", "", cancelled_result, drag_started_elapsed_ms)
			drag_started_elapsed_ms = -1
			held_component = ""
			held_port = ""
			preview_target = {}
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseMotion and controller.held_component_id != "":
		_update_preview(event.position)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var picked := _nearest_port(event.position, 30.0)
			if picked.is_empty():
				return
			var result: Dictionary = controller.begin_hold(str(picked["component_id"]), str(picked["port_id"]))
			if result.get("valid", false):
				held_component = str(picked["component_id"])
				held_port = str(picked["port_id"])
				drag_origin = PORT_POSITIONS.get(_vertex(held_component, held_port), Vector2.ZERO)
				drag_started_elapsed_ms = _recording_elapsed_ms()
				status_text = "接続端を移動中。Escでキャンセル。"
				get_viewport().set_input_as_handled()
		else:
			if controller.held_component_id == "":
				return
			var source_component := held_component
			var source_port := held_port
			var target := _nearest_port(event.position, 38.0)
			var target_component := str(target.get("component_id", ""))
			var result: Dictionary
			if target.is_empty():
				result = controller.cancel_hold()
			else:
				result = controller.release_on(str(target["component_id"]), str(target["port_id"]), 0.8)
			held_component = ""
			held_port = ""
			preview_target = {}
			record_drag_resolution(source_component, source_port, target_component, str(target.get("port_id", "")), result, drag_started_elapsed_ms)
			drag_started_elapsed_ms = -1
			status_text = "接続を更新しました。" if result.get("valid", false) else "接続を維持しました。"
			if result.get("valid", false):
				_refresh_shared_state()
			else:
				queue_redraw()
			get_viewport().set_input_as_handled()

func _update_preview(point: Vector2) -> void:
	preview_position = point
	preview_target = _nearest_port(point, 52.0)
	if str(preview_target.get("component_id", "")) == held_component and str(preview_target.get("port_id", "")) == held_port:
		preview_target = {}
	queue_redraw()

func _nearest_port(point: Vector2, radius: float) -> Dictionary:
	var nearest := {}
	var nearest_distance := radius
	for vertex_id in participant_projection.get("nodes", {}):
		var node: Dictionary = participant_projection["nodes"][vertex_id]
		var distance := point.distance_to(node["position"])
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = {"component_id": str(node["object_id"]), "port_id": str(node["port_id"])}
	return nearest

func _vertex(component_id: String, port_id: String) -> String:
	return JSON.stringify([component_id, port_id])

func is_participant_topology_visible() -> bool:
	return recording_consent_decided and not forecast_gate_active

static func build_terminal_review(events: Array[Dictionary]) -> Dictionary:
	var forecasts: Dictionary = {}
	var forecast_sequence := -1
	var first_observations: Dictionary = {}
	for event in events:
		var event_type := str(event.get("event_type", ""))
		var sequence := int(event.get("sequence", -1))
		var payload: Dictionary = event.get("payload", {})
		if event_type == "forecast_committed":
			forecasts = payload.get("forecasts", {}).duplicate(true)
			forecast_sequence = sequence
		elif event_type == "observation_exposed" and sequence > forecast_sequence and str(event.get("phase", "")) == "holdout_transfer":
			var target := str(payload.get("observation_id", ""))
			if not target.is_empty() and not first_observations.has(target):
				first_observations[target] = str(payload.get("content", ""))
	if forecast_sequence < 0 or forecasts.is_empty():
		return {"valid": false, "errors": ["committed forecast is unavailable"]}
	var rows: Array[Dictionary] = []
	var observed_count := 0
	var exact_matches := 0
	for target in ["object_01", "object_02", "object_03", "object_04", "object_05"]:
		var forecast: Dictionary = forecasts.get(target, {})
		var predicted := str(forecast.get("category", ""))
		var actual := str(first_observations.get(target, ""))
		# Forecast "weak" and displayed observation "low" share the same player-facing label.
		var normalized_prediction := "low" if predicted == "weak" else predicted
		var observed := not actual.is_empty()
		var matches := observed and normalized_prediction == actual
		if observed:
			observed_count += 1
			if matches:
				exact_matches += 1
		rows.append({
			"target": target,
			"forecast": predicted,
			"observation": actual if observed else "not_observed",
			"observed": observed,
			"exact_match": matches
		})
	return {
		"valid": true,
		"rows": rows,
		"observed_count": observed_count,
		"exact_matches": exact_matches,
		"unobserved_count": rows.size() - observed_count
	}

func finish_injected_trial() -> Dictionary:
	if terminal_review_active or belief_revision_active:
		return {"ok": false, "error": "terminal or belief revision stage is already open"}
	if injected_session_owner == null or not injected_session_owner.is_recording():
		return {"ok": false, "error": "an active injected A-to-B session is required"}
	_build_belief_revision_ui()
	return {"ok": true, "revision_pending": true}

func _add_belief_revision_text_field(layout: VBoxContainer, field_label: String, placeholder: String) -> TextEdit:
	var label := Label.new()
	label.text = field_label
	layout.add_child(label)
	var field := TextEdit.new()
	field.placeholder_text = placeholder
	field.custom_minimum_size = Vector2(0, 54)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(field)
	return field

static func calculate_belief_revision_panel_rect(viewport_size: Vector2) -> Rect2:
	var safe_viewport := Vector2(maxf(0.0, viewport_size.x), maxf(0.0, viewport_size.y))
	var panel_size := Vector2(
		maxf(0.0, minf(850.0, safe_viewport.x - 24.0)),
		maxf(0.0, minf(490.0, safe_viewport.y - 24.0))
	)
	return Rect2((safe_viewport - panel_size) * 0.5, panel_size)


func _layout_belief_revision_panel() -> void:
	if belief_revision_panel == null or not is_instance_valid(belief_revision_panel):
		return
	var rect := calculate_belief_revision_panel_rect(get_viewport_rect().size)
	belief_revision_panel.position = rect.position
	belief_revision_panel.custom_minimum_size = rect.size
	if belief_revision_scroll != null:
		belief_revision_scroll.custom_minimum_size = Vector2(maxf(0.0, rect.size.x - 10.0), maxf(0.0, rect.size.y - 10.0))


func _configure_belief_revision_focus_order() -> void:
	belief_revision_focus_order.clear()
	for item in belief_revision_evidence_checks:
		var evidence_control: CheckBox = item.get("control")
		if evidence_control != null:
			evidence_control.focus_mode = Control.FOCUS_ALL
			belief_revision_focus_order.append(evidence_control)
	for field in [belief_revision_causal_claim, belief_revision_alternative, belief_revision_counterfactual]:
		if field != null:
			field.focus_mode = Control.FOCUS_ALL
			belief_revision_focus_order.append(field)
	for button in [belief_revision_submit_button, belief_revision_skip_button]:
		if button != null:
			button.focus_mode = Control.FOCUS_ALL
			belief_revision_focus_order.append(button)
	if belief_revision_focus_order.is_empty():
		return
	for index in range(belief_revision_focus_order.size()):
		var current: Control = belief_revision_focus_order[index]
		var next: Control = belief_revision_focus_order[(index + 1) % belief_revision_focus_order.size()]
		var previous: Control = belief_revision_focus_order[(index - 1 + belief_revision_focus_order.size()) % belief_revision_focus_order.size()]
		current.focus_next = current.get_path_to(next)
		current.focus_previous = current.get_path_to(previous)


func _build_belief_revision_ui() -> void:
	belief_revision_active = true
	belief_revision_layer = CanvasLayer.new()
	belief_revision_layer.layer = 10
	add_child(belief_revision_layer)
	belief_revision_panel = PanelContainer.new()
	belief_revision_layer.add_child(belief_revision_panel)
	_layout_belief_revision_panel()
	get_viewport().size_changed.connect(_layout_belief_revision_panel)
	belief_revision_scroll = ScrollContainer.new()
	belief_revision_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	belief_revision_panel.add_child(belief_revision_scroll)
	# Re-apply the viewport-derived minimum after the scroll container exists;
	# never let a fixed desktop size override the constrained panel geometry.
	_layout_belief_revision_panel()
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 6)
	belief_revision_scroll.add_child(layout)
	var heading := Label.new()
	heading.text = "観測後の理解を振り返る（任意）"
	heading.add_theme_font_size_override("font_size", 21)
	layout.add_child(heading)
	var recorder = injected_session_owner.coordinator.recording_session._recorder
	var events: Array[Dictionary] = recorder.get_events()
	var original_model: Dictionary = {}
	for event in events:
		if str(event.get("event_type", "")) == "model_committed":
			original_model = event.get("payload", {})
			break
	var original_label := Label.new()
	original_label.text = "最初のCommitment（変更されません）\n因果主張：%s\n代替仮説：%s\n反実仮想：%s" % [
		str(original_model.get("causal_claim", "")),
		str(original_model.get("alternative_hypothesis", "")),
		str(original_model.get("counterfactual", ""))
	]
	original_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(original_label)
	belief_revision_forecast_label = Label.new()
	belief_revision_forecast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	belief_revision_forecast_label.text = _format_frozen_forecast(events)
	layout.add_child(belief_revision_forecast_label)
	var evidence_heading := Label.new()
	evidence_heading.text = "修正の根拠にするBの観測を選択してください（複数選択可）"
	layout.add_child(evidence_heading)
	belief_revision_evidence_checks.clear()
	for event in events:
		if str(event.get("event_type", "")) != "observation_exposed" or str(event.get("phase", "")) != "holdout_transfer":
			continue
		var sequence := int(event.get("sequence", -1))
		var payload: Dictionary = event.get("payload", {})
		var evidence := CheckBox.new()
		evidence.focus_mode = Control.FOCUS_ALL
		evidence.text = "#%d  %s：%s" % [sequence, str(LABELS.get(str(payload.get("observation_id", "")), payload.get("observation_id", ""))), str(payload.get("content", ""))]
		layout.add_child(evidence)
		belief_revision_evidence_checks.append({"sequence": sequence, "control": evidence})
	belief_revision_causal_claim = _add_belief_revision_text_field(layout, "修正後の因果主張", "観測後に考えた因果関係")
	belief_revision_alternative = _add_belief_revision_text_field(layout, "修正後の代替仮説", "別の説明として考えられること")
	belief_revision_counterfactual = _add_belief_revision_text_field(layout, "修正後の反実仮想", "条件を変えた場合に予想すること")
	belief_revision_status = Label.new()
	belief_revision_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	belief_revision_status.text = "修正を記録せずに終了することもできます。"
	layout.add_child(belief_revision_status)
	var buttons := HBoxContainer.new()
	layout.add_child(buttons)
	belief_revision_submit_button = Button.new()
	belief_revision_submit_button.text = "理解の修正を追記して終了"
	belief_revision_submit_button.pressed.connect(_on_belief_revision_submit)
	buttons.add_child(belief_revision_submit_button)
	belief_revision_skip_button = Button.new()
	belief_revision_skip_button.text = "修正せず終了"
	belief_revision_skip_button.pressed.connect(_on_belief_revision_skip)
	buttons.add_child(belief_revision_skip_button)
	_configure_belief_revision_focus_order()

func _format_frozen_forecast(events: Array[Dictionary]) -> String:
	var forecast_payload: Dictionary = {}
	for event in events:
		if str(event.get("event_type", "")) == "forecast_committed":
			forecast_payload = event.get("payload", {})
			break
	var forecasts: Dictionary = forecast_payload.get("forecasts", {})
	var category_labels := {"none": "反応なし", "weak": "弱い反応", "medium": "中程度の反応", "strong": "強い反応"}
	var lines: Array[String] = ["確定済みForecast（変更されません）"]
	for target in FORECAST_TARGETS:
		var forecast: Dictionary = forecasts.get(target, {})
		var category := str(forecast.get("category", ""))
		var display := str(category_labels.get(category, "予測なし"))
		lines.append("%s：%s" % [str(LABELS.get(target, target)), display])
	return "\n".join(lines)

func _on_belief_revision_skip() -> void:
	if not belief_revision_active:
		return
	_finalize_injected_trial()

func _on_belief_revision_submit() -> void:
	if not belief_revision_active or injected_session_owner == null:
		return
	var observation_sequences: Array[int] = []
	for item in belief_revision_evidence_checks:
		var control: CheckBox = item.get("control")
		if control != null and control.button_pressed:
			observation_sequences.append(int(item.get("sequence", -1)))
	if observation_sequences.is_empty():
		belief_revision_status.text = "根拠にするBの観測を1件以上選択してください。"
		return
	var revised_model := {
		"causal_claim": belief_revision_causal_claim.text,
		"alternative_hypothesis": belief_revision_alternative.text,
		"counterfactual": belief_revision_counterfactual.text
	}
	var appended: Dictionary = injected_session_owner.record_post_feedback_belief_revision(observation_sequences, revised_model)
	if not appended.get("valid", false):
		belief_revision_status.text = "修正を記録できませんでした：%s" % str(appended.get("errors", []))
		return
	_finalize_injected_trial()

func _finalize_injected_trial() -> void:
	var finished: Dictionary = injected_session_owner.finish()
	if not finished.get("ok", false):
		if belief_revision_status != null:
			belief_revision_status.text = "実験を終了できませんでした：%s" % str(finished.get("error", "unknown error"))
		return
	belief_revision_active = false
	if belief_revision_layer != null:
		belief_revision_layer.queue_free()
		belief_revision_layer = null
	terminal_review_active = true
	_build_terminal_review_ui()

func _build_terminal_review_ui() -> void:
	var recorder = injected_session_owner._completed_recorder
	var review: Dictionary = build_terminal_review(recorder.get_events())
	terminal_layer = CanvasLayer.new()
	terminal_layer.layer = 10
	add_child(terminal_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(35, 20)
	panel.custom_minimum_size = Vector2(850, 480)
	terminal_layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)
	var heading := Label.new()
	heading.text = "B終了 — 事前予測と最初の観測"
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)
	var summary := Label.new()
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if review.get("valid", false):
		var lines: Array[String] = []
		for row in review.get("rows", []):
			var actual := str(row.get("observation", "not_observed"))
			var actual_text := "未観測" if actual == "not_observed" else actual
			var match_text := "一致" if row.get("exact_match", false) else ("不一致" if row.get("observed", false) else "比較対象なし")
			var forecast_labels := {"none": "反応なし", "weak": "弱い反応", "medium": "中程度の反応", "strong": "強い反応"}
			lines.append("%s 予測:%s / 最初の観測:%s / %s" % [str(LABELS.get(str(row.get("target", "")), row.get("target", ""))), str(forecast_labels.get(str(row.get("forecast", "")), row.get("forecast", ""))), actual_text, match_text])
		summary.text = "\n".join(lines) + "\n\n観測対象 %d件中 %d件が完全一致。未観測 %d件。\nこれは観測との一致数であり、因果理解の証明ではありません。" % [int(review.get("observed_count", 0)), int(review.get("exact_matches", 0)), int(review.get("unobserved_count", 0))]
	else:
		summary.text = "比較を作成できませんでした：%s" % str(review.get("errors", []))
	layout.add_child(summary)
	var revision_lines: Array[String] = []
	for event in recorder.get_events():
		if str(event.get("event_type", "")) != "belief_revised":
			continue
		var revision_payload: Dictionary = event.get("payload", {})
		revision_lines.append("修正 #%d（根拠観測: %s）\n%s" % [
			int(revision_payload.get("revision_index", 0)),
			str(revision_payload.get("observation_sequences", [])),
			str(revision_payload.get("causal_claim", ""))
		])
	if not revision_lines.is_empty():
		var revision_label := Label.new()
		revision_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		revision_label.text = "観測後に追記された理解の修正\n" + "\n".join(revision_lines)
		layout.add_child(revision_label)
	var rejected := 0
	var first_accepted := 0
	var adaptations := 0
	for event in recorder.get_events():
		if str(event.get("event_type", "")) != "action_resolved":
			continue
		var payload: Dictionary = event.get("payload", {})
		match str(payload.get("interaction_stage", "")):
			"rejected_attempt":
				rejected += 1
			"first_accepted_intervention":
				first_accepted += 1
			"adaptation":
				adaptations += 1
	var intervention_label := Label.new()
	intervention_label.text = "拒否された試行：%d   最初の成功介入：%d   後続の適応：%d" % [rejected, first_accepted, adaptations]
	layout.add_child(intervention_label)
	var privacy_note := Label.new()
	privacy_note.text = "元の予測は変更されません。保存は別途同意が必要です。"
	layout.add_child(privacy_note)
	export_status_label = Label.new()
	export_status_label.text = "実験記録を保存しますか？ 保存しない場合、ファイルは作成されません。"
	layout.add_child(export_status_label)
	var buttons := HBoxContainer.new()
	layout.add_child(buttons)
	export_save_button = Button.new()
	export_save_button.text = "同意して保存・読み戻し確認"
	export_save_button.pressed.connect(_on_export_consent_granted)
	buttons.add_child(export_save_button)
	export_decline_button = Button.new()
	export_decline_button.text = "保存しない"
	export_decline_button.pressed.connect(_on_export_consent_declined)
	buttons.add_child(export_decline_button)
	var main_button := Button.new()
	main_button.text = "Mainへ戻る"
	main_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layout.add_child(main_button)

func _on_export_consent_granted() -> void:
	if injected_session_owner == null or export_status_label == null or export_decision_finalized:
		return
	# Once affirmative consent is given, decline must no longer claim that no
	# export was created. Verification failures remain retryable.
	export_consent_granted = true
	if export_decline_button != null:
		export_decline_button.disabled = true
	var saved: Dictionary = injected_session_owner.save_completed_trace(true)
	if not saved.get("ok", false):
		export_status_label.text = "保存できませんでした。同意は受領済みです。再試行できます：%s" % str(saved.get("error", "unknown error"))
		return
	var recorder = injected_session_owner._completed_recorder
	var loaded: Dictionary = injected_session_owner.load_saved_trace(recorder.session_id)
	if not loaded.get("ok", false):
		export_status_label.text = "保存後の読み戻しに失敗しました。保存確認は未完了です。再試行できます。"
		return
	var restored = loaded.get("recorder")
	if restored == null or restored.get_events() != recorder.get_events():
		export_status_label.text = "読み戻した記録が元のイベント列と一致しません。保存確認は未完了です。再試行できます。"
		return
	export_decision_finalized = true
	if export_save_button != null:
		export_save_button.disabled = true
	export_status_label.text = "保存と読み戻しを確認しました。Session ID: %s" % recorder.session_id

func _on_export_consent_declined() -> void:
	if export_status_label == null or export_consent_granted or export_decision_finalized:
		return
	export_decision_finalized = true
	if export_save_button != null:
		export_save_button.disabled = true
	if export_decline_button != null:
		export_decline_button.disabled = true
	export_status_label.text = "保存しない選択をしました。エクスポートファイルは作成していません。"

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(920, 520)), Color("#151b24"), true)
	if not recording_consent_decided:
		draw_rect(Rect2(Vector2(190, 175), Vector2(540, 150)), Color("#273747"), true)
		draw_string(ThemeDB.fallback_font, Vector2(220, 220), "研究用の操作・観測記録に同意しますか？", HORIZONTAL_ALIGNMENT_LEFT, 500, 19, Color("#ffffff"))
		draw_string(ThemeDB.fallback_font, Vector2(220, 260), "Y：記録に同意して開始　 /  N：記録せずに開始", HORIZONTAL_ALIGNMENT_LEFT, 500, 15, Color("#c4ceda"))
		return
	if forecast_gate_active:
		draw_string(ThemeDB.fallback_font, Vector2(28, 40), "Bの事前予測を確定してください")
		draw_string(ThemeDB.fallback_font, Vector2(28, 70), "すべての対象を予測するまで構造と観測は非表示です。")
		return
	draw_string(ThemeDB.fallback_font, Vector2(28, 40), "Held-out topology B — 未知の接続を組み替える", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("#f0f3f7"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 70), status_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#c4ceda"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 103), observation_text, HORIZONTAL_ALIGNMENT_LEFT, 860, 13, Color("#9ed6ad"))
	for edge in participant_projection.get("edges", []):
		var a := str(edge["a"])
		var b := str(edge["b"])
		var a_node: Dictionary = participant_projection["nodes"][a]
		var b_node: Dictionary = participant_projection["nodes"][b]
		var color := Color("#55b7d5") if str(edge.get("kind", "")) == "internal" else Color("#e0a84f")
		draw_line(a_node["position"], b_node["position"], color, 7.0, true)
	if controller.held_component_id != "":
		draw_line(drag_origin, preview_position, Color("#a7d8f0"), 3.0, true)
		if not preview_target.is_empty():
			var preview_id := _vertex(str(preview_target["component_id"]), str(preview_target["port_id"]))
			var preview_node: Dictionary = participant_projection.get("nodes", {}).get(preview_id, {})
			var point: Vector2 = preview_node.get("position", preview_position)
			draw_circle(point, 25.0, Color(0.45, 0.85, 0.65, 0.22))
			draw_arc(point, 25.0, 0.0, TAU, 48, Color("#8ce0b5"), 3.0, true)
	for vertex_id in participant_projection.get("nodes", {}):
		var node: Dictionary = participant_projection["nodes"][vertex_id]
		var point: Vector2 = node["position"]
		draw_circle(point, 16.0, Color("#f1f4f8"))
		draw_circle(point, 8.0, Color("#263747"))
		draw_string(ThemeDB.fallback_font, point + Vector2(-50, 34), str(node["label"]), HORIZONTAL_ALIGNMENT_LEFT, 150, 13, Color("#e8edf3"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 492), "Space：振動を観測   /   ドラッグ：接続   /   F：実験終了   /   Esc：キャンセル   /   Backspace：Topology Aへ   /   Revision: %d" % rendered_revision, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#9caaba"))
