extends CanvasLayer

## The war games: the village children play raiders-and-defenders in the
## meadow while the chieftain drills the horn calls for real (the troupe
## plays the bandits — typecast, and thriving). Three rounds; the horn does
## the talking through HornSignals, the children do the running, and the
## only UI is the hunter's prompt in the carved-wood style.
##
## Design guardrail (see DESIGN_NOTES): the children are never combatants.
## This training pays off in the raid as the EVACUATION — they learn the
## scatter call as a game so they can run it under fear.

signal finished(good_rounds)

const ROUNDS = [
	{"call": "rally", "prompt": "Tekem: 'Gather them to you first. The LONG call!'"},
	{"call": "attack", "prompt": "Tekem: 'Strawman raiders from the river! Three sharp — the CHARGE!'"},
	{"call": "scatter", "prompt": "Tekem: 'They are past the line! Send the little ones home — short, short, LONG!'"},
]

var round_index = 0
var good_rounds = 0
var done = false

@onready var prompt_label = $Prompt
@onready var result_label = $Result

func _ready():
	ToolManager.select_tool(DataTypes.Tools.HORN)
	var horn = HornSignals.new()
	horn.name = "Horn"
	add_child(horn)
	horn.signal_called.connect(_on_signal)
	prompt_label.text = ROUNDS[0]["prompt"]
	result_label.text = ""

func _on_signal(call_name):
	if done:
		return
	if call_name == ROUNDS[round_index]["call"]:
		good_rounds += 1
		result_label.text = "The children answer as one — shrieking, delighted, correct."
	else:
		result_label.text = "Half the children charge, half march home. One sits down in the stream."
	round_index += 1
	if round_index >= ROUNDS.size():
		_finish()
	else:
		prompt_label.text = ROUNDS[round_index]["prompt"]

func _finish():
	done = true
	GameState.set_var("war_games_done", 1)
	GameState.set_var("horn_signals_learned", good_rounds)
	GameState.set_var("war_games_started", 0)
	if good_rounds >= 2:
		GameState.set_var("children_trained", 1)
		GameState.adjust_var("village_favor", 1)
	finished.emit(good_rounds)
	queue_free()
