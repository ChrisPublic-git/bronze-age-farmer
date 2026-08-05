extends Node

## Weaver smoke test — second use of the enterable-building template: exterior
## + hidden interior + carry-through door pair, furnished (loom, dye pots,
## wool, spindle, cloth), with the Weaver.
## Run: Godot --headless --path . res://tests/weaver_smoke.tscn

const WEAVER_INTERIOR_POS = Vector2(-1100, -800)

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("WEAVER SMOKE: PASS")
	else:
		print("WEAVER SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("WEAVER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	var house = nature.get_node_or_null("WeaverHouse")
	var interior = nature.get_node_or_null("WeaverInterior")
	var weaver = nature.get_node_or_null("Weaver")
	check(house != null, "weaver house is placed in the village")
	check(interior != null, "weaver interior is placed")
	check(weaver != null, "the Weaver stands at her loom")
	if house == null or interior == null:
		_finish()
		return

	check(interior.position.is_equal_approx(WEAVER_INTERIOR_POS), "interior is in its hidden slot")
	for prop in ["Loom", "DyePots", "WoolBasket", "Spindle", "ClothStack"]:
		check(interior.has_node(prop), "interior has a %s" % prop)

	var entry = house.get_node("EntryDoor")
	var exit = interior.get_node("ExitDoor")
	check(entry.target.is_equal_approx(WEAVER_INTERIOR_POS + Vector2(0, 44)),
		"the weaver door leads to the interior")
	check(exit.target.is_equal_approx(house.position + Vector2(0, 16)),
		"the interior door leads back out")
	var floor_rect = Rect2(interior.position - Vector2(100, 75), Vector2(200, 150))
	check(floor_rect.has_point(entry.target), "entering lands the player on the interior floor")

	if weaver != null:
		check(weaver.dialogue_file != "", "Weaver has a dialogue file")
		var spr = weaver.get_node_or_null("Sprite")
		check(spr != null and spr.texture != null, "Weaver has a sprite")

	_finish()
