extends Node

## Year 2 Summer smoke test — six-season chain, the smelt payoff (honest
## copper -> bronze ingot; Ea-Nasir's ingots -> slag + forge scare +
## complaint tablet), tin rumor pointing at the lake village, Mara's
## reactions.
## Run: Godot --headless --path . res://tests/year2_summer_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR2 SUMMER SMOKE: PASS")
	else:
		print("YEAR2 SUMMER SMOKE: %d FAILURE(S)" % failures)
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
	get_tree().create_timer(60.0).timeout.connect(func():
		print("YEAR2 SUMMER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- six seasons reach Y2 summer ---
	for i in 6:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year2_summer", "Y2 Summer chapter loads")
	check(not nature.has_node("EaNasir") and not nature.has_node("Healer"), "spring cast moved on")
	check(nature.has_node("SmithNPC") and nature.has_node("ElderMara"), "summer cast spawned")

	# --- cold forge refuses the smelt ---
	var smelt = _load_dialogue("res://dialogue/year2_summer/smith_smelt.dialogue")
	var text = await _walk_text(smelt, "start")
	check("forge sleeps" in text, "no smelting on a cold forge")

	# --- the honest pour ---
	GameState.set_var("forge_lit", 1)
	GameState.set_var("affinity_smith", 0)
	InventoryManager.replace_all({"copper_ore": 2, "ea_nasir_copper": 2})
	var line = await _walk_to_responses(smelt, "start")
	check(line != null and _allowed(line).size() == 3, "both smelts and refusal offered with both ores")
	text = await _walk_text(smelt, _allowed(line)[0].next_id)
	check(InventoryManager.count("copper_ore") == 0, "fen copper consumed")
	check(InventoryManager.count("bronze_ingot") == 1, "first bronze ingot poured")
	check(GameState.get_var("smelted_honest") == 1, "honest smelt flagged")
	check(GameState.get_var("affinity_smith") == 1, "smith warms to good ore")
	check(GameState.get_var("tin_rumor") == 1, "tin scarcity raised")
	check("lake village" in text, "the mountain-pass village is named")

	# --- the slag, the scare, the tablet ---
	var favor_before = GameState.get_var("village_favor")
	line = await _walk_to_responses(smelt, "start")
	check(line != null and _allowed(line).size() == 2, "only the bad ore and refusal remain")
	text = await _walk_text(smelt, _allowed(line)[0].next_id)
	check(InventoryManager.count("ea_nasir_copper") == 0, "bad ingots consumed")
	check(InventoryManager.count("slag") == 1, "river mud wearing a copper hat")
	check(GameState.get_var("forge_scare") == 1, "forge-fire scare triggered")
	check(GameState.get_var("village_favor") == favor_before - 1, "the village saw the smoke")
	check("EA-NASIR SELLS BAD COPPER" in text, "the complaint tablet is carved")

	# --- Mara reacts to both outcomes ---
	text = await _walk_text(_load_dialogue("res://dialogue/year2_summer/mara_heat2.dialogue"), "start")
	check("Water the rows" in text, "heat pressure maintained")
	check("smelled the forge smoke" in text, "Mara scolds the scare")
	check("Bronze in the valley" in text, "Mara honors the ingot")

	_finish()
