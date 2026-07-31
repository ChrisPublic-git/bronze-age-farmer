extends Node

## Phase 7 smoke test — audio buses, inventory, crop growth gating,
## Resource save/load roundtrip, Dialogue Manager hidden-state branching.
## Run: Godot --headless --path . res://tests/phase7_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE7 SMOKE: PASS")
	else:
		print("PHASE7 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(40.0).timeout.connect(func():
		print("PHASE7 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- audio buses ---
	check(AudioServer.get_bus_index("Music") != -1, "Music bus exists")
	check(AudioServer.get_bus_index("SFX") != -1, "SFX bus exists")

	# --- inventory ---
	InventoryManager.replace_all({})
	InventoryManager.add_item("timber", 2)
	InventoryManager.add_item("timber", 3)
	check(InventoryManager.count("timber") == 5, "inventory accumulates quantities")
	check(InventoryManager.remove_item("timber", 4), "removal succeeds with stock")
	check(not InventoryManager.remove_item("timber", 4), "removal fails without stock")
	check(InventoryManager.count("timber") == 1, "count correct after removal")
	await get_tree().process_frame
	check(game.get_node("InventoryPanel/Board").visible, "token board visible with items")

	# --- crop growth gated on watering ---
	var crop = nature.get_node("Emmer1")
	check(crop.stage == 0, "crop starts at stage 0")
	DayNightCycle.advance_minutes(1440)
	check(crop.stage == 0, "unwatered crop does not grow")
	crop._on_watered(1)
	check(crop.watered_today, "watering registers")
	DayNightCycle.advance_minutes(1440)
	check(crop.stage == 1, "watered crop advances one stage per day")

	# --- save / load roundtrip ---
	InventoryManager.replace_all({"timber": 5})
	GameState.set_var("village_favor", 3)
	var saved_day = DayNightCycle.day
	player.global_position = Vector2(150, 200)
	check(SaveManager.save_game(Vector2(120, 130)) == OK, "save writes cleanly")

	InventoryManager.add_item("flint", 9)
	GameState.set_var("village_favor", 0)
	DayNightCycle.advance_minutes(1440 * 2)
	player.global_position = Vector2(400, 300)

	check(SaveManager.load_game(), "load succeeds")
	check(DayNightCycle.day == saved_day, "day restored")
	check(InventoryManager.count("timber") == 5 and InventoryManager.count("flint") == 0, "inventory restored")
	check(GameState.get_var("village_favor") == 3, "hidden state restored")
	check(player.global_position.distance_to(Vector2(150, 200)) < 1.0, "player position restored")
	check(SaveManager.last_save_point == Vector2(120, 130), "variable save point restored")
	await get_tree().process_frame
	var restored_stage_one = 0
	for node in get_tree().get_nodes_in_group("crop"):
		if node.stage == 1:
			restored_stage_one += 1
	check(restored_stage_one == 1, "crop stages persisted through save/load")

	# --- dialogue branching on hidden vars ---
	var text = FileAccess.get_file_as_string("res://dialogue/year1_winter/smith_intro.dialogue")
	var dialogue = DialogueManager.create_resource_from_text(text)

	GameState.set_var("village_favor", 0)
	var line = await DialogueManager.get_next_dialogue_line(dialogue, "start")
	line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id)
	check("untested" in line.text, "low favor gets the cold branch")

	GameState.set_var("village_favor", 3)
	line = await DialogueManager.get_next_dialogue_line(dialogue, "start")
	line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id)
	check("grain store" in line.text, "high favor gets the warm branch")
	for i in 4:
		if line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(dialogue, line.next_id)
	var allowed = []
	for response in line.responses:
		if response.is_allowed:
			allowed.append(response)
	check(allowed.size() == 2, "choice list reaches the player")
	GameState.set_var("affinity_smith", 0)
	line = await DialogueManager.get_next_dialogue_line(dialogue, allowed[0].next_id)
	check("Bellows" in line.text, "chosen response continues correctly")
	check(GameState.get_var("affinity_smith") == 1, "dialogue mutation adjusts hidden state")

	_finish()
