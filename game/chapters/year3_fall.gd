extends Node

## Year 3 Fall — the raid. Everything pays off at once: the horn commands
## the mustered militia (hearing radius + hidden courage), the children are
## behind walls before a blow lands, the meteor sword (if forged) steadies
## the line, and the raiders break — nobody dies on this field. The
## aftermath seeds the kingdom's herald: the finale's door.

const VILLAGER = preload("res://scenes/npcs/villager.tscn")
const MILITIA = preload("res://scenes/npcs/militia.tscn")
const RAIDER = preload("res://scenes/npcs/raider.tscn")

const MILITIA_POSTS = [
	Vector2(180, 240), Vector2(230, 275), Vector2(320, 265), Vector2(360, 290),
]
const RAIDER_LANDINGS = [
	Vector2(330, 78), Vector2(375, 88), Vector2(415, 76),
]

var mustered = false
var victory_called = false
var herald_spawned = false
var epilogue_shown = false
var horn = null

func _ready():
	GameState.set_var("chapter", "year3_fall")
	DayNightCycle.time_tick_day.connect(_on_day_tick)
	_spawn_cast()

## The herald comes with the next dawn after the aftermath is spoken.
func _on_day_tick(_day):
	if GameState.get_var("herald_seeded") == 1 and not herald_spawned:
		herald_spawned = true
		_spawn_herald()

func _spawn_herald():
	var nature = get_parent().get_node("Nature")
	var herald = VILLAGER.instantiate()
	herald.name = "Herald"
	herald.dialogue_file = "res://dialogue/year3_fall/herald_ultimatum.dialogue"
	herald.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	herald.get_node("Sprite").modulate = Color(0.85, 0.8, 1.0)
	herald.position = Vector2(400, 110)
	herald.add_to_group("chapter_cast")
	nature.add_child(herald)

func _show_epilogue():
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree():
		return
	add_child(preload("res://scenes/ui/epilogue.tscn").instantiate())

func _process(_delta):
	if not mustered and GameState.get_var("raid_started") == 1:
		mustered = true
		_muster()
	if mustered and not victory_called:
		if get_tree().get_nodes_in_group("raider").is_empty():
			victory_called = true
			GameState.set_var("raid_won", 1)
			var mara = get_parent().get_node_or_null("Nature/ElderMara")
			if mara:
				mara.dialogue_file = "res://dialogue/year3_fall/mara_aftermath.dialogue"
	if not epilogue_shown and GameState.get_var("valley_answered") == 1:
		epilogue_shown = true
		_show_epilogue()

func _muster():
	var nature = get_parent().get_node("Nature")
	var militia_index = 1
	for post in MILITIA_POSTS:
		var fighter = MILITIA.instantiate()
		fighter.name = "Militia%d" % militia_index
		militia_index += 1
		fighter.position = post
		fighter.add_to_group("chapter_cast")
		nature.add_child(fighter)
	var raider_index = 1
	for landing in RAIDER_LANDINGS:
		var raider = RAIDER.instantiate()
		raider.name = "Raider%d" % raider_index
		raider_index += 1
		raider.position = landing
		raider.add_to_group("chapter_cast")
		nature.add_child(raider)
	horn = HornSignals.new()
	horn.name = "Horn"
	horn.signal_called.connect(_on_horn_call)
	add_child(horn)

## The broadcast: one signal, each militiaman decides from where he stands
## (hearing radius, courage). The player never controls individuals.
func _on_horn_call(call_name):
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	for fighter in get_tree().get_nodes_in_group("militia"):
		fighter.receive_order(call_name, players[0].global_position)

func _spawn_cast():
	var nature = get_parent().get_node("Nature")

	var mara = VILLAGER.instantiate()
	mara.name = "ElderMara"
	mara.dialogue_file = "res://dialogue/year3_fall/mara_warning.dialogue"
	mara.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	mara.position = Vector2(300, 240)
	mara.add_to_group("chapter_cast")
	nature.add_child(mara)

	var smith = VILLAGER.instantiate()
	smith.name = "SmithNPC"
	smith.dialogue_file = "res://dialogue/year3_fall/smith_sword.dialogue"
	smith.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	smith.position = Vector2(140, 200)
	smith.add_to_group("chapter_cast")
	nature.add_child(smith)
