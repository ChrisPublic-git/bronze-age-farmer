extends NodeState

@onready var player = owner

func _on_physics_process(_delta):
	var direction = GameInputEvents.movement_input()
	if direction != Vector2.ZERO:
		player.player_direction = direction
	# hunger shows in the legs (Hunger.speed_factor), never on screen
	player.velocity = direction * player.SPEED * Hunger.speed_factor()
	player.move_and_slide()
	player.play_anim("walk")

func _on_next_transitions():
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
