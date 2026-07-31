extends Node

## Year 2 Summer — the smelt. Beats:
##  1. The Smith's crucible settles the spring's purchases: fen copper
##     pours clean (first bronze ingot, arsenical rung of the metal
##     ladder); Ea-Nasir's ingots are slag, spark a forge-fire scare (the
##     brief's forge-risk event, story-form), and earn the famous
##     complaint tablet.
##  2. Tin scarcity names the mountain-pass lake village — the second
##     Act 2 settlement enters the map by rumor, like the fens did.
##  3. Mara keeps the heat pressure on the second crop.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")

func _ready():
	GameState.set_var("chapter", "year2_summer")
	_spawn_cast()

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var smith = VILLAGER.instantiate()
	smith.name = "SmithNPC"
	smith.dialogue_file = "res://dialogue/year2_summer/smith_smelt.dialogue"
	smith.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	smith.position = Vector2(140, 200)
	smith.add_to_group("chapter_cast")
	nature.add_child(smith)

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year2_summer/mara_heat2.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)
