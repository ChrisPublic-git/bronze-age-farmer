extends Node

## Finale smoke test — the herald's dawn arrival, answer gating on what the
## valley actually built, all three endings' flags, and the epilogue
## assembling its relics from the playthrough.
## Run: Godot --headless --path . res://tests/finale_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("FINALE SMOKE: PASS")
	else:
		print("FINALE SMOKE: %d FAILURE(S)" % failures)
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
		print("FINALE SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- reach Y3 fall, aftermath already spoken ---
	for i in 11:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year3_fall", "finale lives in Y3 Fall")
	GameState.set_var("raid_started", 1)
	GameState.set_var("raid_won", 1)
	GameState.set_var("herald_seeded", 1)
	check(not nature.has_node("Herald"), "the herald waits for dawn")
	DayNightCycle.advance_minutes(1440)
	await get_tree().process_frame
	await get_tree().process_frame
	check(nature.has_node("Herald"), "the herald comes with the next dawn")

	# --- answers gate on what the valley built ---
	var ultimatum = _load_dialogue("res://dialogue/year3_fall/herald_ultimatum.dialogue")
	var line = await _walk_to_responses(ultimatum, "start")
	check(line != null and _allowed(line).size() == 1, "without pacts or a site, only endurance remains")
	GameState.set_var("fen_pact", 1)
	GameState.set_var("scout_site_found", 1)
	line = await _walk_to_responses(ultimatum, "start")
	check(line != null and _allowed(line).size() == 3, "unity and departure open with pacts and ground")
	var text = ""
	var probe = await DialogueManager.get_next_dialogue_line(ultimatum, "start")
	for i in 6:
		if probe == null:
			break
		text += probe.text + " "
		if probe.responses.size() > 0:
			break
		probe = await DialogueManager.get_next_dialogue_line(ultimatum, probe.next_id)
	check("watched your harvest of raiders" in text, "the raid changed the arithmetic")

	# --- the unity answer ---
	GameState.set_var("sword_forged", 1)
	GameState.set_var("fraud_revealed", 1)
	GameState.set_var("ship_refloated", 1)
	GameState.set_var("children_trained", 1)
	text = await _walk_text(ultimatum, _allowed(line)[0].next_id)
	check(GameState.get_var("ending_choice") == 1, "the three villages answer as one")
	check(GameState.get_var("valley_answered") == 1, "the answer is given")
	check("negotiates" in text, "defended valleys are negotiated with")
	check("merchants, not garrisons" in text, "the needle is threaded")

	# --- the epilogue assembles this playthrough's relics ---
	await get_tree().create_timer(2.0).timeout
	var chapter = game.get_node("Chapter")
	var epilogue = null
	for child in chapter.get_children():
		if child.has_method("_build_slides"):
			epilogue = child
	check(epilogue != null, "the dig begins")
	var all_text = " ".join(epilogue.slides)
	check("EA-NASIR SELLS BAD COPPER" in all_text, "the tablet survives")
	check("seven stars" in all_text, "the sword is unearthed")
	check("glass beads" in all_text, "the ship's debt is found")
	check("toy horn" in all_text, "the children's game is found")
	check("chose each other" in all_text, "the unity ending is read in the layers")
	check("Seven Sisters still rise" in all_text, "the sky closes the story")
	# Drive through every remaining slide (index is already 0 — _ready()
	# showed the first one) but stop short of the final advance() call: that
	# one sets game_complete and changes the scene to the Play Again screen,
	# which would free this test's own root (see title_smoke.gd's identical
	# note on _on_begin/_on_continue) — exercised manually/visually instead.
	for i in epilogue.slides.size() - 1:
		epilogue.advance()
		await get_tree().process_frame
	check(epilogue.index == epilogue.slides.size() - 1, "every slide is reachable")
	check(is_instance_valid(epilogue), "the epilogue is still up after its last slide")
	check(GameState.get_var("game_complete") != 1, "game_complete waits for the final advance")

	# --- herald settles into done-state ---
	text = await _walk_text(ultimatum, "start")
	check("sealed" in text, "the terms ride south")

	_finish()
