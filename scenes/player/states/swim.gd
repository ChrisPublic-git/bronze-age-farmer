extends NodeState

## Deep water. The player swims: slower than a walk, tools locked (this state
## never transitions into a tool/block/aim state, so a shovel or bow simply
## can't be swung mid-stroke), and — per the design pillar — no drowning, no
## item loss. Reaching shallow or land hands control back to Walk/Idle.
## Entered from walk.gd / idle.gd when terrain_at_feet() reads DEEP.

const SWIM_FACTOR = 0.5

@onready var player = owner

func _on_enter():
	player.play_anim("swim")

func _on_physics_process(delta):
	var direction = GameInputEvents.movement_input()
	if direction != Vector2.ZERO:
		player.player_direction = direction
	player.velocity = direction * player.SPEED * SWIM_FACTOR
	player.move_and_slide()
	player.maybe_ripple(delta, direction != Vector2.ZERO)
	# a treading-water stroke whether drifting or holding position
	player.play_anim("swim")

func _on_next_transitions():
	# Only leave deep water — never into a tool state, so tools stay locked.
	if player.terrain_at_feet() != player.Terrain.DEEP:
		if GameInputEvents.is_movement_input():
			transition.emit("Walk")
		else:
			transition.emit("Idle")
