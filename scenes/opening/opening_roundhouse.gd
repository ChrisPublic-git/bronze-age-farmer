extends Node2D

## Rebuilt opening scene for the new-look branch.
## The player enters the old chieftain's roundhouse from the winter storm,
## walks toward the gathered elders, and physically fulfils Father's first
## word — "Closer." — before the existing father_passing dialogue begins.

const WALK_SPEED := 82.0
const HEARTH_POS := Vector2(320, 185)
const HEARTH_CLEARANCE := 43.0
const FATHER_APPROACH := Vector2(420, 165)
const APPROACH_DISTANCE := 76.0
const BALLOON := preload("res://scenes/ui/dialogue_balloon.tscn")

@onready var hero: Node2D = $Hero
@onready var hero_sprite: Sprite2D = $Hero/Sprite
@onready var prompt: Label = $UI/Prompt
@onready var fade: ColorRect = $UI/Fade
@onready var fire_glow: Sprite2D = $FireGlow

var _dialogue_started := false
var _leaving := false
var _elapsed := 0.0

func _ready() -> void:
	# The chapter script normally auto-plays this beat in game.tscn. Here we
	# own it, but use the same dialogue resource and therefore the same flags.
	GameState.set_var("chapter", "year1_winter")
	fade.color.a = 1.0
	prompt.modulate.a = 0.0
	create_tween().tween_property(fade, "color:a", 0.0, 1.25)
	await get_tree().create_timer(0.85).timeout
	create_tween().tween_property(prompt, "modulate:a", 0.78, 0.8)

func _process(delta: float) -> void:
	_elapsed += delta
	# Cheap fire flicker: intentionally subtle and a little irregular.
	var flicker := 0.94 + sin(_elapsed * 8.7) * 0.035 + sin(_elapsed * 13.1) * 0.02
	fire_glow.scale = Vector2.ONE * flicker
	fire_glow.modulate.a = 0.30 + sin(_elapsed * 9.3) * 0.035

	if _leaving:
		return

	if _dialogue_started:
		# father_passing.story sets father_died and chieftain at the end.
		if GameState.get_var("father_died") == 1 and not get_tree().get_first_node_in_group("dialogue_balloon"):
			_leave_for_village()
		return

	_move_hero(delta)
	if hero.position.distance_to(FATHER_APPROACH) <= APPROACH_DISTANCE:
		_begin_father_scene()

func _move_hero(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir == Vector2.ZERO:
		return

	var candidate := hero.position + dir.normalized() * WALK_SPEED * delta
	# Keep movement inside the visible roundhouse, with a small doorway apron.
	candidate.x = clampf(candidate.x, 92.0, 548.0)
	candidate.y = clampf(candidate.y, 92.0, 316.0)

	# The hearth is a real object in the room: walk around it, not through it.
	if candidate.distance_to(HEARTH_POS) < HEARTH_CLEARANCE:
		return

	hero.position = candidate
	# Minimal walking life without abandoning the cookie-cutter sprite mold.
	hero_sprite.position.y = -1.0 if int(_elapsed * 8.0) % 2 == 0 else 0.0

func _begin_father_scene() -> void:
	_dialogue_started = true
	create_tween().tween_property(prompt, "modulate:a", 0.0, 0.35)

	var text := FileAccess.get_file_as_string("res://dialogue/year1_winter/father_passing.dialogue")
	var resource = DialogueManager.create_resource_from_text(text)
	var balloon = BALLOON.instantiate()
	balloon.speaker_world_position = Vector2(442, 105)
	$DialogueLayer.add_child(balloon)
	balloon.start(resource, "start")

func _leave_for_village() -> void:
	if _leaving:
		return
	_leaving = true
	await get_tree().create_timer(1.15).timeout
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 1.1)
	await tween.finished
	get_tree().change_scene_to_file("res://game/game.tscn")
