extends NodeState

## Lightning knockback: a brief shove that bleeds off with friction, then
## hands back to Idle/Walk. Entered directly by player.knock() (a status
## effect the storm imposes, not something reached via input) via
## StateMachine.transition_to("Stagger") — so unlike every other state it
## never appears in another state's _on_next_transitions().

const FRICTION = 700.0
const STAGGER_TIME = 0.45

@onready var player = owner

var _timer = 0.0

func _on_enter():
	_timer = STAGGER_TIME
	player.play_anim("idle")

func _on_physics_process(delta):
	_timer -= delta
	player.velocity = player.velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	player.move_gated()

func _on_next_transitions():
	if _timer <= 0.0:
		if GameInputEvents.is_movement_input():
			transition.emit("Walk")
		else:
			transition.emit("Idle")
