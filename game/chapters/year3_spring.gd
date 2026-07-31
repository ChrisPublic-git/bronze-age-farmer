extends Node

## Year 3 Spring — the snow breaks. Beats:
##  1. The sky-iron expedition: crossing spawns Old Mr. Brown and the
##     sky-stone in the deep-woods clearing — the game's first real fight
##     (swipe/block/parry; going down means the save point, not death).
##  2. Mara resolves the stance: caravan site found (per load doctrine) or
##     the chosen pact sworn (fens / lake — the lake pact brings the first
##     TIN).
##  3. The troupe brings the becalmed-ship thread; Ulu, the ship's
##     navigator, seeks honest help ahead of the kingdom's "assistance".

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const BEAR = preload("res://scenes/npcs/bear.tscn")

var expedition_spawned = false

func _ready():
	GameState.set_var("chapter", "year3_spring")
	_spawn_cast()

func _process(_delta):
	if not expedition_spawned and GameState.get_var("expedition_started") == 1:
		expedition_spawned = true
		_spawn_expedition()

func _spawn_expedition():
	var nature = get_parent().get_node("Nature")

	if GameState.get_var("bear_driven") == 0:
		var bear = BEAR.instantiate()
		bear.name = "Bear"
		bear.position = Vector2(516, 150)
		bear.add_to_group("chapter_cast")
		nature.add_child(bear)

	var stone = VILLAGER.instantiate()
	stone.name = "SkyStone"
	stone.dialogue_file = "res://dialogue/year3_spring/skystone.dialogue"
	stone.get_node("Sprite").texture = load("res://assets/objects/placeholder/rock.png")
	stone.get_node("Sprite").modulate = Color(0.45, 0.6, 0.55)
	stone.position = Vector2(548, 138)
	stone.add_to_group("chapter_cast")
	nature.add_child(stone)

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year3_spring/mara_spring3.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var gate = VILLAGER.instantiate()
	gate.name = "WallGate"
	gate.dialogue_file = "res://dialogue/year3_spring/deep_woods.dialogue"
	gate.get_node("Sprite").texture = load("res://assets/objects/placeholder/gate.png")
	gate.get_node("Sprite").offset = Vector2(-17, -20)
	gate.position = Vector2(560, 200)
	gate.add_to_group("chapter_cast")
	nature.add_child(gate)

	var healer = VILLAGER.instantiate()
	healer.name = "Healer"
	healer.dialogue_file = "res://dialogue/year3_spring/troupe_ship.dialogue"
	healer.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	healer.get_node("Sprite").modulate = Color(0.9, 0.75, 0.95)
	healer.position = Vector2(360, 110)
	healer.add_to_group("chapter_cast")
	nature.add_child(healer)

	var ulu = VILLAGER.instantiate()
	ulu.name = "Ulu"
	ulu.dialogue_file = "res://dialogue/year3_spring/ulu_navigator.dialogue"
	ulu.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	ulu.get_node("Sprite").modulate = Color(1.0, 0.9, 0.65)
	ulu.position = Vector2(470, 130)
	ulu.add_to_group("chapter_cast")
	nature.add_child(ulu)
