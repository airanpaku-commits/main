class_name HeldOutRoom
extends Node2D

const HeldOutTransferFixture = preload("res://scripts/held_out_transfer_fixture.gd")
const CableInteractionController = preload("res://scripts/cable_interaction_controller.gd")
const PortVibrationAdapter = preload("res://scripts/port_vibration_adapter.gd")
const VibrationExperiment = preload("res://scripts/vibration_experiment.gd")
const ParticipantProjection = preload("res://scripts/participant_projection.gd")
const ParticipantObservationPresentation = preload("res://scripts/participant_observation_presentation.gd")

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

func _refresh_shared_state() -> void:
	render_projection = graph.topology_projection()
	participant_projection = ParticipantProjection.build(render_projection, PORT_POSITIONS, LABELS)
	if not participant_projection.get("valid", false):
		push_error("Participant projection failed: %s" % participant_projection.get("errors", []))
	vibration_input = PortVibrationAdapter.build(render_projection, physical_nodes)
	rendered_revision = int(participant_projection.get("revision", -1))
	adapted_revision = int(vibration_input.get("revision", -2)) if vibration_input.get("valid", false) else -1
	queue_redraw()

func connect_transfer_endpoint(target_component: String, target_port: String) -> Dictionary:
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
	observation_text = "観測： " + " / ".join(lines) if not lines.is_empty() else "観測：反応なし"
	queue_redraw()
	return result

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			var result := strike()
			status_text = "観測を更新しました。" if result.get("valid", false) else "観測に失敗しました。"
			queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_BACKSPACE:
			get_tree().change_scene_to_file("res://scenes/spatial_room.tscn")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and controller.held_component_id != "":
			controller.cancel_hold()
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
				status_text = "接続端を移動中。Escでキャンセル。"
				get_viewport().set_input_as_handled()
		else:
			if controller.held_component_id == "":
				return
			var target := _nearest_port(event.position, 38.0)
			var result: Dictionary
			if target.is_empty():
				result = controller.cancel_hold()
			else:
				result = controller.release_on(str(target["component_id"]), str(target["port_id"]), 0.8)
			held_component = ""
			held_port = ""
			preview_target = {}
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

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(920, 520)), Color("#151b24"), true)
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
	draw_string(ThemeDB.fallback_font, Vector2(28, 492), "Space：振動を観測   /   ドラッグ：接続   /   Esc：キャンセル   /   Backspace：Topology Aへ   /   Revision: %d" % rendered_revision, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#9caaba"))
