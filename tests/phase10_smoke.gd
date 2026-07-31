extends Node

## Phase 10 smoke test — ranged combat & hunting: projectile flight + wind
## drift + range expiry, the hunt chain (ranged hit -> damage -> meat drop),
## draw-power scaling, noise alert / flee, and ranged tool cycling.
## Run: Godot --headless --path <abs> res://tests/phase10_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE10 SMOKE: PASS")
	else:
		print("PHASE10 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _mock_hit(tool, dmg):
	var hit = HitComponent.new()
	hit.current_tool = tool
	hit.hit_damage = dmg
	return hit

func _ready():
	get_tree().create_timer(40.0).timeout.connect(func():
		print("PHASE10 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- hunt game spawned, sling granted ---
	check(get_tree().get_nodes_in_group("huntable").size() >= 3, "game roams the world")
	check(InventoryManager.count("sling") >= 1, "the slice hands the player a sling")

	# controlled test animals (the spawner is randomized, so we place our own)
	var test_hares = []
	for p in [Vector2(500, 300), Vector2(520, 300), Vector2(540, 300)]:
		var h = Wildlife.make_animal("hare", p)
		nature.add_child(h)
		test_hares.append(h)
	await get_tree().physics_frame

	# --- huntable accepts any ranged weapon (extra_tools) ---
	var hare = test_hares[0]
	var hurt = hare.get_node("HurtComponent")
	check(hare.get_node("DamageComponent").current_damage == 0, "hare starts unhurt")
	var stone = _mock_hit(DataTypes.Tools.SLING, 1)
	hurt._on_area_entered(stone)
	await get_tree().physics_frame
	check(not is_instance_valid(hare) or hare.is_queued_for_deletion(), "a sling stone drops the hare")
	await get_tree().process_frame
	check(InventoryManager.count("raw_meat") == 0, "meat waits on the ground, not auto-collected")
	var meat_on_ground = 0
	for n in nature.get_children():
		if n.name.begins_with("@") or n is Node2D:
			if n.has_node("CollectibleComponent") and n.get_node("CollectibleComponent").collectible_name == "raw_meat":
				meat_on_ground += 1
	check(meat_on_ground >= 1, "the kill leaves meat to collect")
	stone.free()

	# --- a bow also takes game (extra_tools membership) ---
	var hare2 = test_hares[1]
	var got = []
	hare2.get_node("HurtComponent").hurt.connect(func(d): got.append(d))
	hare2.get_node("HurtComponent")._on_area_entered(_mock_hit(DataTypes.Tools.BOW, 2))
	check(got == [2], "the bow wounds game too")
	# ...but the axe (wood tool) does not
	got.clear()
	var hare3 = test_hares[2]
	hare3.get_node("HurtComponent").hurt.connect(func(d): got.append(d))
	hare3.get_node("HurtComponent")._on_area_entered(_mock_hit(DataTypes.Tools.AXE, 3))
	check(got.is_empty(), "the wood-axe does not hunt")

	# --- projectile flies, drifts with wind, and expires at range ---
	GameState.wind = Vector2(40, 0)
	var proj = load("res://scenes/combat/projectile.tscn").instantiate()
	proj.setup(Vector2.DOWN, 200.0, 60.0, 1, DataTypes.Tools.SLING, GameState.wind)
	proj.global_position = Vector2(500, 100)
	nature.add_child(proj)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_instance_valid(proj), "projectile alive mid-flight")
	check(proj.global_position.y > 100.0, "projectile travels along its heading")
	check(proj.global_position.x > 500.0, "wind drifts the shot sideways")
	for i in 40:
		if not is_instance_valid(proj):
			break
		await get_tree().physics_frame
	check(not is_instance_valid(proj), "projectile despawns when its range runs out")
	GameState.wind = Vector2.ZERO

	# --- loosing makes noise: nearby game bolts ---
	var hare4 = get_tree().get_nodes_in_group("huntable")[0]
	hare4.mode = hare4.Mode.GRAZE
	player.global_position = hare4.global_position + Vector2(20, 0)
	ToolManager.select_tool(DataTypes.Tools.SLING)
	player.player_direction = Vector2.RIGHT
	player.loose_projectile(1.0)
	await get_tree().physics_frame
	check(hare4.mode == hare4.Mode.FLEE, "the shot's noise startles nearby game")
	var spawned := 0
	for n in nature.get_children():
		if n.name.begins_with("Projectile"):
			spawned += 1
	check(spawned >= 1, "a missile is loosed into the world")

	# --- draw power scales the missile's speed/range ---
	player.player_direction = Vector2.DOWN
	var weak = _snapshot_missile(nature, player, 0.15)
	var strong = _snapshot_missile(nature, player, 1.0)
	check(strong["speed"] > weak["speed"] and strong["range"] > weak["range"], "a fuller draw flies faster and farther")

	# --- ranged tools join the tool cycle once owned ---
	ToolManager.select_tool(DataTypes.Tools.NONE)
	InventoryManager.replace_all({"sling": 1, "bow": 1})
	var seen = {}
	for i in 8:
		ToolManager.cycle_tool()
		seen[ToolManager.selected_tool] = true
	check(seen.has(DataTypes.Tools.SLING) and seen.has(DataTypes.Tools.BOW), "owned ranged weapons enter the hand cycle")
	check(not seen.has(DataTypes.Tools.ATLATL), "an unowned weapon stays out of the cycle")

	_finish()

## Loose one missile and read its stats off the newly-added projectile
## (identified by diffing children, robust to leftover missiles in flight).
func _snapshot_missile(nature, player, power):
	ToolManager.select_tool(DataTypes.Tools.SLING)
	var before = {}
	for n in nature.get_children():
		before[n] = true
	player.loose_projectile(power)
	var fresh = null
	for n in nature.get_children():
		if not before.has(n) and n.has_method("setup"):
			fresh = n
	var out = {"speed": fresh.speed, "range": fresh.range_left}
	fresh.queue_free()
	return out
