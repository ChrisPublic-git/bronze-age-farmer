extends Node

## Year 3 Winter smoke test — eight-season chain, meteor auto-scene, both
## council branches (caravan load / ally focus), the sky-iron pledge, and
## the Bard's kingdom counting.
## Run: Godot --headless --path . res://tests/year3_winter_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR3 WINTER SMOKE: PASS")
	else:
		print("YEAR3 WINTER SMOKE: %d FAILURE(S)" % failures)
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
		print("YEAR3 WINTER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- eight seasons reach Y3 winter ---
	for i in 8:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year3_winter", "Y3 Winter chapter loads")
	check(not nature.has_node("LakeEnvoy"), "fall cast moved on")
	check(nature.has_node("ElderMara") and nature.has_node("SmithNPC") and nature.has_node("Bard"), "Y3 winter cast spawned")

	# --- the meteor scene auto-plays ---
	await get_tree().create_timer(1.6).timeout
	var balloon = get_tree().get_first_node_in_group("dialogue_balloon")
	check(balloon != null, "the sky-fall scene plays itself")
	if balloon:
		balloon.free()
	var meteor = _load_dialogue("res://dialogue/year3_winter/meteor_fall.dialogue")
	var line = await DialogueManager.get_next_dialogue_line(meteor, "start")
	for i in 8:
		if line == null:
			break
		line = await DialogueManager.get_next_dialogue_line(meteor, line.next_id)
	check(GameState.get_var("meteor_fallen") == 1, "the sky-stone is down")

	# --- council: the caravan branch ---
	GameState.set_var("relocation_stance", 1)
	var council = _load_dialogue("res://dialogue/year3_winter/mara_council.dialogue")
	line = await _walk_to_responses(council, "start")
	check(line != null and _allowed(line).size() == 3, "three caravan doctrines offered")
	var text = await _walk_text(council, _allowed(line)[0].next_id)
	check(GameState.get_var("caravan_load") == 1, "seed-and-tools doctrine recorded")
	check(GameState.get_var("year3_council_done") == 1, "council concluded")
	text = await _walk_text(council, "start")
	check("council has spoken" in text, "council sits once")

	# --- council: the stay-and-ally branch ---
	GameState.set_var("year3_council_done", 0)
	GameState.set_var("relocation_stance", 2)
	line = await _walk_to_responses(council, "start")
	check(line != null and _allowed(line).size() == 2, "two first-envoy choices for stayers")
	text = await _walk_text(council, _allowed(line)[1].next_id)
	check(GameState.get_var("ally_focus") == 2, "lake-first focus recorded")

	# --- the sky-iron pledge ---
	GameState.set_var("affinity_smith", 0)
	var smith = _load_dialogue("res://dialogue/year3_winter/smith_skyiron.dialogue")
	line = await _walk_to_responses(smith, "start")
	check(line != null and _allowed(line).size() == 2, "the smith offers the expedition")
	text = await _walk_text(smith, _allowed(line)[0].next_id)
	check(GameState.get_var("sky_iron_pledged") == 1, "spring expedition pledged")
	check(GameState.get_var("affinity_smith") == 1, "the smith believes again")
	check("Bears do not sell" in text, "the wood's owner is respected")
	text = await _walk_text(smith, "start")
	check("waits better" in text, "pledge settles into done-state")

	# --- the kingdom counts ---
	GameState.set_var("fen_contact", 1)
	GameState.set_var("lake_contact", 1)
	var bard = _load_dialogue("res://dialogue/year3_winter/bard_kingdom.dialogue")
	text = await _walk_text(bard, "start")
	check(GameState.get_var("kingdom_rumor") == 1, "kingdom rumor lands")
	check("By NAME" in text, "three villages named")
	check("clean boots" in text and "without haggling" in text, "the count reaches both allies")
	check("shining city" in text, "the distant city enters the story")

	_finish()
