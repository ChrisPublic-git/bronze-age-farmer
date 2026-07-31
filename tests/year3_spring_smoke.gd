extends Node

## Year 3 Spring smoke test — nine-season chain, hold-to-block grammar,
## parry/block/downed-respawn, the sky-iron expedition and bear fight,
## stance payouts (first tin), and the ship thread with Ulu.
## Run: Godot --headless --path . res://tests/year3_spring_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR3 SPRING SMOKE: PASS")
	else:
		print("YEAR3 SPRING SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _load_dialogue(path):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

func _allowed(line):
	var result = []
	for response in line.responses:
		if response.is_allowed:
			result.append(response)
	return result

func _walk_to_responses(resource, from_key):
	var line = await DialogueManager.get_next_dialogue_line(resource, from_key)
	for i in 8:
		if line == null or line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(resource, line.next_id)
	return line

func _walk_text(resource, from_key):
	var text = ""
	var line = await DialogueManager.get_next_dialogue_line(resource, from_key)
	for i in 10:
		if line == null:
			break
		text += line.text + " "
		if line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(resource, line.next_id)
	return text

func _ready():
	get_tree().create_timer(90.0).timeout.connect(func():
		print("YEAR3 SPRING SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var machine = player.get_node("StateMachine")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- nine seasons reach Y3 spring ---
	for i in 9:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year3_spring", "Y3 Spring chapter loads")
	check(nature.has_node("Ulu") and nature.has_node("Healer"), "navigator and troupe on the road")
	check(not nature.has_node("Bear"), "no ambient bear — he belongs to the expedition")

	# --- hold-to-block grammar, parry window, guarded hit ---
	check(ToolManager.selected_tool == DataTypes.Tools.NONE, "no tool selected")
	Input.action_press("hit")
	for i in 4:
		await get_tree().physics_frame
	check(machine.current_node_state_name == "block", "holding hit raises the guard")
	check(player.blocking and player.parry_active, "parry window opens with the guard")
	player._on_hurt(2)
	check(player.get_node("DamageComponent").current_damage == 0, "perfect parry negates the swipe")
	await get_tree().create_timer(0.3).timeout
	check(player.blocking and not player.parry_active, "window closes, guard holds")
	player._on_hurt(2)
	check(player.get_node("DamageComponent").current_damage == 1, "guarded hit soaked to 1")
	Input.action_release("hit")
	for i in 3:
		await get_tree().physics_frame
	check(machine.current_node_state_name == "idle", "releasing lowers the guard")

	# --- going down means the save point, not death ---
	await get_tree().create_timer(0.7).timeout
	SaveManager.last_save_point = Vector2(111, 133)
	player._on_hurt(2)
	await get_tree().create_timer(0.7).timeout
	player._on_hurt(2)
	check(player.global_position.distance_to(Vector2(111, 133)) < 1.0, "downed player wakes at the save point")
	check(player.get_node("DamageComponent").current_damage == 0, "hurts reset on waking")

	# --- the expedition gates on the pledge ---
	var woods = _load_dialogue("res://dialogue/year3_spring/deep_woods.dialogue")
	var text = await _walk_text(woods, "start")
	check("only trespass" in text, "no crossing without the sworn purpose")
	GameState.set_var("sky_iron_pledged", 1)
	var line = await _walk_to_responses(woods, "start")
	check(line != null and _allowed(line).size() == 2, "the sled is ready")
	text = await _walk_text(woods, _allowed(line)[0].next_id)
	check("He knows you are here" in text, "the wood's owner is present")
	await get_tree().process_frame
	await get_tree().process_frame
	check(nature.has_node("Bear") and nature.has_node("SkyStone"), "clearing spawns bear and stone")

	# --- the stone refuses while he circles ---
	var stone = _load_dialogue("res://dialogue/year3_spring/skystone.dialogue")
	text = await _walk_text(stone, "start")
	check("has not yielded" in text, "stone locked behind the bear")

	# --- drive off Old Mr. Brown ---
	var bear = nature.get_node("Bear")
	check(bear.get_node("SwipeHit/SwipeShape").disabled, "swipe sleeps between lunges")
	var axe = HitComponent.new()
	axe.current_tool = DataTypes.Tools.AXE
	axe.hit_damage = 1
	for i in 3:
		bear.get_node("HurtComponent")._on_area_entered(axe)
	axe.free()
	await get_tree().process_frame
	check(not nature.has_node("Bear"), "three true strikes drive him off")
	check(GameState.get_var("bear_driven") == 1, "driven, not killed — the wood keeps its owner")

	# --- take the sky-iron ---
	line = await _walk_to_responses(stone, "start")
	check(line != null and _allowed(line).size() == 2, "the stone can be worked now")
	text = await _walk_text(stone, _allowed(line)[0].next_id)
	check(InventoryManager.count("sky_iron") == 1, "sky-iron on the sled")
	check(GameState.get_var("sky_iron_taken") == 1, "the sword arc has its metal")
	check(GameState.get_var("nature_favor") == -1, "the wood keeps its opinion")

	# --- stance payouts ---
	GameState.set_var("relocation_stance", 2)
	GameState.set_var("ally_focus", 2)
	var mara = _load_dialogue("res://dialogue/year3_spring/mara_spring3.dialogue")
	text = await _walk_text(mara, "start")
	check(GameState.get_var("lake_pact") == 1, "lake pact sworn")
	check(InventoryManager.count("tin_ore") == 1, "the first tin reaches the valley")
	check("Tin, chieftain" in text, "Mara delivers it")
	text = await _walk_text(mara, "start")
	check("season is spent" in text, "spring resolves once")
	GameState.set_var("spring3_done", 0)
	GameState.set_var("relocation_stance", 1)
	GameState.set_var("caravan_load", 3)
	text = await _walk_text(mara, "start")
	check(GameState.get_var("scout_site_found") == 1, "new ground found")
	check("every door on the river" in text, "gift-load doctrine pays out")

	# --- the ship thread ---
	var troupe = _load_dialogue("res://dialogue/year3_spring/troupe_ship.dialogue")
	text = await _walk_text(troupe, "start")
	check(GameState.get_var("ship_thread") == 1, "ship thread opens")
	check("glass beads" in text, "the Uluburun cargo is described")

	GameState.set_var("kingdom_rumor", 1)
	var ulu = _load_dialogue("res://dialogue/year3_spring/ulu_navigator.dialogue")
	var intro = ""
	line = await DialogueManager.get_next_dialogue_line(ulu, "start")
	for i in 8:
		if line == null:
			break
		intro += line.text + " "
		if line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(ulu, line.next_id)
	check("forty oars" in intro, "Ulu introduces her ship")
	check("not yet bought" in intro, "she knows the kingdom's counting")
	check(line != null and _allowed(line).size() == 2, "the pledge is offered")
	text = await _walk_text(ulu, _allowed(line)[0].next_id)
	check(GameState.get_var("ship_pledged") == 1, "midsummer refloat pledged")
	check(GameState.get_var("affinity_ulu") == 1, "alliance with the navigator begins")
	check("ALL the rope" in text, "she means it")
	text = await _walk_text(ulu, "start")
	check("High tide, midsummer" in text, "pledge settles into done-state")

	_finish()
