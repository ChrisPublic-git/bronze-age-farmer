extends Node

## Year 2 Fall smoke test — seven-season chain, festival flag reset between
## years, second offering rite, the lake envoy's tin terms, and Mara's
## relocation reckoning.
## Run: Godot --headless --path . res://tests/year2_fall_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR2 FALL SMOKE: PASS")
	else:
		print("YEAR2 FALL SMOKE: %d FAILURE(S)" % failures)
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
		print("YEAR2 FALL SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- six seasons, then simulate a spent Y1 blessing before fall ---
	for i in 6:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	GameState.set_var("festival_done", 1)
	GameState.set_var("blessing_yield", 1)
	GameState.set_var("harvest_blessing", 3)
	DayNightCycle.advance_minutes(1440 * 7)
	await get_tree().process_frame
	check(GameState.get_var("chapter") == "year2_fall", "Y2 Fall chapter loads")
	check(GameState.get_var("festival_done") == 0, "each fall's rite starts cold")
	check(GameState.get_var("blessing_yield") == 0, "last year's blessing is spent")
	check(not nature.has_node("SmithNPC"), "summer cast moved on")
	check(nature.has_node("ElderMara") and nature.has_node("DryingRack") and nature.has_node("LakeEnvoy"), "fall cast spawned")

	# --- second festival ---
	InventoryManager.replace_all({"emmer": 3, "bronze_ingot": 1})
	GameState.set_var("tin_rumor", 1)
	var mara = _load_dialogue("res://dialogue/year2_fall/mara_reckoning2.dialogue")
	var line = await _walk_to_responses(mara, "start")
	check(line != null and _allowed(line).size() == 2, "festival offer with grain in store")
	var text = await _walk_text(mara, _allowed(line)[0].next_id)
	check(InventoryManager.count("emmer") == 1, "two measures to the fire")
	await get_tree().process_frame
	await get_tree().process_frame
	var chapter = game.get_node("Chapter")
	var rite = chapter.minigame
	check(rite != null, "second offering rite spawns")
	for i in 3:
		rite.elapsed = PI / 6.0
		rite.attempt_offering()
	await get_tree().process_frame
	check(GameState.get_var("festival_done") == 1, "rite completes")
	check(GameState.get_var("harvest_blessing") >= 3, "true throws bless the second year")

	# --- the reckoning and the relocation stance ---
	line = await _walk_to_responses(mara, "start")
	check(line != null and _allowed(line).size() == 2, "the relocation question is asked")
	text = await _walk_text(mara, _allowed(line)[0].next_id)
	check(GameState.get_var("relocation_stance") == 1, "scouting stance recorded")
	check(GameState.get_var("year2_reckoning") == 1, "second reckoning flagged")
	check("they will howl" in text, "Mara backs the plain answer")

	# --- the lake envoy (single walk: the first visit consumes itself,
	# since lake_contact is set mid-dialogue before the responses) ---
	var envoy = _load_dialogue("res://dialogue/year2_fall/lake_envoy.dialogue")
	var intro = ""
	line = await DialogueManager.get_next_dialogue_line(envoy, "start")
	for i in 8:
		if line == null:
			break
		intro += line.text + " "
		if line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(envoy, line.next_id)
	check(GameState.get_var("lake_contact") == 1, "lake contact opened")
	check("Still crossing" in intro, "the pass danger is told")
	check("passes have tolls" in intro, "tin economics answered the rumor")
	check(line != null and _allowed(line).size() == 2, "ingot proof available")
	text = await _walk_text(envoy, _allowed(line)[0].next_id)
	check(GameState.get_var("affinity_lake") == 1, "lake respect earned")
	check(GameState.get_var("tin_promise") == 1, "tin terms secured for first thaw")
	check("bronze-chief" in text, "the ingot lands")
	text = await _walk_text(envoy, "start")
	check("terms stand" in text, "envoy settles into done-state")

	_finish()
