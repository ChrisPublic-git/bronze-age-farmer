extends Node

## Smithy smoke test — the enterable-building template: exterior + hidden
## interior + carry-through door pair, furnished, with Forge-Mistress Senna.
## Run: Godot --headless --path . res://tests/smithy_smoke.tscn

const SMITHY_INTERIOR_POS = Vector2(-1100, -1100)

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("SMITHY SMOKE: PASS")
	else:
		print("SMITHY SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("SMITHY SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- the buildings exist ---
	var smithy = nature.get_node_or_null("Smithy")
	var interior = nature.get_node_or_null("SmithyInterior")
	var senna = nature.get_node_or_null("ForgeMistressSenna")
	check(smithy != null, "smithy exterior is placed in the village")
	check(interior != null, "smithy interior is placed")
	check(senna != null, "Forge-Mistress Senna stands in the smithy")
	if smithy == null or interior == null:
		_finish()
		return

	# --- the interior sits in its hidden slot, fully furnished ---
	check(interior.position.is_equal_approx(SMITHY_INTERIOR_POS), "interior is in its hidden NW slot")
	for prop in ["Forge", "Anvil", "Bellows", "ToolRack", "WaresBench", "Ingots"]:
		check(interior.has_node(prop), "interior has a %s" % prop)

	# --- the carry-through door pair links exterior <-> interior coherently ---
	var entry = smithy.get_node("EntryDoor")
	var exit = interior.get_node("ExitDoor")
	check(entry.target.is_equal_approx(SMITHY_INTERIOR_POS + Vector2(0, 44)),
		"the smithy door leads to the interior")
	check(exit.target.is_equal_approx(smithy.position + Vector2(0, 16)),
		"the interior door leads back out to the smithy")

	# entering lands you inside the interior's floor footprint (200x150, centered)
	var landed = entry.target
	var floor_rect = Rect2(interior.position - Vector2(100, 75), Vector2(200, 150))
	check(floor_rect.has_point(landed), "entering lands the player on the interior floor")

	# --- Senna is wired for interaction ---
	if senna != null:
		check(senna.dialogue_file != "", "Senna has a dialogue file")
		var spr = senna.get_node_or_null("Sprite")
		check(spr != null and spr.texture != null, "Senna has a sprite")

	_finish()
