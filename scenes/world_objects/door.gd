extends Node2D

## A doorway that carries you through (Must Farm pass): just walk in, no
## key press. Purely positional — same world, same clocks, hunger still
## ticking; the camera snaps to the far side. A short per-player cooldown
## (stored as player metadata, so either door of a pair can read it) stops
## the paired door on the far side from immediately bouncing you straight
## back — its trigger radius sits close enough to the arrival point to
## overlap. The balloon guard keeps conversations from walking you through.

const REENTRY_COOLDOWN_MS = 400

@export var target = Vector2.ZERO

func _ready():
	$InteractableComponent.interactable_activated.connect(_on_near)

func _on_near():
	if get_tree().get_first_node_in_group("dialogue_balloon"):
		return
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player = players[0]
	var now = Time.get_ticks_msec()
	if player.get_meta("door_cooldown_until", 0) > now:
		return
	player.set_meta("door_cooldown_until", now + REENTRY_COOLDOWN_MS)
	player.global_position = target
	var camera = player.get_node_or_null("Camera")
	if camera:
		camera.reset_smoothing()
