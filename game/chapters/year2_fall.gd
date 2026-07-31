extends Node

## Year 2 Fall — the passes close. Beats:
##  1. Second harvest festival (same offering rite; last year's blessing is
##     spent — flags reset on chapter entry so each fall's rite stands
##     alone).
##  2. The lake village's envoy arrives ahead of the snow: first contact
##     with the toll-keeping mountain settlement; a shown bronze ingot
##     earns real terms for tin at first thaw.
##  3. Mara's second reckoning: the soil is a year thinner, and the
##     relocation question is asked out loud — the player's stance
##     (relocation_stance: 1 scout new ground / 2 stay) steers Year 3.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const RACK = preload("res://scenes/world_objects/drying_rack.tscn")
const FESTIVAL = preload("res://scenes/minigames/festival_offering.tscn")

var minigame = null

func _ready():
	GameState.set_var("chapter", "year2_fall")
	# last year's rite is spent — this fall's fire starts cold
	GameState.set_var("festival_done", 0)
	GameState.set_var("festival_started", 0)
	GameState.set_var("harvest_blessing", 0)
	GameState.set_var("blessing_yield", 0)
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
	mara.dialogue_file = "res://dialogue/year2_fall/mara_reckoning2.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var rack = RACK.instantiate()
	rack.name = "DryingRack"
	rack.position = Vector2(200, 252)
	rack.add_to_group("chapter_cast")
	nature.add_child(rack)

	var envoy = VILLAGER.instantiate()
	envoy.name = "LakeEnvoy"
	envoy.dialogue_file = "res://dialogue/year2_fall/lake_envoy.dialogue"
	envoy.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	envoy.get_node("Sprite").modulate = Color(0.7, 0.8, 1.0)
	envoy.position = Vector2(430, 110)
	envoy.add_to_group("chapter_cast")
	nature.add_child(envoy)
