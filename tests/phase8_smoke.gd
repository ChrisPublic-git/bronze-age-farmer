extends Node

## Phase 8 smoke test — Year 1 Winter chapter beats: opening succession
## scene, Elder Mara branching + tribute foreshadow, Smith timber quest
## (inventory-gated response, mutations), Ea-Nasir seed, interact-to-talk.
## Run: Godot --headless --path . res://tests/phase8_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE8 SMOKE: PASS")
	else:
		print("PHASE8 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _load_dialogue(path):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

## Walks lines until a response set appears (or dialogue ends).
func _walk_to_responses(resource, from_key):
	var line = await DialogueManager.get_next_dialogue_line(resource, from_key)
	for i in 6:
		if line == null or line.responses.size() > 0:
			break
		line = await DialogueManager.get_next_dialogue_line(resource, line.next_id)
	return line

## Walks from a key to the end, returning concatenated text.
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
	get_tree().create_timer(45.0).timeout.connect(func():
		print("PHASE8 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame

	check(game.has_node("Chapter"), "chapter node loaded")
	check(nature.has_node("SmithNPC") and nature.has_node("ElderMara"), "chapter cast spawned")

	# --- opening scene auto-plays ---
	await get_tree().create_timer(1.6).timeout
	var opening = get_tree().get_first_node_in_group("dialogue_balloon")
	check(opening != null, "succession scene auto-plays on a fresh chapter")
	if opening:
		opening.free()

	# --- father's passing sets succession flags ---
	var father = _load_dialogue("res://dialogue/year1_winter/father_passing.dialogue")
	var line = await DialogueManager.get_next_dialogue_line(father, "start")
	for i in 8:
		if line == null:
			break
		line = await DialogueManager.get_next_dialogue_line(father, line.next_id)
	check(GameState.get_var("father_died") == 1, "father scene sets father_died")
	check(GameState.get_var("chieftain") == 1, "player becomes chieftain")

	# --- Elder Mara: granary-count choice + tribute foreshadow ---
	var elder = _load_dialogue("res://dialogue/year1_winter/elder_mara.dialogue")
	line = await _walk_to_responses(elder, "start")
	check(line != null and line.responses.size() == 2, "Mara offers the regency choice")
	var after = await _walk_text(elder, line.responses[0].next_id)
	check(GameState.get_var("village_favor") == 1, "granary answer earns standing")
	check(GameState.get_var("elder_blessing") == 1, "blessing flag set")
	check("tribute" in after, "tribute men foreshadowed for first thaw")

	# --- Smith quest: timber-gated response, mutations, Ea-Nasir seed ---
	InventoryManager.replace_all({"timber": 10})
	GameState.set_var("affinity_smith", 0)
	var smith = _load_dialogue("res://dialogue/year1_winter/smith_intro.dialogue")
	line = await _walk_to_responses(smith, "start")
	check(line != null and line.responses.size() == 3, "timber sled response appears with 10 logs")
	after = await _walk_text(smith, line.responses[0].next_id)
	check(InventoryManager.count("timber") == 0, "quest consumes the timber sled")
	check(GameState.get_var("smith_quest_done") == 1, "smith quest completes")
	check(GameState.get_var("affinity_smith") == 2, "smith affinity rises hidden")
	check("bellows" in after, "smithing mentorship unlocked in the text")
	after = await _walk_text(smith, "start")
	check("Ea-Nasir" in after, "Ea-Nasir seeded in the smith's done-state line")

	# --- interact opens the balloon in-world ---
	var smith_npc = nature.get_node("SmithNPC")
	player.global_position = smith_npc.global_position + Vector2(0, 14)
	# wait for the proximity Area2D to actually register the player before
	# pressing (teleport + area detection takes a few physics frames)
	for i in 30:
		await get_tree().physics_frame
		if smith_npc.player_near:
			break
	check(smith_npc.player_near, "player registered within the NPC's talk range")
	var press = InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)
	for i in 3:
		await get_tree().physics_frame
	var release = InputEventAction.new()
	release.action = "interact"
	release.pressed = false
	Input.parse_input_event(release)
	var balloon = get_tree().get_first_node_in_group("dialogue_balloon")
	check(balloon != null, "pressing interact near a villager opens dialogue")
	if balloon:
		balloon.free()

	_finish()
