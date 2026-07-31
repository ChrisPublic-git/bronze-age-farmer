extends Node

## Year 1 Summer — high heat. Beats:
##  1. Mara warns about the sun (the summer wilt rule now live in crop.gd).
##  2. The Smith's forge finally lights: the bellows minigame pays off the
##     timber-sled mentorship; success casts the first bronze sickle.
##  3. The Bard debuts on the river road — his verse reacts to world state
##     (the mummers story if the fraud landed) and seeds the fen village.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const BELLOWS = preload("res://scenes/minigames/bellows_minigame.tscn")

var minigame = null

func _ready():
	GameState.set_var("chapter", "year1_summer")
	_spawn_cast()

func _process(_delta):
	if minigame == null and GameState.get_var("bellows_started") == 1:
		minigame = BELLOWS.instantiate()
		minigame.finished.connect(_on_bellows_finished)
		add_child(minigame)

func _on_bellows_finished(_success):
	minigame = null

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var smith = VILLAGER.instantiate()
	smith.name = "SmithNPC"
	smith.dialogue_file = "res://dialogue/year1_summer/smith_forge.dialogue"
	smith.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	smith.position = Vector2(140, 200)
	smith.add_to_group("chapter_cast")
	nature.add_child(smith)

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year1_summer/mara_heat.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var bard = VILLAGER.instantiate()
	bard.name = "Bard"
	bard.dialogue_file = "res://dialogue/year1_summer/bard_road.dialogue"
	bard.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	bard.get_node("Sprite").modulate = Color(0.75, 0.9, 0.9)
	bard.position = Vector2(420, 110)
	bard.add_to_group("chapter_cast")
	nature.add_child(bard)
