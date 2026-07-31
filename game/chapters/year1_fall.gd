extends Node

## Year 1 Fall — the year closes. Beats:
##  1. First true harvest: the bronze sickle earns +1 yield per plot.
##  2. The harvest festival: Mara takes two measures for the fire; the
##     offering rite grants a real blessing scaled by hidden favor.
##  3. Preservation: the drying rack turns grain into keeping-grain before
##     the frost.
##  4. Mara's reckoning: the land is thin — Act 1's hard truth, aimed at
##     the Year 2 relocation arc.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const RACK = preload("res://scenes/world_objects/drying_rack.tscn")
const FESTIVAL = preload("res://scenes/minigames/festival_offering.tscn")

var minigame = null

func _ready():
	GameState.set_var("chapter", "year1_fall")
	_spawn_cast()

func _process(_delta):
	if minigame == null and GameState.get_var("festival_started") == 1:
		minigame = FESTIVAL.instantiate()
		minigame.finished.connect(_on_festival_finished)
		add_child(minigame)

func _on_festival_finished(_good_throws):
	minigame = null

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year1_fall/mara_reckoning.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var rack = RACK.instantiate()
	rack.name = "DryingRack"
	rack.position = Vector2(200, 252)
	rack.add_to_group("chapter_cast")
	nature.add_child(rack)
