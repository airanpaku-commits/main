class_name SpatialRoom
extends Node2D

const PortTopologyGraph = preload("res://scripts/port_topology_graph.gd")
const CableInteractionController = preload("res://scripts/cable_interaction_controller.gd")
const PortVibrationAdapter = preload("res://scripts/port_vibration_adapter.gd")
const VibrationExperiment = preload("res://scripts/vibration_experiment.gd")
const SpatialRoomParticipantAdapter = preload("res://scripts/spatial_room_participant_adapter.gd")
const ParticipantProjection = preload("res://scripts/participant_projection.gd")
const ParticipantProjectionFingerprint = preload("res://scripts/participant_projection_fingerprint.gd")

const SOURCE := "metal"
const CABLE := "cable"
const RECEIVER := "receiver"
const PANEL := "panel"

const PHYSICAL_NODES := {
	"[\"metal\",\"contact\"]": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
	"[\"cable\",\"end_a\"]": {"mass": 0.7, "stiffness": 80.0, "damping": 0.12},
	"[\"cable\",\"end_b\"]": {"mass": 0.7, "stiffness": 80.0, "damping": 0.12},
	"[\"receiver\",\"contact\"]": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
	"[\"panel\",\"contact\"]": {"mass": 1.4, "stiffness": 45.0, "damping": 0.18}
}

var graph: PortTopologyGraph
var controller: CableInteractionController
var render_projection: Dictionary = {}
var vibration_input: Dictionary = {}
var rendered_revision := -1
var adapted_revision := -1
var held_connection_id := ""
var drag_origin_position := Vector2.ZERO
var drag_preview_position := Vector2.ZERO
var drag_preview_target: Dictionary = {}
var status_text := "ポートをドラッグして接続を組み替えます。Spaceで金属片を叩きます。"
var observation_text := "観測：まだ叩いていません。"
var last_observations: Array[Dictionary] = []
var event_producer: ParticipantEventProducer
var recording_consent_decided := false
var drag_started_elapsed_ms := -1

const PARTICIPANT_LABELS := {
	"object_01": "金属片",
	"object_02": "ケーブル",
	"object_03": "受信部",
	"object_04": "パネル",
	"object_05": "予備部品"
}

var port_positions := {
	"[\"metal\",\"contact\"]": Vector2(130, 230),
	"[\"cable\",\"end_a\"]": Vector2(300, 230),
	"[\"cable\",\"end_b\"]": Vector2(450, 230),
	"[\"receiver\",\"contact\"]": Vector2(620, 180),
	"[\"panel\",\"contact\"]": Vector2(620, 390)
}

func _ready() -> void:
	_initialize_topology()
	_refresh_shared_state()
	_initialize_recording_gate()
	set_process_unhandled_input(true)

func _initialize_recording_gate() -> void:
	_configure_recording_gate(get_node_or_null("/root/ExperimentSessionOwner"))

func _configure_recording_gate(owner: Variant) -> void:
	event_producer = null
	if owner == null:
		recording_consent_decided = false
		status_text = "記録機能が利用できません。Nで明示的に記録なしのデモを開始できます。"
		queue_redraw()
		return
	if owner.coordinator != null and not owner.is_recording():
		owner.reset_session()
	if owner.is_recording():
		recording_consent_decided = true
		event_producer = owner.get_event_producer()

func build_live_participant_projection() -> Dictionary:
	if not render_projection.has("nodes") or not render_projection.has("edges") or not render_projection.has("revision"):
		return {"valid": false, "errors": ["live render projection is unavailable"]}
	var normalized_nodes: Dictionary = {}
	var normalized_positions: Dictionary = {}
	for vertex_id in render_projection.get("nodes", {}):
		var raw_node: Dictionary = render_projection["nodes"][vertex_id]
		var mapped: Dictionary = SpatialRoomParticipantAdapter.map_endpoint(
			str(raw_node.get("component_id", "")), str(raw_node.get("port_id", ""))
		)
		if not mapped.get("valid", false):
			return {"valid": false, "errors": mapped.get("errors", [])}
		var endpoint: Dictionary = mapped["endpoint"]
		var neutral_key := JSON.stringify([str(endpoint["object_id"]), str(endpoint["port_id"])])
		normalized_nodes[neutral_key] = {"component_id": str(endpoint["object_id"]), "port_id": str(endpoint["port_id"])}
		var semantic_key := str(vertex_id)
		if not port_positions.has(semantic_key):
			return {"valid": false, "errors": ["participant position is missing for a live endpoint"]}
		normalized_positions[neutral_key] = port_positions[semantic_key]
	var normalized_edges: Array[Dictionary] = []
	for raw_edge in render_projection.get("edges", []):
		var edge: Dictionary = raw_edge
		var decoded_a: Variant = JSON.parse_string(str(edge.get("a", "")))
		var decoded_b: Variant = JSON.parse_string(str(edge.get("b", "")))
		if typeof(decoded_a) != TYPE_ARRAY or decoded_a.size() != 2 or typeof(decoded_b) != TYPE_ARRAY or decoded_b.size() != 2:
			return {"valid": false, "errors": ["live topology edge endpoint is malformed"]}
		var mapped_a: Dictionary = SpatialRoomParticipantAdapter.map_endpoint(str(decoded_a[0]), str(decoded_a[1]))
		var mapped_b: Dictionary = SpatialRoomParticipantAdapter.map_endpoint(str(decoded_b[0]), str(decoded_b[1]))
		if not mapped_a.get("valid", false) or not mapped_b.get("valid", false):
			return {"valid": false, "errors": ["live topology edge cannot be mapped to participant identities"]}
		var a_endpoint: Dictionary = mapped_a["endpoint"]
		var b_endpoint: Dictionary = mapped_b["endpoint"]
		normalized_edges.append({
			"a": JSON.stringify([str(a_endpoint["object_id"]), str(a_endpoint["port_id"])]),
			"b": JSON.stringify([str(b_endpoint["object_id"]), str(b_endpoint["port_id"])]),
			"kind": str(edge.get("kind", ""))
		})
	return ParticipantProjection.build({
		"nodes": normalized_nodes,
		"edges": normalized_edges,
		"revision": int(render_projection.get("revision", -1))
	}, normalized_positions, PARTICIPANT_LABELS)

func grant_recording_consent() -> Dictionary:
	if recording_consent_decided:
		return {"ok": false, "error": "recording consent has already been decided"}
	var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
	if owner == null:
		return {"ok": false, "error": "experiment session owner is unavailable"}
	var participant_view := build_live_participant_projection()
	var fingerprint_result: Dictionary = ParticipantProjectionFingerprint.build(participant_view)
	if not fingerprint_result.get("valid", false):
		return {"ok": false, "error": "live participant topology fingerprint is invalid: %s" % str(fingerprint_result.get("errors", []))}
	var started: Dictionary = owner.begin_recording(true, "spatial-a-%d" % Time.get_ticks_usec(), {
		"build": "exp001-spatial-a-v3",
		"initial_world_revision": int(render_projection.get("revision", 0)),
		"topology_fingerprint": str(fingerprint_result.get("fingerprint", ""))
	})
	if not started.get("ok", false):
		return started
	event_producer = owner.get_event_producer()
	recording_consent_decided = true
	status_text = "記録に同意しました。操作と表示された観測を記録します。"
	queue_redraw()
	return {"ok": true}

func decline_recording_consent() -> void:
	if recording_consent_decided:
		return
	var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
	if owner != null:
		owner.begin_recording(false, "", {})
	event_producer = null
	recording_consent_decided = true
	status_text = "記録せずにプレイします。"
	queue_redraw()

func _recording_elapsed_ms() -> int:
	var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
	if owner == null or not owner.is_recording():
		return 0
	return owner.elapsed_ms()

func record_participant_drag(source_component: String, source_port: String, target_component: String, target_port: String, result: Dictionary, attempt_elapsed_ms: int) -> Dictionary:
	if not recording_consent_decided or event_producer == null:
		return {"valid": false, "errors": ["participant recording is not enabled"]}
	return SpatialRoomParticipantAdapter.record_drag(event_producer, source_component, source_port, target_component, target_port, result, attempt_elapsed_ms)

func record_participant_observations(observations: Array, first_elapsed_ms: int = -1) -> Dictionary:
	if not recording_consent_decided or event_producer == null:
		return {"valid": false, "errors": ["participant recording is not enabled"], "recorded": 0}
	var elapsed := _recording_elapsed_ms() if first_elapsed_ms < 0 else first_elapsed_ms
	return SpatialRoomParticipantAdapter.record_observations(event_producer, observations, elapsed)

func _initialize_topology() -> void:
	graph = PortTopologyGraph.new()
	var definitions := {
		SOURCE: {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}},
		CABLE: {
			"ports": {
				"end_a": {"compatibility_class": "vibration", "capacity": 1},
				"end_b": {"compatibility_class": "vibration", "capacity": 1}
			},
			"internal_links": [{"a": "end_a", "b": "end_b", "coupling": 0.8}]
		},
		RECEIVER: {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}},
		PANEL: {"ports": {"contact": {"compatibility_class": "vibration", "capacity": 1}}}
	}
	for component_id in definitions:
		var registered: Dictionary = graph.register_component(str(component_id), definitions[component_id])
		if not registered.get("valid", false):
			push_error("Spatial room component registration failed: %s" % registered.get("errors", []))
	var first := graph.attach_ports(SOURCE, "contact", CABLE, "end_a", 0.8)
	var second := graph.attach_ports(CABLE, "end_b", RECEIVER, "contact", 0.8)
	if not first.get("valid", false) or not second.get("valid", false):
		push_error("Spatial room initial attachment failed.")
	controller = CableInteractionController.new(graph)

func _refresh_shared_state() -> void:
	# Both consumers receive this exact graph projection and revision.
	render_projection = graph.topology_projection()
	var adapted: Dictionary = PortVibrationAdapter.build(render_projection, PHYSICAL_NODES)
	vibration_input = adapted
	rendered_revision = int(render_projection.get("revision", -1))
	adapted_revision = int(adapted.get("revision", -2)) if adapted.get("valid", false) else -1
	queue_redraw()

func move_endpoint(component_id: String, port_id: String, target_component_id: String, target_port_id: String) -> Dictionary:
	var begun: Dictionary = controller.begin_hold(component_id, port_id)
	if not begun.get("valid", false):
		return begun
	var connection_id := _connection_for_endpoint(component_id, port_id)
	if connection_id.is_empty():
		controller.cancel_hold()
		return {"valid": false, "errors": ["endpoint is not attached"]}
	var result: Dictionary = controller.reattach_on(connection_id, target_component_id, target_port_id)
	if result.get("valid", false):
		_refresh_shared_state()
	return result

func strike(frequency: float = 1.6) -> Dictionary:
	if not vibration_input.get("valid", false):
		return {"valid": false, "errors": vibration_input.get("errors", [])}
	var source_id := _vertex_id(SOURCE, "contact")
	var result: Dictionary = VibrationExperiment.perform_strike(
		vibration_input["nodes"], vibration_input["edges"], source_id, 1.0, frequency
	)
	last_observations = result.get("observations", []) if result.get("valid", false) else []
	var lines: Array[String] = []
	for item in last_observations:
		var decoded: Variant = JSON.parse_string(str(item.get("node_id", "[]")))
		var component_id := str(decoded[0]) if typeof(decoded) == TYPE_ARRAY and not decoded.is_empty() else ""
		var label := str({"metal": "金属片", "cable": "ケーブル", "receiver": "受け側", "panel": "木製パネル"}.get(component_id, component_id))
		var intensity := str(item.get("intensity", "none"))
		var visible_intensity := {"none": "反応なし", "low": "弱い", "medium": "中程度", "strong": "強い"}
		lines.append("%s：%s" % [label, str(visible_intensity.get(intensity, intensity))])
	observation_text = "観測： " + " / ".join(lines) if not lines.is_empty() else "観測：反応なし"
	if event_producer != null and not last_observations.is_empty():
		var recorded: Dictionary = record_participant_observations(last_observations)
		if not recorded.get("valid", false):
			push_warning("Displayed observations were not fully recorded: %s" % recorded.get("errors", []))
	queue_redraw()
	return result

func update_drag_preview(point: Vector2) -> void:
	drag_preview_position = point
	drag_preview_target = _nearest_port(point, 52.0) if controller != null and controller.held_component_id != "" else {}
	if not drag_preview_target.is_empty() and str(drag_preview_target.get("component_id", "")) == controller.held_component_id and str(drag_preview_target.get("port_id", "")) == controller.held_port_id:
		drag_preview_target = {}
	queue_redraw()

func _clear_drag_preview() -> void:
	drag_preview_target = {}
	drag_preview_position = Vector2.ZERO
	drag_origin_position = Vector2.ZERO
	queue_redraw()

func _connection_for_endpoint(component_id: String, port_id: String) -> String:
	for attachment in graph.attachments:
		var matches_a := str(attachment["a_component"]) == component_id and str(attachment["a_port"]) == port_id
		var matches_b := str(attachment["b_component"]) == component_id and str(attachment["b_port"]) == port_id
		if matches_a or matches_b:
			return str(attachment["connection_id"])
	return ""

func _vertex_id(component_id: String, port_id: String) -> String:
	return JSON.stringify([component_id, port_id])

func _unhandled_input(event: InputEvent) -> void:
	if not recording_consent_decided:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_Y:
				var consent_result := grant_recording_consent()
				if not consent_result.get("ok", false):
					status_text = "記録を開始できませんでした：%s" % str(consent_result.get("error", "unknown error"))
				queue_redraw()
			elif event.keycode == KEY_N:
				decline_recording_consent()
			else:
				return
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
			if owner == null or not owner.is_recording() or owner.coordinator.state != "exploring":
				status_text = "Commitmentへ進むには、記録に同意したAの探索セッションが必要です。"
				queue_redraw()
			else:
				# Mark the input before changing scenes: change_scene_to_file can detach
				# this node immediately, making get_viewport() unavailable afterward.
				get_viewport().set_input_as_handled()
				var commitment_result := get_tree().change_scene_to_file("res://scenes/commitment_room.tscn")
				if commitment_result != OK:
					push_error("Commitment room could not be opened: %s" % error_string(commitment_result))
				return
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_SPACE:
			var result := strike()
			status_text = "観測を更新しました。" if result.get("valid", false) else "振動計算に失敗しました。"
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_BACKSPACE:
			var owner: Variant = get_node_or_null("/root/ExperimentSessionOwner")
			if owner != null and owner.is_recording():
				owner.abandon()
			var navigation_result := get_tree().change_scene_to_file("res://scenes/main.tscn")
			if navigation_result != OK:
				push_error("Main scene could not be opened: %s" % error_string(navigation_result))
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and controller != null and controller.held_component_id != "":
			var cancelled_component := controller.held_component_id
			var cancelled_port := controller.held_port_id
			var cancelled_result: Dictionary = controller.cancel_hold()
			if event_producer != null:
				record_participant_drag(cancelled_component, cancelled_port, "", "", cancelled_result, maxi(0, drag_started_elapsed_ms))
			drag_started_elapsed_ms = -1
			held_connection_id = ""
			_clear_drag_preview()
			status_text = "操作をキャンセルしました。接続は変化していません。"
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventScreenDrag and event.index == 0:
		if controller != null and controller.held_component_id != "":
			update_drag_preview(event.position)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and controller != null and controller.held_component_id != "":
		update_drag_preview(event.position)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			var touch_pick := _nearest_port(event.position, 42.0)
			if touch_pick.is_empty():
				return
			var touch_begin: Dictionary = controller.begin_hold(str(touch_pick["component_id"]), str(touch_pick["port_id"]))
			if touch_begin.get("valid", false):
				drag_started_elapsed_ms = _recording_elapsed_ms()
				held_connection_id = _connection_for_endpoint(str(touch_pick["component_id"]), str(touch_pick["port_id"]))
				drag_origin_position = port_positions.get(_vertex_id(str(touch_pick["component_id"]), str(touch_pick["port_id"])), Vector2.ZERO)
				status_text = "接続端を移動中。別のポートで離すか、Escでキャンセル。"
				get_viewport().set_input_as_handled()
		else:
			if controller.held_component_id == "":
				return
			var touch_source_component := controller.held_component_id
			var touch_source_port := controller.held_port_id
			var touch_target := _nearest_port(event.position, 46.0)
			var touch_target_component := str(touch_target.get("component_id", ""))
			var touch_target_port := str(touch_target.get("port_id", ""))
			var touch_result: Dictionary
			if touch_target.is_empty():
				touch_result = controller.cancel_hold()
			elif not held_connection_id.is_empty():
				touch_result = controller.reattach_on(held_connection_id, str(touch_target["component_id"]), str(touch_target["port_id"]))
			else:
				touch_result = controller.release_on(str(touch_target["component_id"]), str(touch_target["port_id"]), 0.8)
			if event_producer != null:
				record_participant_drag(touch_source_component, touch_source_port, touch_target_component, touch_target_port, touch_result, maxi(0, drag_started_elapsed_ms))
			drag_started_elapsed_ms = -1
			held_connection_id = ""
			_clear_drag_preview()
			status_text = "接続を更新しました。" if touch_result.get("valid", false) else "接続を維持しました：%s" % str(touch_result.get("errors", []))
			if touch_result.get("valid", false):
				_refresh_shared_state()
			else:
				queue_redraw()
			get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var picked := _nearest_port(event.position, 28.0)
			if picked.is_empty():
				return
			var begun: Dictionary = controller.begin_hold(str(picked["component_id"]), str(picked["port_id"]))
			if begun.get("valid", false):
				drag_started_elapsed_ms = _recording_elapsed_ms()
				held_connection_id = _connection_for_endpoint(str(picked["component_id"]), str(picked["port_id"]))
				drag_origin_position = port_positions.get(_vertex_id(str(picked["component_id"]), str(picked["port_id"])), Vector2.ZERO)
				status_text = "接続端を移動中。別のポートで離すか、Escでキャンセル。"
				get_viewport().set_input_as_handled()
		else:
			if controller.held_component_id == "":
				return
			var source_component := controller.held_component_id
			var source_port := controller.held_port_id
			var target := _nearest_port(event.position, 34.0)
			var target_component := str(target.get("component_id", ""))
			var target_port := str(target.get("port_id", ""))
			var result: Dictionary
			if target.is_empty():
				result = controller.cancel_hold()
			elif not held_connection_id.is_empty():
				result = controller.reattach_on(held_connection_id, str(target["component_id"]), str(target["port_id"]))
			else:
				result = controller.release_on(str(target["component_id"]), str(target["port_id"]), 0.8)
			if event_producer != null:
				record_participant_drag(source_component, source_port, target_component, target_port, result, maxi(0, drag_started_elapsed_ms))
			drag_started_elapsed_ms = -1
			held_connection_id = ""
			_clear_drag_preview()
			status_text = "接続を更新しました。" if result.get("valid", false) else "接続を維持しました：%s" % str(result.get("errors", []))
			if result.get("valid", false):
				_refresh_shared_state()
			else:
				queue_redraw()
			get_viewport().set_input_as_handled()

func _nearest_port(point: Vector2, radius: float) -> Dictionary:
	var nearest := {}
	var nearest_distance := radius
	for vertex_id in render_projection.get("nodes", {}):
		var node: Dictionary = render_projection["nodes"][vertex_id]
		var position: Vector2 = port_positions.get(str(vertex_id), Vector2(-10000, -10000))
		var distance := point.distance_to(position)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = {"component_id": str(node["component_id"]), "port_id": str(node["port_id"])}
	return nearest

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(760, 500)), Color("#151b24"), true)
	if not recording_consent_decided:
		draw_rect(Rect2(Vector2(90, 155), Vector2(580, 175)), Color("#273747"), true)
		draw_string(ThemeDB.fallback_font, Vector2(125, 205), "研究用の操作・観測記録に同意しますか？", HORIZONTAL_ALIGNMENT_LEFT, 520, 19, Color("#ffffff"))
		draw_string(ThemeDB.fallback_font, Vector2(125, 245), "記録するのは操作結果と画面に表示された定性的観測です。", HORIZONTAL_ALIGNMENT_LEFT, 520, 14, Color("#c4ceda"))
		draw_string(ThemeDB.fallback_font, Vector2(125, 285), "Y：記録に同意して開始　 /  N：記録せずに開始", HORIZONTAL_ALIGNMENT_LEFT, 520, 15, Color("#c4ceda"))
		return
	if controller != null and controller.held_component_id != "":
		draw_line(drag_origin_position, drag_preview_position, Color("#a7d8f0"), 3.0, true)
		if not drag_preview_target.is_empty():
			var preview_id := _vertex_id(str(drag_preview_target["component_id"]), str(drag_preview_target["port_id"]))
			var preview_point: Vector2 = port_positions.get(preview_id, drag_preview_position)
			draw_circle(preview_point, 25.0, Color(0.45, 0.85, 0.65, 0.22))
			draw_arc(preview_point, 25.0, 0.0, TAU, 48, Color("#8ce0b5"), 3.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(28, 42), "因果構造の実験室", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#f0f3f7"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 70), status_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#c4ceda"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 104), observation_text, HORIZONTAL_ALIGNMENT_LEFT, 700, 14, Color("#9ed6ad"))
	for edge in render_projection.get("edges", []):
		var a := str(edge["a"])
		var b := str(edge["b"])
		var from_position: Vector2 = port_positions.get(a, Vector2.ZERO)
		var to_position: Vector2 = port_positions.get(b, Vector2.ZERO)
		var color := Color("#55b7d5") if str(edge.get("kind", "")) == "internal" else Color("#e0a84f")
		draw_line(from_position, to_position, color, 7.0, true)
	for vertex_id in render_projection.get("nodes", {}):
		var position: Vector2 = port_positions.get(str(vertex_id), Vector2.ZERO)
		var node: Dictionary = render_projection["nodes"][vertex_id]
		var component_id := str(node["component_id"])
		var label: String = str({"metal": "金属片", "cable": "ケーブル端", "receiver": "受け側", "panel": "木製パネル"}.get(component_id, component_id))
		draw_circle(position, 15.0, Color("#f1f4f8"))
		draw_circle(position, 8.0, Color("#263747"))
		draw_string(ThemeDB.fallback_font, position + Vector2(-34, 34), label, HORIZONTAL_ALIGNMENT_LEFT, 100, 14, Color("#e8edf3"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 470), "Space：叩く   /   左ドラッグ：接続変更   /   C：Commitmentへ   /   Esc：キャンセル   /   Backspace：戻る   /   Revision: %d" % rendered_revision, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#9caaba"))
