extends StaticBody2D

## Talkable villager: opens their .dialogue file in the carved-wood balloon
## when the player presses interact within range. Dialogue is parsed from
## plain text at runtime so chapters ship as editable text files.

@export var dialogue_file = ""
@export var start_title = "start"

var player_near = false

func _ready():
	$InteractableComponent.interactable_activated.connect(_on_player_near)
	$InteractableComponent.interactable_deactivated.connect(_on_player_left)

func _on_player_near():
	player_near = true

func _on_player_left():
	player_near = false

func _unhandled_input(event):
	if player_near and event.is_action_pressed("interact"):
		if get_tree().get_first_node_in_group("dialogue_balloon"):
			return
		get_viewport().set_input_as_handled()
		open_dialogue()

## Everyone converses: villagers without a chapter part fall back to
## ambient small talk that reacts to world state.
const AMBIENT_FALLBACK = "res://dialogue/ambient/villager_small_talk.dialogue"

func open_dialogue():
	var path = dialogue_file if dialogue_file != "" else AMBIENT_FALLBACK
	var text = FileAccess.get_file_as_string(path)
	var resource = DialogueManager.create_resource_from_text(text)
	var balloon = preload("res://scenes/ui/dialogue_balloon.tscn").instantiate()
	get_tree().get_first_node_in_group("dialogue_layer").add_child(balloon)
	balloon.speaker_world_position = global_position  # let the camera frame us both
	balloon.start(resource, start_title)
