extends Node

## Year 2 Winter smoke test — full-year chapter chain, stores reckoning
## from Y1 preservation, the provisioned wall-gate threshold, Old Mr.
## Brown's territory, and fen first contact.
## Run: Godot --headless --path . res://tests/year2_winter_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR2 WINTER SMOKE: PASS")
	else:
		print("YEAR2 WINTER SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _load_dialogue(path):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

## DM includes failed-condition responses flagged is_allowed=false; in-game
## the balloon hides them, so tests count what the player actually sees.
func _allowed_count(line):
	var count = 0
	for response in line.responses:
		if response.is_allowed:
			count += 1
	return count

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
		print("YEAR2 WINTER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- a full year of seasons loops back to winter ---
	for i in 4:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(DayNightCycle.season() == "winter", "twenty-eight days loop to winter")
	check(GameState.get_var("chapter") == "year2_winter", "Year 2 Winter chapter loads")
	check(not nature.has_node("DryingRack"), "fall cast cleaned up")
	check(nature.has_node("ElderMara") and nature.has_node("Bard") and nature.has_node("WallGate"), "Y2 winter cast spawned")

	# --- the gate refuses the unprovisioned ---
	InventoryManager.replace_all({})
	var gate = _load_dialogue("res://dialogue/year2_winter/wall_gate.dialogue")
	var line = await _walk_to_responses(gate, "start")
	check(line != null and _allowed_count(line) == 1, "no scouting party without keeping-grain")

	# --- stores reckoning: a provisioned village eats ---
	InventoryManager.replace_all({"dried_emmer": 4})
	var mara = _load_dialogue("res://dialogue/year2_winter/mara_stores.dialogue")
	var text = await _walk_text(mara, "start")
	check(GameState.get_var("village_favor") == 1, "full racks earn standing")
	check(GameState.get_var("lean_winter") == 0, "no lean winter with dried stores")
	check("it eats" in text, "Mara acknowledges the provisioned village")
	text = await _walk_text(mara, "start")
	check("count is the count" in text, "stores counted only once")

	# --- the threshold: provisioned scouting party crosses ---
	line = await _walk_to_responses(gate, "start")
	check(line != null and _allowed_count(line) == 2, "provisions unlock the crossing")
	text = await _walk_text(gate, line.responses[0].next_id)
	check(InventoryManager.count("dried_emmer") == 2, "crossing costs two measures")
	check(GameState.get_var("scouted_beyond") == 1, "beyond-the-pale flag set")
	check(GameState.get_var("bear_territory_known") == 1, "Old Mr. Brown's territory discovered")
	check("Old Mr. Brown" in text, "the bear is named")
	check("Houses standing on legs" in text, "the fen village sighted")

	# --- the Bard carries first contact ---
	var bard = _load_dialogue("res://dialogue/year2_winter/bard_return.dialogue")
	line = await _walk_to_responses(bard, "start")
	var intro_text = ""
	var probe = await DialogueManager.get_next_dialogue_line(bard, "start")
	for i in 6:
		if probe == null:
			break
		intro_text += probe.text + " "
		if probe.responses.size() > 0:
			break
		probe = await DialogueManager.get_next_dialogue_line(bard, probe.next_id)
	check("seen from the water" in intro_text, "bard reacts to the scouting run")
	check(line != null and _allowed_count(line) == 2, "gift option open with grain in store")
	await _walk_text(bard, line.responses[0].next_id)
	check(InventoryManager.count("dried_emmer") == 1, "gift costs one measure")
	check(GameState.get_var("fen_contact") == 1, "fen contact established")
	check(GameState.get_var("affinity_fen") == 1, "fen affinity opens hidden")

	_finish()
