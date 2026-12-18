extends SceneTree

const WorldState = preload("res://scripts/world_state.gd")
const MockInteractionResolver = preload("res://scripts/mock_interaction_resolver.gd")

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	await _test_main_scene_starts()
	_test_water_then_battery_interaction()
	_test_water_is_consumed_and_cannot_be_reused()
	_test_rope_and_wood_interaction()
	_test_snapshot_is_deep_copy()
	_test_invalid_change_is_atomic()
	_test_rejects_invalid_values()
	_test_rejects_duplicate_property_changes()
	_test_unknown_action_is_recorded_without_state_change()
	print("\nTEST SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_main_scene_starts() -> void:
	var packed_scene = load("res://scenes/main.tscn") as PackedScene
	_check(packed_scene != null, "main scene resource loads")
	if packed_scene == null:
		return
	var instance = packed_scene.instantiate()
	root.add_child(instance)
	await process_frame
	_check(instance.get_child_count() > 0, "main scene initializes its UI")
	instance.queue_free()
	await process_frame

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

func _test_invalid_change_is_atomic() -> void:
	var world = WorldState.new()
	var proposal := {
		"action": "malformed",
		"explanation": "must not partially apply",
		"changes": [
			{"object_id": "metal_plate", "property": "wet", "value": true},
			{"object_id": "missing_object", "property": "wet", "value": true}
		]
	}
	_check(not world.apply_result(proposal), "proposal with unknown object is rejected")
	_check(world.objects["metal_plate"]["wet"] == false, "rejected proposal applies no partial changes")
	_check(world.history.is_empty(), "rejected proposal is not recorded")

func _test_rejects_invalid_values() -> void:
	var world = WorldState.new()
	_check(not world.apply_result({"changes": [{"object_id": "battery", "property": "charge", "value": -1}]}), "negative battery charge rejected")
	_check(not world.apply_result({"changes": [{"object_id": "metal_plate", "property": "wet", "value": "yes"}]}), "wrong property type rejected")
	_check(not world.apply_result({"changes": [{"object_id": "battery", "property": "name", "value": "infinite"}]}), "immutable metadata cannot be changed")

func _test_rejects_duplicate_property_changes() -> void:
	var world = WorldState.new()
	var proposal := {
		"changes": [
			{"object_id": "metal_plate", "property": "wet", "value": true},
			{"object_id": "metal_plate", "property": "wet", "value": false}
		]
	}
	_check(not world.apply_result(proposal), "duplicate changes to one property rejected")
	_check(world.objects["metal_plate"]["wet"] == false, "duplicate proposal leaves state unchanged")

func _test_unknown_action_is_recorded_without_state_change() -> void:
	var world = WorldState.new()
	var resolver = MockInteractionResolver.new()
	var before: Dictionary = world.snapshot()
	var proposal: Dictionary = resolver.resolve("未知の装置を起動する", before)
	_check(world.apply_result(proposal), "unrecognized action can be recorded as a no-op")
	_check(world.objects == before, "unrecognized action does not alter world state")
