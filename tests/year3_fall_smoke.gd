extends Node

## Year 3 Fall smoke test — eleven-season chain, the meteor sword, the
## muster, horn broadcast with hearing radius, hidden-courage compliance,
## the bloodless rout, and the aftermath seeding the herald.
## Run: Godot --headless --path . res://tests/year3_fall_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("YEAR3 FALL SMOKE: PASS")
	else:
		print("YEAR3 FALL SMOKE: %d FAILURE(S)" % failures)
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
		print("YEAR3 FALL SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- eleven seasons reach Y3 fall ---
	for i in 11:
		DayNightCycle.advance_minutes(1440 * 7)
		await get_tree().process_frame
	check(GameState.get_var("chapter") == "year3_fall", "Y3 Fall chapter loads")
	check(nature.has_node("ElderMara") and nature.has_node("SmithNPC"), "fall cast spawned")
	check(get_tree().get_nodes_in_group("militia").is_empty(), "no militia before the muster")

	# --- the meteor sword ---
	var sword = _load_dialogue("res://dialogue/year3_fall/smith_sword.dialogue")
	var text = await _walk_text(sword, "start")
	check("deep woods" in text, "no forging without the sky-iron")
	InventoryManager.add_item("sky_iron", 1)
	GameState.set_var("affinity_smith", 0)
	var line = await _walk_to_responses(sword, "start")
	check(line != null and _allowed(line).size() == 2, "the forging is offered")
	text = await _walk_text(sword, _allowed(line)[0].next_id)
	check(InventoryManager.count("meteor_sword") == 1, "the valley's blade is forged")
	check(GameState.get_var("sword_forged") == 1, "sword arc pays off")
	check("the VALLEY'S" in text, "the blade belongs to everyone")

	# --- the muster ---
	var warning = _load_dialogue("res://dialogue/year3_fall/mara_warning.dialogue")
	line = await _walk_to_responses(warning, "start")
	check(line != null and _allowed(line).size() == 2, "the muster is the player's word")
	text = await _walk_text(warning, _allowed(line)[0].next_id)
	check("hearth" in text.to_lower(), "the children go behind walls first")
	check(GameState.get_var("raid_started") == 1, "the raid begins")
	await get_tree().process_frame
	await get_tree().process_frame
	var militia = get_tree().get_nodes_in_group("militia")
	var raiders = get_tree().get_nodes_in_group("raider")
	check(militia.size() == 4 and raiders.size() == 3, "four stand, three land")
	for fighter in militia:
		fighter.set_physics_process(false)
	for raider in raiders:
		raider.set_physics_process(false)

	# --- hidden courage: favor 0 + the sword = 2 ---
	check(militia[0].courage == 2, "the forged blade steadies the line")

	# --- horn broadcast: hearing radius and morale gates ---
	var chapter = game.get_node("Chapter")
	player.global_position = Vector2(300, 270)
	var far = nature.get_node("Militia4")
	far.global_position = Vector2(40, 40)
	chapter._on_horn_call("attack")
	var near = nature.get_node("Militia3")
	check(near.order == near.Order.ATTACK, "militia in earshot charge")
	check(far.order == far.Order.HOLD, "out of earshot keeps the last order")

	var shaken = nature.get_node("Militia2")
	shaken.courage = 0
	shaken.order = shaken.Order.HOLD
	chapter._on_horn_call("attack")
	check(shaken.order == shaken.Order.HOLD, "broken courage refuses the charge")
	chapter._on_horn_call("rally")
	check(shaken.order == shaken.Order.RALLY, "the rally is always answered")
	check(shaken.courage == 1, "the chieftain's horn steadies them")

	# --- a militiaman breaks, but lives ---
	shaken._on_hurt(1)
	shaken._on_hurt(1)
	check(shaken.order == shaken.Order.SCATTER, "too bruised to stand, he breaks for home")
	check(is_instance_valid(shaken), "nobody dies on this field")

	# --- the rout ---
	var club = HitComponent.new()
	club.current_tool = DataTypes.Tools.AXE
	club.hit_damage = 1
	for raider in raiders:
		raider.get_node("HurtComponent")._on_area_entered(club)
		raider.get_node("HurtComponent")._on_area_entered(club)
	club.free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(get_tree().get_nodes_in_group("raider").is_empty(), "the raiders break for the river")
	check(GameState.get_var("raid_won") == 1, "the line held")

	# --- the aftermath seeds the herald ---
	var mara = nature.get_node("ElderMara")
	check("aftermath" in mara.dialogue_file, "Mara turns to the reckoning")
	var aftermath = _load_dialogue(mara.dialogue_file)
	text = await _walk_text(aftermath, "start")
	check("Not one of ours in the ground" in text, "the bloodless field is told")
	check("Sisters flash" in text, "the sword did its work")
	check("Clean boots watched" in text, "the kingdom counted the whole of it")
	check(GameState.get_var("herald_seeded") == 1, "the finale's door is open")
	text = await _walk_text(aftermath, "start")
	check("Before the frost" in text, "aftermath settles into done-state")

	_finish()
