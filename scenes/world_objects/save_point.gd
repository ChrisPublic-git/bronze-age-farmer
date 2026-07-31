extends StaticBody2D

## A kept fire — the save point (Pillar 7). Interact to bank the embers:
## the game saves HERE, and "here" is wherever you last banked, which is
## what makes save points variable rather than fixed. Feedback is a warm
## pulse of the stone, nothing more.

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
	SaveManager.save_game(global_position)
	GameState.set_var("last_saved_day", DayNightCycle.day)
	$Sprite.modulate = Color(1.4, 1.15, 0.7)
	create_tween().tween_property($Sprite, "modulate", Color.WHITE, 0.8)
