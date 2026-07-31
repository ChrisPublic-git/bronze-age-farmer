extends Node

## Year 1 Spring — first thaw. Beats:
##  1. Elder Mara hands over the guarded seed grain (Seven Sisters have set
##     — sowing begins) and warns about the river road.
##  2. The FALSE collectors: mummers in tribute robes work the valley
##     before the real taxman arrives (the fraud twist). Their leader is
##     the circus troupe, first of many encounters.
##  3. The real Taxman arrives once the mummers have been dealt with —
##     the reveal lands differently depending on whether you paid.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")

var real_collector_spawned = false

func _ready():
	GameState.set_var("chapter", "year1_spring")
	_spawn_cast()

func _process(_delta):
	if not real_collector_spawned and GameState.get_var("false_tribute_done") == 1:
		real_collector_spawned = true
		_spawn_real_collector()

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year1_spring/mara_thaw.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var collector = VILLAGER.instantiate()
	collector.name = "FalseCollector"
	collector.dialogue_file = "res://dialogue/year1_spring/false_collectors.dialogue"
	collector.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	collector.get_node("Sprite").modulate = Color(0.9, 0.75, 0.95)
	collector.position = Vector2(340, 100)
	collector.add_to_group("chapter_cast")
	nature.add_child(collector)

## The real one arrives "later" — a short in-world delay after the mummers
## conclude their business.
func _spawn_real_collector():
	await get_tree().create_timer(3.0).timeout
	if not is_inside_tree():
		return
	var nature = get_parent().get_node("Nature")
	var taxman = VILLAGER.instantiate()
	taxman.name = "Taxman"
	taxman.dialogue_file = "res://dialogue/year1_spring/real_collectors.dialogue"
	taxman.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	taxman.get_node("Sprite").modulate = Color(0.7, 0.7, 0.75)
	taxman.position = Vector2(380, 100)
	taxman.add_to_group("chapter_cast")
	nature.add_child(taxman)
