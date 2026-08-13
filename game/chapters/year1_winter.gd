extends Node

## Year 1 Winter — the first season chapter. Beats:
##  1. Opening: the chieftain's passing (auto-played dialogue, sets
##     succession flags).
##  2. Elder Mara: regency pressure; the granary-count choice earns (or
##     costs) standing, and she seeds the tribute-men arrival at first thaw
##     (the fraud twist pays off in Year 1 Spring).
##  3. The Smith: timber-sled fetch quest gating early smithing; his "done"
##     line seeds Ea-Nasir. All state lives in GameState hidden vars.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const BALLOON = preload("res://scenes/ui/dialogue_balloon.tscn")

func _ready():
	GameState.set_var("chapter", "year1_winter")
	_spawn_cast()
	if GameState.get_var("father_died") == 0:
		_opening_scene()

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var smith = VILLAGER.instantiate()
	smith.name = "SmithNPC"
	smith.dialogue_file = "res://dialogue/year1_winter/smith_intro.dialogue"
	smith.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	smith.position = Vector2(140, 200)
	smith.add_to_group("chapter_cast")
	nature.add_child(smith)

	var elder = VILLAGER.instantiate()
	elder.name = "ElderMara"
	elder.dialogue_file = "res://dialogue/year1_winter/elder_mara.dialogue"
	elder.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	elder.position = Vector2(300, 240)
	elder.add_to_group("chapter_cast")
	nature.add_child(elder)

func _opening_scene():
	await get_tree().create_timer(1.0).timeout
	if get_tree().get_first_node_in_group("dialogue_balloon"):
		return
	var text = FileAccess.get_file_as_string("res://dialogue/year1_winter/father_passing.dialogue")
	var resource = DialogueManager.create_resource_from_text(text)
	var balloon = BALLOON.instantiate()
	get_tree().get_first_node_in_group("dialogue_layer").add_child(balloon)
	balloon.start(resource, "start")
