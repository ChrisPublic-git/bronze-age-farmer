extends Node

## Year 1 Summer smoke test — chapter swap chain, summer wilt rule,
## bellows minigame (failure and success paths), bard's reactive verse.
## Run: Godot --headless --path . res://tests/year1_summer_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR1 SUMMER SMOKE: PASS")
	else:
		print("YEAR1 SUMMER SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _load_dialogue(path):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

func _walk_to_responses(resource, from_key):
	var line = await DialogueManager.get_next_dialogue_line(resource, from_key)
	for i in 6:
		if line == null or line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(resource, line.next_id)
	return line

func _walk_text(resource, from_key):
	var text = ""
	var line = await DialogueManager.get_next_dialogue_line(resource, from_key)
	for i in 8:
		if line == null:
			break
		text += line.text + " "
		if line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(resource, line.next_id)
	return text

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("YEAR1 SUMMER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- winter -> spring -> summer chapter chain ---
	DayNightCycle.advance_minutes(1440 * 7)
	await get_tree().process_frame
	DayNightCycle.advance_minutes(1440 * 7)
	await get_tree().process_frame
	check(DayNightCycle.season() == "summer", "fourteen days reach high summer")
	check(GameState.get_var("chapter") == "year1_summer", "summer chapter loads")
	check(not nature.has_node("FalseCollector"), "spring cast cleaned up")
	check(nature.has_node("SmithNPC") and nature.has_node("Bard"), "summer cast spawned")

	# --- summer wilt: dry days cost a stage ---
	var crop = null
	for node in get_tree().get_nodes_in_group("crop"):
		crop = node
		break
	crop.stage = 0
	crop._on_watered(1)
	DayNightCycle.advance_minutes(1440)
	check(crop.stage == 1, "watered summer day still grows")
	crop._on_watered(1)
	DayNightCycle.advance_minutes(1440)
	check(crop.stage == 2, "second watered day grows again")
	DayNightCycle.advance_minutes(1440)
	check(crop.stage == 1, "a dry summer day withers one stage")

	# --- bellows: smith gate, then failure, then success ---
	GameState.set_var("smith_quest_done", 1)
	var smith = _load_dialogue("res://dialogue/year1_summer/smith_forge.dialogue")
	var line = await _walk_to_responses(smith, "start")
	check(line != null and line.responses.size() == 2, "smith offers the bellows")
	await _walk_text(smith, line.responses[0].next_id)
	check(GameState.get_var("bellows_started") == 1, "bellows flag set by dialogue")
	await get_tree().process_frame
	await get_tree().process_frame
	var chapter = game.get_node("Chapter")
	var minigame = chapter.minigame
	check(minigame != null, "minigame overlay spawns from the flag")

	# failure: let the fire starve
	minigame.decay = 5.0
	await get_tree().create_timer(0.6).timeout
	check(GameState.get_var("forge_lit") == 0, "starved fire does not light the forge")
	check(InventoryManager.count("bronze_sickle") == 0, "no bronze from a dead fire")
	check(GameState.get_var("bellows_started") == 0, "failure resets for retry")

	# success: pump through to the pour
	GameState.set_var("affinity_smith", 0)
	GameState.set_var("bellows_started", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	minigame = chapter.minigame
	check(minigame != null, "retry spawns a fresh minigame")
	minigame.duration = 0.5
	for i in 6:
		minigame.pump()
		await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout
	check(GameState.get_var("forge_lit") == 1, "sustained fire lights the forge")
	check(InventoryManager.count("bronze_sickle") == 1, "first bronze sickle cast")
	check(GameState.get_var("affinity_smith") == 1, "smith affinity rises on success")
	var done_text = await _walk_text(smith, "start")
	check("roar" in done_text, "smith celebrates the lit forge")

	# --- bard: verse reacts to world state ---
	var bard = _load_dialogue("res://dialogue/year1_summer/bard_road.dialogue")
	var verse = await _walk_text(bard, "start")
	check("fen-folk" in verse, "bard seeds the fen village")
	check(GameState.get_var("fen_rumor") == 1, "fen rumor flagged")
	GameState.set_var("fraud_revealed", 1)
	verse = await _walk_text(bard, "start")
	check("taxmen came twice" in verse, "bard's verse absorbs the fraud story")

	# --- mara telegraphs the wilt rule ---
	var mara_text = await _walk_text(_load_dialogue("res://dialogue/year1_summer/mara_heat.dialogue"), "start")
	check("water them" in mara_text, "Mara telegraphs the heat rule")

	_finish()
