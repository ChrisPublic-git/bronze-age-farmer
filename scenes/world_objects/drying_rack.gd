extends StaticBody2D

## Drying rack — first rung of the preservation layer. Interact with grain
## in hand to hang up to three measures at a time; dried grain is the
## keeping-kind (spoilage arrives with the calorie system; this is its
## intake side). Same interact grammar as villagers, balloon defers.

const BATCH = 3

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
	var amount = mini(InventoryManager.count("emmer"), BATCH)
	if amount < 1:
		return
	get_viewport().set_input_as_handled()
	InventoryManager.remove_item("emmer", amount)
	InventoryManager.add_item("dried_emmer", amount)
	GameState.set_var("dried_any", 1)
