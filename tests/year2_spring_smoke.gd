extends Node

## Year 2 Spring smoke test — chapter chain through five seasons, the fen
## journey and first copper trade, Ea-Nasir's debut, the mummers' healer
## disguise, and Mara's second seed grant.
## Run: Godot --headless --path . res://tests/year2_spring_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR2 SPRING SMOKE: PASS")
	else:
		print("YEAR2 SPRING SMOKE: %d FAILURE(S)" % failures)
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
		print("YEAR2 SPRING SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- five seasons: winter -> ... -> Y2 spring ---
	for i in 5:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year2_spring", "Y2 Spring chapter loads")
	check(not nature.has_node("Bard"), "Y2 winter cast cleaned up")
	check(nature.has_node("EaNasir") and nature.has_node("Healer"), "dealer and healers on the road")

	# --- fen journey: unsung arrival is refused ---
	var journey = _load_dialogue("res://dialogue/year2_spring/fen_journey.dialogue")
	var text = await _walk_text(journey, "start")
	check("arriving unsung" in text, "no fen visit without contact")

	# --- the first copper trade ---
	GameState.set_var("fen_contact", 1)
	InventoryManager.replace_all({"dried_emmer": 4, "emmer": 3})
	var line = await _walk_to_responses(journey, "start")
	check(line != null and _allowed(line).size() == 2, "grain trade open with full racks")
	text = await _walk_text(journey, _allowed(line)[0].next_id)
	check(InventoryManager.count("dried_emmer") == 1, "trade costs three measures")
	check(InventoryManager.count("copper_ore") == 2, "honest copper acquired")
	check(GameState.get_var("visited_fen") == 1, "fen visited")
	check(GameState.get_var("affinity_fen") == 1, "fen affinity grows hidden")
	check("Ea-Nasir" in text, "Senna warns about the dealer")

	# --- Ea-Nasir: ambitious copper ---
	var dealer = _load_dialogue("res://dialogue/year2_spring/ea_nasir.dialogue")
	line = await _walk_to_responses(dealer, "start")
	var intro = ""
	var probe = await DialogueManager.get_next_dialogue_line(dealer, "start")
	for i in 6:
		if probe == null:
			break
		intro += probe.text + " "
		if probe.responses.size() > 0:
			break
		probe = await DialogueManager.get_next_dialogue_line(dealer, probe.next_id)
	check("fen woman" in intro, "Ea-Nasir answers Senna's slander")
	check(line != null and _allowed(line).size() == 2, "purchase open with grain")
	text = await _walk_text(dealer, _allowed(line)[0].next_id)
	check(InventoryManager.count("emmer") == 1, "two measures spent")
	check(InventoryManager.count("ea_nasir_copper") == 2, "copper with CHARACTER acquired")
	check(GameState.get_var("bought_ea_nasir") == 1, "purchase flagged for the smelt payoff")
	text = await _walk_text(dealer, "start")
	check("FINAL" in text, "all sales are final")

	# --- the mummers: recognition needs the fraud memory ---
	var healers = _load_dialogue("res://dialogue/year2_spring/mummers.dialogue")
	line = await _walk_to_responses(healers, "start")
	check(line != null and _allowed(line).size() == 1, "no recognition without the fraud memory")
	GameState.set_var("fraud_revealed", 1)
	line = await _walk_to_responses(healers, "start")
	check(line != null and _allowed(line).size() == 2, "fraud survivors may call them out")
	text = await _walk_text(healers, _allowed(line)[0].next_id)
	check(GameState.get_var("mummers_reencountered") == 1, "re-encounter flagged")
	check(GameState.get_var("affinity_troupe") == 1, "troupe warms to a good sport")
	check("paid BEAUTIFULLY" in text, "the troupe owns the con")
	check("funeral" in text, "heist skills seeded for Act 3")

	# --- Mara: second sowing ---
	var mara = _load_dialogue("res://dialogue/year2_spring/mara_sowing2.dialogue")
	text = await _walk_text(mara, "start")
	check(InventoryManager.count("emmer_seed") == 4, "second seed grant")
	check(GameState.get_var("seeds_given_y2") == 1, "grant flagged once")
	check("hope is a crop" in text, "Mara reacts to the fen visit")
	text = await _walk_text(mara, "start")
	check("wasted daylight" in text, "no double grants")

	_finish()
