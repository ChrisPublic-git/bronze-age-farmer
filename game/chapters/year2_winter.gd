extends Node

## Year 2 Winter — consequences. Beats:
##  1. Mara counts the stores: Year 1's drying/harvest choices decide
##     whether the village eats or endures a lean winter.
##  2. The wall gate: the first crossing beyond the pale, a deliberate
##     provisioned choice (threshold motif as mechanic). Scouts find Old
##     Mr. Brown's marked territory and the fen village's smoke.
##  3. The Bard returns with the fen-folk's overture — grain for metal, the
##     Act 2 trade thread opens.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")

func _ready():
	GameState.set_var("chapter", "year2_winter")
	_spawn_cast()

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year2_winter/mara_stores.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var bard = VILLAGER.instantiate()
	bard.name = "Bard"
	bard.dialogue_file = "res://dialogue/year2_winter/bard_return.dialogue"
	bard.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	bard.get_node("Sprite").modulate = Color(0.75, 0.9, 0.9)
	bard.position = Vector2(420, 110)
	bard.add_to_group("chapter_cast")
	nature.add_child(bard)

	var gate = VILLAGER.instantiate()
	gate.name = "WallGate"
	gate.dialogue_file = "res://dialogue/year2_winter/wall_gate.dialogue"
	gate.get_node("Sprite").texture = load("res://assets/objects/placeholder/gate.png")
	gate.get_node("Sprite").offset = Vector2(-17, -20)
	gate.position = Vector2(560, 200)
	gate.add_to_group("chapter_cast")
	nature.add_child(gate)
