class_name InteractableComponent
extends Area2D

## Proximity trigger for world interactables (hut doors, later: shrine
## rites, NPC talk ranges). Fires as the player enters/leaves the area;
## the owner decides what "activated" means (open door, show prompt...).

signal interactable_activated
signal interactable_deactivated

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		interactable_activated.emit()

func _on_body_exited(body):
	if body.is_in_group("player"):
		interactable_deactivated.emit()
