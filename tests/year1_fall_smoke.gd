extends Node

## Year 1 Fall smoke test — chapter chain to fall, bronze-sickle harvest
## bonus, festival offering rite + blessing, drying rack, Mara's reckoning.
## Run: Godot --headless --path . res://tests/year1_fall_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR1 FALL SMOKE: PASS")
	else:
		print("YEAR1 FALL SMOKE: %d FAILURE(S)" % failures)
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

func _press_interact():
	var press = InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("YEAR1 FALL SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- chain winter -> spring -> summer -> fall ---
	for i in 3:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(DayNightCycle.season() == "fall", "twenty-one days reach fall")
	check(GameState.get_var("chapter") == "year1_fall", "fall chapter loads")
	check(not nature.has_node("Bard"), "summer cast cleaned up")
	check(nature.has_node("ElderMara") and nature.has_node("DryingRack"), "fall cast spawned")

	# --- bronze sickle harvest bonus ---
	InventoryManager.replace_all({"bronze_sickle": 1})
	var crops = get_tree().get_nodes_in_group("crop")
	var crop_a = crops[0]
	var crop_b = crops[1]
	crop_a.stage = crop_a.growth_stages
	crop_a._on_harvest(1)
	check(InventoryManager.count("emmer") == 3, "bronze sickle adds +1 yield (2 base + 1)")

	# --- festival: offering rite grants a real blessing ---
	var mara = _load_dialogue("res://dialogue/year1_fall/mara_reckoning.dialogue")
	var line = await _walk_to_responses(mara, "start")
	check(line != null and line.responses.size() == 2, "festival offer appears with grain in store")
	await _walk_text(mara, line.responses[0].next_id)
	check(InventoryManager.count("emmer") == 1, "two measures go to the fire")
	check(GameState.get_var("festival_started") == 1, "festival flag set")
	await get_tree().process_frame
	await get_tree().process_frame
	var chapter = game.get_node("Chapter")
	var rite = chapter.minigame
	check(rite != null, "offering rite spawns")
	for i in 3:
		rite.elapsed = PI / 6.0
		rite.attempt_offering()
	await get_tree().process_frame
	check(GameState.get_var("festival_done") == 1, "rite completes")
	check(GameState.get_var("harvest_blessing") == 3, "three true throws, no favor bonus at 0")
	check(GameState.get_var("nature_favor") == 3, "nature favor fed by good throws")
	check(GameState.get_var("blessing_yield") == 1, "blessing strong enough to bless the yield")

	# --- blessed + bronze harvest ---
	crop_b.stage = crop_b.growth_stages
	crop_b._on_harvest(1)
	check(InventoryManager.count("emmer") == 5, "blessed harvest pays 2 + 1 sickle + 1 blessing")

	# --- drying rack preserves before frost ---
	var rack = nature.get_node("DryingRack")
	player.global_position = rack.global_position + Vector2(0, 10)
	for i in 3:
		await get_tree().physics_frame
	_press_interact()
	for i in 3:
		await get_tree().physics_frame
	check(InventoryManager.count("emmer") == 2, "rack takes a batch of three")
	check(InventoryManager.count("dried_emmer") == 3, "keeping-grain hung to dry")

	# --- the reckoning ---
	var reckoning = await _walk_text(mara, "start")
	check("rites are kept" in reckoning, "Mara acknowledges the festival")
	check("sleep easier" in reckoning, "strong blessing branch chosen")
	check("land is thin" in reckoning, "Act 1 truth lands")
	check(GameState.get_var("year1_reckoning") == 1, "year-end flag set")

	_finish()
