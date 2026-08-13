extends Control

## Classic-RPG diegetic dialogue balloon (design amendment #5): bottom-
## anchored carved-wood box, name plate, optional portrait, typewriter
## reveal (Dialogue Manager's DialogueLabel), blinking continue indicator,
## vertical choice list. Branching/mutations run through GameState's hidden
## vars via DM condition syntax — never surfaced as meters.
##
## A Control, not its own CanvasLayer: a CanvasLayer created dynamically
## well after the first frame (on a timer, or an interact press) silently
## fails to render on the web export — it never gets included in the
## stretch-mode scale transform the browser canvas negotiates with the DOM
## asynchronously. game.tscn's "DialogueLayer" CanvasLayer exists from frame
## one instead, and every balloon is added as a child of it.
##
## Usage:
##   var balloon = preload("res://scenes/ui/dialogue_balloon.tscn").instantiate()
##   get_tree().get_first_node_in_group("dialogue_layer").add_child(balloon)
##   balloon.start(dialogue_resource, "start")

var resource
var dialogue_line
var waiting_for_input = false

## World position of who's speaking, so the camera can frame the midpoint
## between the player and them. Vector2.INF = no specific speaker (an
## auto-played scene), and the camera just leans in on the player.
var speaker_world_position := Vector2.INF

@onready var name_plate = $Box/NamePlate
@onready var portrait = $Box/Portrait
@onready var dialogue_label = $Box/DialogueLabel
@onready var indicator = $Box/Indicator
@onready var responses = $Box/Responses

func _ready():
	add_to_group("dialogue_balloon")
	indicator.visible = false
	responses.visible = false

func _process(_delta):
	if indicator.visible:
		indicator.modulate.a = 0.4 + 0.6 * abs(sin(Time.get_ticks_msec() / 250.0))

func start(dialogue_resource, title):
	resource = dialogue_resource
	_next(title)

func _next(key):
	dialogue_line = await DialogueManager.get_next_dialogue_line(resource, key)
	if dialogue_line == null:
		queue_free()
		return
	waiting_for_input = false
	indicator.visible = false
	responses.visible = false
	for child in responses.get_children():
		child.queue_free()

	name_plate.text = dialogue_line.character
	name_plate.visible = dialogue_line.character != ""
	dialogue_label.dialogue_line = dialogue_line
	dialogue_label.type_out()
	await dialogue_label.finished_typing

	if dialogue_line.responses.size() > 0:
		var first_button = null
		for response in dialogue_line.responses:
			# conditions gate availability; failed ones simply don't exist
			# in-world (no greyed-out teasers in a diegetic UI)
			if not response.is_allowed:
				continue
			var button = Button.new()
			button.text = response.text
			button.flat = true
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_color_override("font_color", Color("e8dcc0"))
			button.add_theme_font_size_override("font_size", 10)
			button.pressed.connect(_next.bind(response.next_id))
			responses.add_child(button)
			if first_button == null:
				first_button = button
		if first_button:
			responses.visible = true
			first_button.grab_focus()
		else:
			waiting_for_input = true
			indicator.visible = true
	else:
		waiting_for_input = true
		indicator.visible = true

func _unhandled_input(event):
	if waiting_for_input and (event.is_action_pressed("hit") or event.is_action_pressed("interact")):
		get_viewport().set_input_as_handled()
		_next(dialogue_line.next_id)
