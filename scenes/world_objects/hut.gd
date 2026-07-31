extends Node2D

## Hut with a proximity door: opens (fades + stops blocking) when the player
## approaches, closes when they leave. Placeholder "animation" is a short
## fade tween; real door frames replace it when art lands.

@onready var door_sprite = $DoorSprite
@onready var door_blocker = $DoorBody/DoorShape

func _ready():
	$InteractableComponent.interactable_activated.connect(_open)
	$InteractableComponent.interactable_deactivated.connect(_close)

func _open():
	create_tween().tween_property(door_sprite, "modulate:a", 0.15, 0.2)
	door_blocker.set_deferred("disabled", true)

func _close():
	create_tween().tween_property(door_sprite, "modulate:a", 1.0, 0.2)
	door_blocker.set_deferred("disabled", false)
