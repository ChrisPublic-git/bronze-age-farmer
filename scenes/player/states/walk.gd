extends NodeState

## Wading slows you to WADE_FACTOR in shallow water and kicks up splash;
## stepping into deep water hands off to the Swim state.
const WADE_FACTOR = 0.55

@onready var player = owner

func _on_physics_process(delta):
	var direction = GameInputEvents.movement_input()
	if direction != Vector2.ZERO:
		player.player_direction = direction
	# hunger and storm wind resistance show in the legs, never on screen
	var factor = Hunger.speed_factor() * Weather.speed_factor()
	var terrain = player.terrain_at_feet()
	if terrain == player.Terrain.SHALLOW:
		factor *= WADE_FACTOR
		player.maybe_ripple(delta, direction != Vector2.ZERO)
	player.velocity = direction * player.SPEED * factor
	player.move_gated()
	player.play_anim("walk")

func _on_next_transitions():
	if player.terrain_at_feet() == player.Terrain.DEEP:
		transition.emit("Swim")
		return
	if not GameInputEvents.is_movement_input():
		transition.emit("Idle")
		return
	if GameInputEvents.use_tool_input():
		var state = player.tool_state_name()
		if state != "":
			transition.emit(state)
			return
	if GameInputEvents.hold_tool_input() and not GameInputEvents.use_tool_input() \
			and not player.is_ranged_tool():
		transition.emit("Block")
