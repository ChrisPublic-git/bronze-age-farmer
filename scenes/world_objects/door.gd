extends Node2D

## A doorway that carries you through (Must Farm pass): interact to step
## inside or out. Purely positional — same world, same clocks, hunger
## still ticking; the camera snaps to the far side. The balloon guard
## keeps conversations from walking you through walls.

@export var target = Vector2.ZERO

var player_near = false

func _ready():
	$InteractableComponent.interactable_activated.connect(_on_near)
	$InteractableComponent.interactable_deactivated.connect(_on_left)

func _on_near():
	player_near = true

func _on_left():
	player_near = false

func _unhandled_input(event):
	if not player_near or not event.is_action_pressed("interact"):
		return
	if get_tree().get_first_node_in_group("dialogue_balloon"):
		return
	get_viewport().set_input_as_handled()
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	players[0].global_position = target
	var camera = players[0].get_node_or_null("Camera")
	if camera:
		camera.reset_smoothing()
