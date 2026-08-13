extends Node

## Year 3 Winter — the year of answers opens. Beats:
##  1. The meteor falls in Old Mr. Brown's wood (auto-scene): the sword arc
##     begins, out of the Sisters' corner of the sky.
##  2. Mara's council pays out the relocation stance: caravan-load doctrine
##     (build/survive/be-welcomed) for movers, first-envoy choice for
##     stayers.
##  3. The Smith wants the sky-iron; pledging the spring expedition sets
##     the Y3 Spring bear-territory beat.
##  4. The Bard brings the kingdom's counting — clean boots asking after
##     three villages by name.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const BALLOON = preload("res://scenes/ui/dialogue_balloon.tscn")

func _ready():
	GameState.set_var("chapter", "year3_winter")
	_spawn_cast()
	if GameState.get_var("meteor_fallen") == 0:
		_meteor_scene()

func _meteor_scene():
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree() or get_tree().get_first_node_in_group("dialogue_balloon"):
		return
	var text = FileAccess.get_file_as_string("res://dialogue/year3_winter/meteor_fall.dialogue")
	var resource = DialogueManager.create_resource_from_text(text)
	var balloon = BALLOON.instantiate()
	get_tree().get_first_node_in_group("dialogue_layer").add_child(balloon)
	balloon.start(resource, "start")

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year3_winter/mara_council.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var smith = VILLAGER.instantiate()
	smith.name = "SmithNPC"
	smith.dialogue_file = "res://dialogue/year3_winter/smith_skyiron.dialogue"
	smith.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	smith.position = Vector2(140, 200)
	smith.add_to_group("chapter_cast")
	nature.add_child(smith)

	var bard = VILLAGER.instantiate()
	bard.name = "Bard"
	bard.dialogue_file = "res://dialogue/year3_winter/bard_kingdom.dialogue"
	bard.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	bard.get_node("Sprite").modulate = Color(0.75, 0.9, 0.9)
	bard.position = Vector2(420, 110)
	bard.add_to_group("chapter_cast")
	nature.add_child(bard)
