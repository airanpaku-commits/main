extends Control

var world: WorldState
var resolver: MockInteractionResolver
var action_input: LineEdit
var output: RichTextLabel
var state_view: RichTextLabel
var history_view: RichTextLabel
var spatial_room_button: Button
var held_out_room_button: Button
var strike_frequency: SpinBox
var vibration_output: RichTextLabel
var vibration_trace_view: RichTextLabel
var vibration_trace: Array[Dictionary] = []
var prediction_selectors: Dictionary = {}
var prediction_title: Label
var prediction_row: HBoxContainer
var phase_label: Label
var phase_button: Button
var active_phase := "unprompted_exploration"
var vibration_graph: TopologyGraph
var vibration_edges: Array = []
var weight_connected := true
var weight_edge_id := ""

const VIBRATION_NODES := {
	"metal": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
	"cable": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1},
	"weight": {"mass": 1.0, "stiffness": 100.0, "damping": 0.3},
	"isolated": {"mass": 1.0, "stiffness": 100.0, "damping": 0.1}
}
const WEIGHT_CABLE_COUPLING := 0.8
const NODE_LABELS := {
	"metal": "金属片（振動源）",
	"cable": "ケーブル",
	"weight": "吊り下げ重り",
	"isolated": "孤立した木製パネル"
}

func _ready() -> void:
	world = WorldState.new()
	resolver = MockInteractionResolver.new()
	_initialize_vibration_topology()
	_build_ui()
	_refresh()

func _on_open_spatial_room() -> void:
	var result := get_tree().change_scene_to_file("res://scenes/spatial_room.tscn")
	if result != OK:
		push_error("Spatial room could not be opened: %s" % error_string(result))

func _on_open_held_out_room() -> void:
	var result := get_tree().change_scene_to_file("res://scenes/held_out_room.tscn")
	if result != OK:
		push_error("Held-out room could not be opened: %s" % error_string(result))

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var heading := Label.new()
	heading.text = "Beyond Fixed Rules — Experiment 001"
	heading.add_theme_font_size_override("font_size", 24)
	layout.add_child(heading)

	var intro := Label.new()
	intro.text = "オブジェクトの組み合わせを試し、ゲーム世界の状態変化を観察するプロトタイプ"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(intro)

	spatial_room_button = Button.new()
	spatial_room_button.text = "研究セッション開始 — 空間実験を開く（A探索→Commitment→B）"
	spatial_room_button.pressed.connect(_on_open_spatial_room)
	layout.add_child(spatial_room_button)

	held_out_room_button = Button.new()
	held_out_room_button.text = "B単独デモを開く — AのCommitment・記録は引き継がれません"
	held_out_room_button.pressed.connect(_on_open_held_out_room)
	layout.add_child(held_out_room_button)

	var mode := Label.new()
	mode.text = "現在の解釈器：ローカルデモルール（AI未接続）"
	mode.add_theme_color_override("font_color", Color(0.85, 0.65, 0.25))
	layout.add_child(mode)

	action_input = LineEdit.new()
	action_input.placeholder_text = "例：水を金属板にかける"
	action_input.text_submitted.connect(_on_submit)
	layout.add_child(action_input)

	var buttons := HBoxContainer.new()
	layout.add_child(buttons)
	var run_button := Button.new()
	run_button.text = "操作を実行"
	run_button.pressed.connect(_on_submit.bind(""))
	buttons.add_child(run_button)
	var reset_button := Button.new()
	reset_button.text = "状態をリセット"
	reset_button.pressed.connect(_on_reset)
	buttons.add_child(reset_button)

	output = RichTextLabel.new()
	output.custom_minimum_size.y = 48
	output.fit_content = true
	output.bbcode_enabled = true
	layout.add_child(output)

	_build_vibration_panel(layout)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(columns)

	var state_panel := VBoxContainer.new()
	state_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(state_panel)
	var state_title := Label.new()
	state_title.text = "現在の世界状態"
	state_panel.add_child(state_title)
	state_view = RichTextLabel.new()
	state_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	state_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	state_view.fit_content = false
	state_panel.add_child(state_view)

	var history_panel := VBoxContainer.new()
	history_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(history_panel)
	var history_title := Label.new()
	history_title.text = "操作履歴"
	history_panel.add_child(history_title)
	history_view = RichTextLabel.new()
	history_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	history_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_view.fit_content = false
	history_panel.add_child(history_view)

func _build_vibration_panel(parent: VBoxContainer) -> void:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	panel.add_child(content)

	var title := Label.new()
	title.text = "The Listening Span — 振動の実験"
	title.add_theme_font_size_override("font_size", 18)
	content.add_child(title)

	var description := Label.new()
	description.text = "独立した振動ルールのローカルデモです。A-to-B転移セッションや参加者用Recorderには接続されていません。"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)

	phase_label = Label.new()
	phase_label.text = "独立デモ：探索フェーズ — A-to-B研究セッションとは別"
	content.add_child(phase_label)
	phase_button = Button.new()
	phase_button.text = "探索を終えて予測実験へ"
	phase_button.pressed.connect(_on_advance_to_forecast)
	content.add_child(phase_button)

	var controls := HBoxContainer.new()
	content.add_child(controls)
	var frequency_label := Label.new()
	frequency_label.text = "入力周波数"
	controls.add_child(frequency_label)
	strike_frequency = SpinBox.new()
	strike_frequency.min_value = 0.5
	strike_frequency.max_value = 4.0
	strike_frequency.step = 0.1
	strike_frequency.value = 1.6
	strike_frequency.suffix = " Hz"
	strike_frequency.custom_minimum_size.x = 110
	controls.add_child(strike_frequency)


	prediction_title = Label.new()
	prediction_title.text = "叩く前に予測してください"
	content.add_child(prediction_title)
	prediction_row = HBoxContainer.new()
	content.add_child(prediction_row)
	for node_id in ["cable", "weight", "isolated"]:
		var column := VBoxContainer.new()
		prediction_row.add_child(column)
		var label := Label.new()
		label.text = str(NODE_LABELS[node_id])
		column.add_child(label)
		var selector := OptionButton.new()
		selector.add_item("未予測")
		selector.add_item("反応なし")
		selector.add_item("弱い反応")
		selector.add_item("中程度の反応")
		selector.add_item("強い反応")
		column.add_child(selector)
		prediction_selectors[node_id] = selector
	prediction_title.hide()
	prediction_row.hide()

	var toggle_button := Button.new()
	toggle_button.text = "ケーブルと重りの接続を切り替える"
	toggle_button.pressed.connect(_on_toggle_weight_connection)
	content.add_child(toggle_button)
	var reset_connection_button := Button.new()
	reset_connection_button.text = "接続を初期状態に戻す"
	reset_connection_button.pressed.connect(_on_reset_vibration_connection)
	content.add_child(reset_connection_button)

	var strike_button := Button.new()
	strike_button.text = "金属片を叩く"
	strike_button.pressed.connect(_on_strike)
	controls.add_child(strike_button)
	var clear_button := Button.new()
	clear_button.text = "実験ログを消去"
	clear_button.pressed.connect(_on_clear_vibration_trace)
	controls.add_child(clear_button)

	vibration_output = RichTextLabel.new()
	vibration_output.custom_minimum_size.y = 54
	vibration_output.fit_content = true
	vibration_output.bbcode_enabled = true
	content.add_child(vibration_output)

	vibration_trace_view = RichTextLabel.new()
	vibration_trace_view.custom_minimum_size.y = 72
	vibration_trace_view.fit_content = true
	content.add_child(vibration_trace_view)
	_refresh_vibration_trace()

func _on_advance_to_forecast() -> void:
	if active_phase != "unprompted_exploration":
		return
	active_phase = "forecast_trial"
	phase_label.text = "Phase 2 / 3：予測実験"
	phase_button.hide()
	prediction_title.show()
	prediction_row.show()
	vibration_output.text = "探索フェーズを終了しました。次の実験から予測を記録します。"

func _on_strike() -> void:
	var predictions: Dictionary = {}
	for node_id in prediction_selectors:
		var selector: OptionButton = prediction_selectors[node_id]
		predictions[node_id] = selector.get_item_text(selector.get_selected())
	if active_phase == "forecast_trial":
		var forecast_check: Dictionary = PredictionTrial.validate_forecast_coverage(
			predictions, ["cable", "weight", "isolated"]
		)
		if not bool(forecast_check.get("valid", false)):
			vibration_output.text = "[color=tomato]全対象の予測を選択してから実験してください。[/color]"
			return
	else:
		predictions.clear()
	var result: Dictionary = VibrationExperiment.perform_strike(
		VIBRATION_NODES,
		vibration_edges,
		"metal",
		1.0,
		strike_frequency.value,
		0.02
	)
	if not bool(result.get("valid", false)):
		vibration_output.text = "[color=tomato]実験を実行できませんでした。[/color]"
		return

	var observations: Array = result["observations"]
	var comparison: Dictionary = {}
	if active_phase == "forecast_trial":
		comparison = PredictionTrial.compare(predictions, observations)
	var lines: Array[String] = []
	for observation in observations:
		var node_id := str(observation["node_id"])
		var intensity := str(observation["intensity"])
		var label := str(NODE_LABELS.get(node_id, node_id))
		var visible_result := "反応なし"
		if intensity == "low":
			visible_result = "弱い反応"
		elif intensity == "medium":
			visible_result = "中程度の反応"
		elif intensity == "strong":
			visible_result = "強い反応"
		lines.append("%s：%s" % [label, visible_result])

	var comparison_lines: Array[String] = []
	if active_phase == "forecast_trial":
		for item in comparison["items"]:
			comparison_lines.append("%s：予測 %s / 実際 %s / %s" % [str(NODE_LABELS.get(item["node_id"], item["node_id"])), item["predicted"], item["actual"], "一致" if item["correct"] else "不一致"])
	if active_phase == "forecast_trial":
		vibration_output.text = "[b]観測結果（周波数 %.1f Hz）[/b]\n%s\n[b]予測一致：%d / %d[/b]\n%s" % [strike_frequency.value, "\n".join(lines), int(comparison["correct"]), int(comparison["total"]), "\n".join(comparison_lines)]
	else:
		vibration_output.text = "[b]探索中の観測結果（周波数 %.1f Hz）[/b]\n%s" % [strike_frequency.value, "\n".join(lines)]
	vibration_trace.append({
		"experiment": vibration_trace.size() + 1,
		"phase": active_phase,
		"frequency": strike_frequency.value,
		"predictions": predictions.duplicate(true),
		"comparison": comparison.duplicate(true),
		"connected": weight_connected,
		"trace": result["trace"].duplicate(true)
	})
	_refresh_vibration_trace()


func _initialize_vibration_topology() -> void:
	vibration_graph = TopologyGraph.new({
		"metal": {"port_type": "vibration"},
		"cable": {"port_type": "vibration"},
		"weight": {"port_type": "vibration"},
		"isolated": {"port_type": "vibration"}
	})
	vibration_graph.connect_nodes("metal", "cable", WEIGHT_CABLE_COUPLING)
	var weight_result: Dictionary = vibration_graph.connect_nodes("cable", "weight", WEIGHT_CABLE_COUPLING)
	weight_edge_id = str(weight_result.get("edge", {}).get("edge_id", ""))
	weight_connected = bool(weight_result.get("valid", false))
	_rebuild_vibration_edges()

func _on_toggle_weight_connection() -> void:
	if weight_connected:
		var disconnected: Dictionary = vibration_graph.disconnect_edge(weight_edge_id)
		if not bool(disconnected.get("valid", false)):
			vibration_output.text = "接続を切断できませんでした。"
			return
		weight_connected = false
	else:
		var connected: Dictionary = vibration_graph.connect_nodes("cable", "weight", WEIGHT_CABLE_COUPLING)
		if not bool(connected.get("valid", false)):
			vibration_output.text = "接続できませんでした：" + str(connected.get("errors", []))
			return
		weight_edge_id = str(connected.get("edge", {}).get("edge_id", ""))
		weight_connected = true
	_rebuild_vibration_edges()
	vibration_output.text = "ケーブルと重りの接続：" + ("接続" if weight_connected else "切断") + "。同じ条件で再実験してください。"

func _on_reset_vibration_connection() -> void:
	if not weight_connected:
		var connected: Dictionary = vibration_graph.connect_nodes("cable", "weight", WEIGHT_CABLE_COUPLING)
		if bool(connected.get("valid", false)):
			weight_edge_id = str(connected.get("edge", {}).get("edge_id", ""))
			weight_connected = true
	_rebuild_vibration_edges()
	vibration_output.text = "接続を初期状態に戻しました。"

func _rebuild_vibration_edges() -> void:
	var graph_snapshot: Dictionary = vibration_graph.snapshot()
	vibration_edges = graph_snapshot.get("edges", []).duplicate(true)

func _on_clear_vibration_trace() -> void:
	vibration_trace.clear()
	vibration_output.text = "実験ログを消去しました。"
	_refresh_vibration_trace()

func _refresh_vibration_trace() -> void:
	if vibration_trace_view == null:
		return
	var entries: Array[String] = []
	for item in vibration_trace:
		var event_count: int = item["trace"].size()
		entries.append("実験 %d：%.1f Hz / %d events" % [
			int(item["experiment"]), float(item["frequency"]), event_count
		])
	vibration_trace_view.text = "実験履歴\n" + (
		"\n".join(entries) if not entries.is_empty() else "まだ実験はありません。"
	)

func _on_submit(_unused: String = "") -> void:
	var action := action_input.text.strip_edges()
	if action.is_empty():
		return
	var proposed: Dictionary = resolver.resolve(action, world.snapshot())
	var applied := world.apply_result(proposed)
	if applied:
		output.text = "[b]結果[/b] " + str(proposed.get("explanation", ""))
	else:
		output.text = "[color=tomato]状態変更案を適用できませんでした。[/color]"
	_refresh()
	action_input.clear()

func _on_reset() -> void:
	world = WorldState.new()
	output.text = "初期状態に戻しました。"
	_refresh()

func _refresh() -> void:
	state_view.text = world.describe()
	var entries: Array[String] = []
	for item in world.history:
		entries.append("• %s\n  %s" % [item["action"], item["explanation"]])
	history_view.text = "\n\n".join(entries) if not entries.is_empty() else "まだ操作はありません。"
