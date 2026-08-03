extends NodeState

@onready var player = owner

func _on_enter():
	player.velocity = Vector2.ZERO
	player.play_anim("idle")

func _on_physics_process(_delta):
	player.velocity = Vector2.ZERO
	player.move_and_slide()

func _on_next_transitions():
	# shoved or spawned into deep water while standing still = start swimming
	if player.terrain_at_feet() == player.Terrain.DEEP:
		transition.emit("Swim")
		return
	GameInputEvents.movement_input()
	if GameInputEvents.is_movement_input():
		transition.emit("Walk")
		return
	if GameInputEvents.use_tool_input():
		var state = player.tool_state_name()
		if state != "":
			transition.emit(state)
			return
	# still held past the press frame = guard (press strikes, hold blocks) —
	# but ranged tools draw instead of guard, so they never reach here
	if GameInputEvents.hold_tool_input() and not GameInputEvents.use_tool_input() \
			and not player.is_ranged_tool():
		transition.emit("Block")
