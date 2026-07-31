extends NodeState

## Shared behavior for tool-use states (Chop/Till/Water are instances of
## this script with different exported tools; Fish/Forge/Bellows/Loom join
## as their systems come online). Plays the directional action animation
## with the HitComponent live for its duration, then returns to Idle.

@export var tool: DataTypes.Tools = DataTypes.Tools.NONE

@onready var player = owner

func _on_enter():
	player.velocity = Vector2.ZERO
	player.hit_component.current_tool = tool
	player.aim_hit_box()
	player.set_hit_active(true)
	player.play_anim("action", true)
	player.play_swing_sfx()

func _on_exit():
	player.set_hit_active(false)

func _on_next_transitions():
	if not player.sprite.is_playing():
		transition.emit("Idle")
