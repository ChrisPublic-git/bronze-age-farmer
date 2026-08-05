extends Node

## Villager-homes smoke test — Tekem's and Ea-Nasir's enterable homes: two
## dwellings converted from anonymous roundhouses, each with a furnished hidden
## interior, a carry-through door pair, and a resident inside. Ea-Nasir's home
## carries his merchant goods (copper ingots, clay tablets, trade chest).
## Run: Godot --headless --path . res://tests/villager_homes_smoke.tscn

const TEKEM_HOME_INTERIOR_POS = Vector2(-800, -1100)
const EANASIR_HOME_INTERIOR_POS = Vector2(-800, -800)

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("VILLAGER HOMES SMOKE: PASS")
	else:
		print("VILLAGER HOMES SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _check_home(nature, ext_name, npc_name, int_pos, props):
	var home = nature.get_node_or_null(ext_name)
	var interior = nature.get_node_or_null(ext_name + "Interior")
	var resident = nature.get_node_or_null(npc_name)
	check(home != null, "%s exterior is placed" % ext_name)
	check(interior != null, "%s interior is placed" % ext_name)
	check(resident != null, "%s waits inside" % npc_name)
	if home == null or interior == null:
		return
	check(interior.position.is_equal_approx(int_pos), "%s interior is in its hidden slot" % ext_name)
	for prop in props:
		check(interior.has_node(prop), "%s interior has a %s" % [ext_name, prop])
	var entry = home.get_node("EntryDoor")
	var exit = interior.get_node("ExitDoor")
	check(entry.target.is_equal_approx(int_pos + Vector2(0, 44)), "%s door leads in" % ext_name)
	check(exit.target.is_equal_approx(home.position + Vector2(0, 16)), "%s door leads back out" % ext_name)
	var floor_rect = Rect2(interior.position - Vector2(100, 75), Vector2(200, 150))
	check(floor_rect.has_point(entry.target), "%s: entering lands on the floor" % ext_name)
	if resident != null:
		var spr = resident.get_node_or_null("Sprite")
		check(resident.dialogue_file != "" and spr != null and spr.texture != null,
			"%s is wired for interaction" % npc_name)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("VILLAGER HOMES SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	_check_home(nature, "TekemHome", "Tekem", TEKEM_HOME_INTERIOR_POS,
		["Hearth", "Bed", "Quern", "StoragePots", "Stool"])
	_check_home(nature, "EaNasirHome", "EaNasir", EANASIR_HOME_INTERIOR_POS,
		["Hearth", "Bed", "CopperIngots", "ClayTablets", "TradeChest"])

	# the merchant-quarter conversion left exactly one anonymous roundhouse
	check(nature.get_node_or_null("Roundhouse1") != null, "one anonymous dwelling remains")
	check(nature.get_node_or_null("Roundhouse2") == null, "the other two became named homes")

	_finish()
