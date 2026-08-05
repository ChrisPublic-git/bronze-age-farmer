extends Node

## Hero's-home smoke test — enterable-building template applied to the
## protagonist's own dwelling (no keeper): exterior + hidden interior + door
## pair, furnished (hearth, bed, quern, storage pots, stool).
## Run: Godot --headless --path . res://tests/hero_home_smoke.tscn

const HERO_HOME_INTERIOR_POS = Vector2(-1100, -500)

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("HERO HOME SMOKE: PASS")
	else:
		print("HERO HOME SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("HERO HOME SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	var home = nature.get_node_or_null("HeroHome")
	var interior = nature.get_node_or_null("HeroHomeInterior")
	check(home != null, "hero's home is placed near the spawn")
	check(interior != null, "hero's home interior is placed")
	if home == null or interior == null:
		_finish()
		return

	check(interior.position.is_equal_approx(HERO_HOME_INTERIOR_POS), "interior is in its hidden slot")
	for prop in ["Hearth", "Bed", "Quern", "StoragePots", "Stool"]:
		check(interior.has_node(prop), "interior has a %s" % prop)

	var entry = home.get_node("EntryDoor")
	var exit = interior.get_node("ExitDoor")
	check(entry.target.is_equal_approx(HERO_HOME_INTERIOR_POS + Vector2(0, 44)),
		"the home door leads to the interior")
	check(exit.target.is_equal_approx(home.position + Vector2(0, 16)),
		"the interior door leads back out")
	var floor_rect = Rect2(interior.position - Vector2(100, 75), Vector2(200, 150))
	check(floor_rect.has_point(entry.target), "entering lands the player on the interior floor")

	_finish()
