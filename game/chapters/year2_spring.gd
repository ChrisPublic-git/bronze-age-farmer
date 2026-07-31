extends Node

## Year 2 Spring — the ice breaks. Beats:
##  1. Mara's second seed grant (the sowing rule is ritual now).
##  2. The fen journey through the wall gate: Forge-Mistress Senna, the
##     first grain-for-copper trade, and her warning about a certain
##     dealer.
##  3. Ea-Nasir's debut: suspiciously affordable copper with CHARACTER.
##  4. The mummers resurface as wandering "healers" — recognizing them
##     (fraud survivors only) turns the troupe from antagonists toward
##     allies, and seeds the heist skills they'll offer in Act 3.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")

func _ready():
	GameState.set_var("chapter", "year2_spring")
	_spawn_cast()

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year2_spring/mara_sowing2.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var gate = VILLAGER.instantiate()
	gate.name = "WallGate"
	gate.dialogue_file = "res://dialogue/year2_spring/fen_journey.dialogue"
	gate.get_node("Sprite").texture = load("res://assets/objects/placeholder/gate.png")
	gate.get_node("Sprite").offset = Vector2(-17, -20)
	gate.position = Vector2(560, 200)
	gate.add_to_group("chapter_cast")
	nature.add_child(gate)

	var dealer = VILLAGER.instantiate()
	dealer.name = "EaNasir"
	dealer.dialogue_file = "res://dialogue/year2_spring/ea_nasir.dialogue"
	dealer.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	dealer.get_node("Sprite").modulate = Color(1.0, 0.75, 0.5)
	dealer.position = Vector2(470, 130)
	dealer.add_to_group("chapter_cast")
	nature.add_child(dealer)

	var healer = VILLAGER.instantiate()
	healer.name = "Healer"
	healer.dialogue_file = "res://dialogue/year2_spring/mummers.dialogue"
	healer.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	healer.get_node("Sprite").modulate = Color(0.9, 0.75, 0.95)
	healer.position = Vector2(360, 110)
	healer.add_to_group("chapter_cast")
	nature.add_child(healer)
