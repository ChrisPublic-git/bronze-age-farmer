class_name CollectibleComponent
extends Area2D

## Ground pickup (Timber, Flint, Clay, Reed, produce...). Detects the player
## body and emits `collected`, then removes the collectible scene.
## Phase 7 wires `collected` into the token-board inventory; until then the
## signal is the integration point and pickups simply vanish.

signal collected(collectible_name, quantity)

@export var collectible_name = "timber"
@export var quantity = 1

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		InventoryManager.add_item(collectible_name, quantity)
		collected.emit(collectible_name, quantity)
		if owner and owner != self:
			owner.queue_free()
		else:
			queue_free()
