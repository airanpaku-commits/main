class_name ParticipantObservationPresentation
extends RefCounted

# Converts model output into the exact qualitative observation shown to a player.
# Deliberately excludes amplitudes, paths, physical parameters and evaluator metadata.
const ALLOWED_INTENSITIES := ["none", "low", "medium", "strong"]
const INTENSITY_LABELS := {
	"none": "反応なし",
	"low": "弱い",
	"medium": "中程度",
	"strong": "強い"
}

static func from_model_observation(item: Dictionary, participant_labels: Dictionary) -> Dictionary:
	var decoded: Variant = JSON.parse_string(str(item.get("node_id", "[]")))
	if typeof(decoded) != TYPE_ARRAY or decoded.size() != 2:
		return {"valid": false, "errors": ["observation node id must identify one component port"]}
	var object_id := str(decoded[0])
	var intensity := str(item.get("intensity", ""))
	if not participant_labels.has(object_id):
		return {"valid": false, "errors": ["observation object is not in the participant projection"]}
	if not ALLOWED_INTENSITIES.has(intensity):
		return {"valid": false, "errors": ["observation intensity is not a participant-safe category"]}
	var display_text := "%s：%s" % [str(participant_labels[object_id]), str(INTENSITY_LABELS[intensity])]
	return {
		"valid": true,
		"observation_id": object_id,
		"intensity": intensity,
		"display_text": display_text
	}
