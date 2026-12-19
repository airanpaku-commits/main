class_name PredictionTrial
extends RefCounted

# Compares player forecasts with observations; this is not a measure of understanding.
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
