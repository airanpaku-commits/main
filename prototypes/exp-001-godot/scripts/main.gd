extends Control

var world: WorldState
var resolver: MockInteractionResolver
var action_input: LineEdit
var output: RichTextLabel
var state_view: RichTextLabel
var history_view: RichTextLabel

func _ready() -> void:
	world = WorldState.new()
	resolver = MockInteractionResolver.new()
	_build_ui()
	_refresh()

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
	output.custom_minimum_size.y = 72
	output.fit_content = true
	output.bbcode_enabled = true
	layout.add_child(output)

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
