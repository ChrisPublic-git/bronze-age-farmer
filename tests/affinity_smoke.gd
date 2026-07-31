extends Node

## Affinity reactivity — the Smith's words change with the hidden
## affinity_smith the game has been quietly tracking. Same conversation,
## three relationships, three different Smiths.
## Run: Godot --headless --path <abs> res://tests/affinity_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _load(path):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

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
	get_tree().create_timer(30.0).timeout.connect(func():
		print("AFFINITY SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)

	# The sword scene, gated open (sky-iron in hand, not yet forged).
	InventoryManager.replace_all({"sky_iron": 1})
	GameState.set_var("sword_forged", 0)
	var sword = _load("res://dialogue/year3_fall/smith_sword.dialogue")

	# A stranger-ish chieftain: neutral pitch, no warmth.
	GameState.set_var("affinity_smith", 0)
	var cold = await _walk_text(sword, "start")
	check("stubborn" in cold, "the forging pitch always plays")
	check(not ("apology" in cold) and not ("marriages" in cold), "no warmth when affinity is low")

	# A trusted chieftain: the warm aside appears.
	GameState.set_var("affinity_smith", 3)
	var warm = await _walk_text(sword, "start")
	check("marriages" in warm, "a warmed Smith speaks of years kept together")
	check(not ("apology" in warm), "but not yet the deepest register")

	# Kin: the deepest register.
	GameState.set_var("affinity_smith", 6)
	var kin = await _walk_text(sword, "start")
	check("apology" in kin, "a devoted Smith offers the blade as an apology")

	# And the mid-game smelt scene warms too.
	GameState.set_var("forge_lit", 1)
	var smelt = _load("res://dialogue/year2_summer/smith_smelt.dialogue")
	GameState.set_var("affinity_smith", 0)
	var s_cold = await _walk_text(smelt, "start")
	GameState.set_var("affinity_smith", 4)
	var s_warm = await _walk_text(smelt, "start")
	check(("welcome" in s_warm) and not ("welcome" in s_cold), "the smelt greeting warms with affinity")

	# Ulu warms on repeat visits once the pact is sworn.
	var ulu = _load("res://dialogue/year3_spring/ulu_navigator.dialogue")
	GameState.set_var("ship_pledged", 1)
	GameState.set_var("affinity_ulu", 0)
	var u_cold = await _walk_text(ulu, "start")
	GameState.set_var("affinity_ulu", 2)
	var u_warm = await _walk_text(ulu, "start")
	check(("expect no one" in u_warm) and not ("expect no one" in u_cold), "Ulu warms once she has come to trust you")

	if failures == 0:
		print("AFFINITY SMOKE: PASS")
	else:
		print("AFFINITY SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
