extends Node

## Year 3 Summer smoke test — ten-season chain, the horn handoff, blast
## classification (unit + input-driven), Tekem's gate, the war games, and
## the midsummer refloat with the late-pledge path.
## Run: Godot --headless --path . res://tests/year3_summer_smoke.tscn

var failures = 0
var heard = []

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR3 SUMMER SMOKE: PASS")
	else:
		print("YEAR3 SUMMER SMOKE: %d FAILURE(S)" % failures)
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

func _on_heard(call_name):
	heard.append(call_name)

func _ready():
	get_tree().create_timer(90.0).timeout.connect(func():
		print("YEAR3 SUMMER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- ten seasons reach Y3 summer ---
	for i in 10:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year3_summer", "Y3 Summer chapter loads")
	check(not nature.has_node("WallGate"), "spring cast moved on")
	check(nature.has_node("Tekem") and nature.has_node("Ulu"), "hunter and navigator present")
	check(nature.has_node("Child1") and nature.has_node("Child3"), "the children play in the meadow")

	# --- the horn handoff ---
	var mara = _load_dialogue("res://dialogue/year3_summer/mara_horn.dialogue")
	var text = await _walk_text(mara, "start")
	check(InventoryManager.count("signal_horn") == 1, "the father's horn is passed down")
	check(GameState.get_var("horn_received") == 1, "handoff flagged")
	check("Aurochs horn" in text, "the horn is described")

	# --- blast classification (unit) ---
	var horn = HornSignals.new()
	add_child(horn)
	horn.signal_called.connect(_on_heard)
	for pattern in [[0.7], [0.1, 0.2, 0.1], [0.1, 0.1, 0.8], [0.3, 0.9]]:
		horn.blasts = pattern.duplicate()
		horn.classify()
	check(heard == ["rally", "attack", "scatter", "muddled"], "patterns classify correctly")

	# --- blast capture from real input ---
	heard.clear()
	ToolManager.select_tool(DataTypes.Tools.HORN)
	for i in 3:
		Input.action_press("hit")
		await get_tree().create_timer(0.1).timeout
		Input.action_release("hit")
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.7).timeout
	check(heard == ["attack"], "three short blasts sound the charge")
	horn.queue_free()
	ToolManager.select_tool(DataTypes.Tools.NONE)

	# --- Tekem gates on the horn, then sounds the games ---
	var tekem = _load_dialogue("res://dialogue/year3_summer/hunter_lessons.dialogue")
	GameState.set_var("horn_received", 0)
	text = await _walk_text(tekem, "start")
	check("empty hands" in text, "no lessons without the horn")
	GameState.set_var("horn_received", 1)
	var line = await _walk_to_responses(tekem, "start")
	check(line != null and _allowed(line).size() == 2, "the games are offered")
	await _walk_text(tekem, _allowed(line)[0].next_id)
	check(GameState.get_var("war_games_started") == 1, "games sounded")
	await get_tree().process_frame
	await get_tree().process_frame
	var chapter = game.get_node("Chapter")
	var games = chapter.minigame
	check(games != null, "war games overlay spawns")

	# --- the drills ---
	var favor_before = GameState.get_var("village_favor")
	games._on_signal("rally")
	games._on_signal("attack")
	games._on_signal("scatter")
	await get_tree().process_frame
	check(GameState.get_var("war_games_done") == 1, "three rounds complete the games")
	check(GameState.get_var("horn_signals_learned") == 3, "all three calls landed")
	check(GameState.get_var("children_trained") == 1, "the children know the calls")
	check(GameState.get_var("village_favor") == favor_before + 1, "the village saw competence")
	text = await _walk_text(tekem, "start")
	check("learned laughing" in text, "Tekem approves")

	# --- the refloat, with the late pledge ---
	var ulu = _load_dialogue("res://dialogue/year3_summer/ulu_refloat.dialogue")
	line = await _walk_to_responses(ulu, "start")
	check(line != null and _allowed(line).size() == 2, "the tide offers one last chance")
	text = await _walk_text(ulu, _allowed(line)[0].next_id)
	check(GameState.get_var("ship_pledged") == 1, "late pledge accepted")
	var copper_before = InventoryManager.count("copper_ore")
	text = await _walk_text(ulu, "start")
	check(GameState.get_var("ship_refloated") == 1, "she comes off the bar")
	check(InventoryManager.count("copper_ore") == copper_before + 2, "the captain pays in copper")
	check(InventoryManager.count("glass_beads") == 3, "glass beads like frozen rain")
	check(GameState.get_var("affinity_troupe") >= 1, "the troupe's distraction counted")
	check("tide-watcher" in text, "the distraction is told")
	text = await _walk_text(ulu, "start")
	check("She swims" in text, "refloat settles into done-state")

	_finish()
