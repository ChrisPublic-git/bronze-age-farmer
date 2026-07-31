extends Node

## Year 3 Summer — the horn learns to speak. Beats:
##  1. Mara passes down the father's signal horn (broken transmission made
##     playable: the calls survive in one old hunter's memory).
##  2. Tekem's lessons -> the war games: the children drill the three calls
##     as a game (the troupe plays the bandits). The horn recognizer built
##     here is the same one the militia will answer in the fall raid.
##  3. The midsummer refloat: the pledged valley hauls Ulu's ship off the
##     bar; the troupe's distraction pays their skill seed forward.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const WAR_GAMES = preload("res://scenes/minigames/war_games.tscn")

var minigame = null

func _ready():
	GameState.set_var("chapter", "year3_summer")
	_spawn_cast()

func _process(_delta):
	if minigame == null and GameState.get_var("war_games_started") == 1:
		minigame = WAR_GAMES.instantiate()
		minigame.finished.connect(_on_war_games_finished)
		add_child(minigame)

func _on_war_games_finished(_good_rounds):
	minigame = null

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year3_summer/mara_horn.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var tekem = VILLAGER.instantiate()
	tekem.name = "Tekem"
	tekem.dialogue_file = "res://dialogue/year3_summer/hunter_lessons.dialogue"
	tekem.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	tekem.get_node("Sprite").modulate = Color(0.7, 0.85, 0.65)
	tekem.position = Vector2(250, 300)
	tekem.add_to_group("chapter_cast")
	nature.add_child(tekem)

	var ulu = VILLAGER.instantiate()
	ulu.name = "Ulu"
	ulu.dialogue_file = "res://dialogue/year3_summer/ulu_refloat.dialogue"
	ulu.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	ulu.get_node("Sprite").modulate = Color(1.0, 0.9, 0.65)
	ulu.position = Vector2(470, 130)
	ulu.add_to_group("chapter_cast")
	nature.add_child(ulu)

	# the children, playing in the meadow — scenery with no dialogue; the
	# war games narrate their part (and they are never combatants)
	var child_index = 1
	for pos in [Vector2(280, 320), Vector2(310, 305), Vector2(340, 322)]:
		var village_child = VILLAGER.instantiate()
		village_child.name = "Child%d" % child_index
		child_index += 1
		village_child.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
		village_child.get_node("Sprite").scale = Vector2(0.7, 0.7)
		village_child.get_node("Sprite").modulate = Color(0.95, 0.85, 0.7)
		village_child.position = pos
		village_child.add_to_group("chapter_cast")
		nature.add_child(village_child)
