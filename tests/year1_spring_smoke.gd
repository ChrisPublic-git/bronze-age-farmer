extends Node

## Year 1 Spring smoke test — season-driven chapter swap, seed grant,
## sowing, the false-collectors fraud, and the real taxman reveal.
## Run: Godot --headless --path . res://tests/year1_spring_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR1 SPRING SMOKE: PASS")
	else:
		print("YEAR1 SPRING SMOKE: %d FAILURE(S)" % failures)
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
		print("YEAR1 SPRING SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- season change swaps the chapter and its cast ---
	check(GameState.get_var("chapter") == "year1_winter", "starts in Y1 Winter")
	DayNightCycle.advance_minutes(1440 * 7)
	await get_tree().process_frame
	check(GameState.get_var("chapter") == "year1_spring", "spring swaps to the Y1 Spring chapter")
	check(not nature.has_node("SmithNPC"), "winter cast cleaned up")
	check(nature.has_node("ElderMara") and nature.has_node("FalseCollector"), "spring cast spawned")

	# --- Mara: Seven Sisters + seed grant ---
	var mara = _load_dialogue("res://dialogue/year1_spring/mara_thaw.dialogue")
	var line = await _walk_to_responses(mara, "start")
	check(line != null and line.responses.size() == 2, "Mara offers the Sisters exchange")
	var after = await _walk_text(mara, line.responses[0].next_id)
	check(InventoryManager.count("emmer_seed") == 6, "seed grain granted")
	check(GameState.get_var("seeds_given") == 1, "seeds_given flag set")
	check(GameState.get_var("village_favor") == 1, "knowing the rule earns standing")
	check("river road" in after, "tribute warning repeated at thaw")

	# --- first sowing ---
	var tilled = game.get_node("TilledDirt")
	player.global_position = tilled.map_to_local(Vector2i(9, 4))
	var crops_before = get_tree().get_nodes_in_group("crop").size()
	for i in 2:
		await get_tree().physics_frame
	_press_interact()
	for i in 3:
		await get_tree().physics_frame
	check(get_tree().get_nodes_in_group("crop").size() == crops_before + 1, "interact on tilled soil plants a crop")
	check(InventoryManager.count("emmer_seed") == 5, "sowing consumes one seed")
	_press_interact()
	for i in 3:
		await get_tree().physics_frame
	check(InventoryManager.count("emmer_seed") == 5, "occupied cell refuses a second seed")

	# --- the false collectors ---
	InventoryManager.add_item("emmer", 4)
	var mummers = _load_dialogue("res://dialogue/year1_spring/false_collectors.dialogue")
	line = await _walk_to_responses(mummers, "start")
	check(line != null and line.responses.size() == 3, "pay option present with 4 measures in store")
	after = await _walk_text(mummers, line.responses[0].next_id)
	check(InventoryManager.count("emmer") == 0, "the mummers take the grain")
	check(GameState.get_var("false_tribute_paid") == 1, "fraud payment flagged")
	check("receipt" in after.to_lower(), "the tell is in the text")

	# --- the real taxman arrives and the fraud lands ---
	await get_tree().create_timer(4.0).timeout
	check(nature.has_node("Taxman"), "real collector arrives after the mummers")
	var taxman = _load_dialogue("res://dialogue/year1_spring/real_collectors.dialogue")
	line = await _walk_to_responses(taxman, "start")
	check(line != null and line.responses.size() == 1, "paid path offers the confession")
	after = await _walk_text(taxman, line.responses[0].next_id)
	check(GameState.get_var("fraud_revealed") == 1, "fraud revealed")
	check(GameState.get_var("village_favor") == 0, "being duped costs standing")
	check("mummers" in after, "the circus troupe is named")
	after = await _walk_text(taxman, "start")
	check("ledger is amended" in after, "taxman settles into done-state")

	_finish()
