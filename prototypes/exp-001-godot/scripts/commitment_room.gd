class_name CommitmentRoom
extends Control

var session_owner: Variant
var causal_claim_input: TextEdit
var alternative_input: TextEdit
var counterfactual_input: TextEdit
var status_label: Label
var submit_button: Button

func _ready() -> void:
	configure_owner(get_node_or_null("/root/ExperimentSessionOwner"))
	_build_ui()

func configure_owner(owner: Variant) -> void:
	session_owner = owner

func submit_commitment(payload: Dictionary, navigate_to_b: bool = true) -> Dictionary:
	if session_owner == null or not session_owner.is_recording() or session_owner.coordinator == null or session_owner.coordinator.state != "exploring":
		return {"ok": false, "errors": ["an active A exploration session is required"]}
	var committed: Dictionary = session_owner.record_model_commitment(payload)
	if not committed.get("valid", false):
		return {"ok": false, "errors": committed.get("errors", [])}
	var revealed: Dictionary = session_owner.reveal_b()
	if not revealed.get("valid", false):
		return {"ok": false, "errors": revealed.get("errors", [])}
	var authorized: Dictionary = session_owner.authorize_holdout_entry()
	if not authorized.get("ok", false):
		return {"ok": false, "errors": [authorized.get("error", "B entry could not be authorized")]}
	if navigate_to_b:
		var navigation := get_tree().change_scene_to_file("res://scenes/held_out_room.tscn")
		if navigation != OK:
			return {"ok": false, "errors": ["B scene could not be opened: " + error_string(navigation)]}
	return {"ok": true, "commitment_event": committed.get("event", {}), "reveal_event": revealed.get("event", {})}

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)
	var heading := Label.new()
	heading.text = "発見した因果モデルを確定する"
	heading.add_theme_font_size_override("font_size", 24)
	layout.add_child(heading)
	var explanation := Label.new()
	explanation.text = "Aで観察したことから、あなたが考える仕組みを記述してください。正解を選ぶ画面ではありません。確定後、Bの構造を表示します。"
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(explanation)
	causal_claim_input = _add_text_field(layout, "因果主張：何が何に影響すると考えますか？")
	alternative_input = _add_text_field(layout, "代替仮説：別の説明として何が考えられますか？")
	counterfactual_input = _add_text_field(layout, "反事実予測：原因を取り除いたら何が変わると予測しますか？")
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)
	var buttons := HBoxContainer.new()
	layout.add_child(buttons)
	submit_button = Button.new()
	submit_button.text = "Commitmentを確定してBへ"
	submit_button.pressed.connect(_on_submit)
	buttons.add_child(submit_button)
	var back_button := Button.new()
	back_button.text = "Aの探索に戻る"
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/spatial_room.tscn"))
	buttons.add_child(back_button)
	if session_owner == null or not session_owner.is_recording() or session_owner.coordinator.state != "exploring":
		status_label.text = "有効なA探索セッションがありません。Mainから研究セッションを開始してください。"
		submit_button.disabled = true

func _add_text_field(parent: VBoxContainer, prompt: String) -> TextEdit:
	var label := Label.new()
	label.text = prompt
	parent.add_child(label)
	var editor := TextEdit.new()
	editor.custom_minimum_size = Vector2(0, 72)
	editor.placeholder_text = "1〜1000文字"
	editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	parent.add_child(editor)
	return editor

func _on_submit() -> void:
	var result := submit_commitment({"causal_claim": causal_claim_input.text, "alternative_hypothesis": alternative_input.text, "counterfactual": counterfactual_input.text})
	if not result.get("ok", false):
		status_label.text = "確定できませんでした：%s" % str(result.get("errors", []))
