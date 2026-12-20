class_name PredictionTrial
extends RefCounted

# Compares player forecasts with observations; this is not a measure of understanding.
static func validate_forecast_coverage(predictions: Dictionary, required_targets: Array) -> Dictionary:
	var errors: Array[String] = []
	var required: Array[String] = []
	for target in required_targets:
		var target_id := str(target)
		if required.has(target_id):
			errors.append("required target list contains duplicates")
		else:
			required.append(target_id)
	for target_id in required:
		if not predictions.has(target_id):
			errors.append("missing forecast for target: " + target_id)
		elif str(predictions[target_id]) == "未予測" or str(predictions[target_id]).strip_edges().is_empty():
			errors.append("forecast is not committed for target: " + target_id)
	for target in predictions:
		if not required.has(str(target)):
			errors.append("unexpected forecast target: " + str(target))
	return {"valid": errors.is_empty(), "errors": errors}

static func compare(predictions: Dictionary, observations: Array) -> Dictionary:
	var observed: Dictionary = {}
	for item in observations:
		if item is Dictionary and item.has("node_id"):
			var label := "反応なし"
			match str(item.get("intensity", "none")):
				"low": label = "弱い反応"
				"medium": label = "中程度の反応"
				"strong": label = "強い反応"
			observed[str(item["node_id"])] = label
	var rows: Array[Dictionary] = []
	var correct := 0
	var keys: Array = predictions.keys()
	keys.sort()
	for node_id in keys:
		var predicted := str(predictions[node_id])
		var actual := str(observed.get(str(node_id), "反応なし"))
		var matches := predicted == actual
		if matches:
			correct += 1
		rows.append({"node_id": str(node_id), "predicted": predicted, "actual": actual, "correct": matches})
	return {"items": rows, "correct": correct, "total": rows.size()}
