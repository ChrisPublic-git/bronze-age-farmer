class_name HornSignals
extends Node

## The signal horn's ear. While the horn is the selected tool, the "hit"
## action is the mouthpiece: this node records blast lengths and gaps and
## classifies a call after ~half a second of silence:
##   one long blast          -> "rally"
##   three short blasts      -> "attack"
##   short, short, long      -> "scatter"
##   anything else           -> "muddled"
## Emits signal_called(call_name). The war games and (later) the militia
## broadcast both hang off this one signal — commands travel at the speed
## of sound, so listeners should range-check the caller.

signal signal_called(call_name)
signal blast_ended(duration)

const LONG_BLAST = 0.5
const GAP_TIMEOUT = 0.5

var blasts = []
var pressing = false
var press_time = 0.0
var silence = 0.0

func _process(delta):
	if ToolManager.selected_tool != DataTypes.Tools.HORN:
		return
	if Input.is_action_pressed("hit"):
		if not pressing:
			pressing = true
			press_time = 0.0
		press_time += delta
		silence = 0.0
	else:
		if pressing:
			pressing = false
			blasts.append(press_time)
			blast_ended.emit(press_time)
		if blasts.size() > 0:
			silence += delta
			if silence >= GAP_TIMEOUT:
				classify()

func classify():
	var pattern = ""
	for blast in blasts:
		pattern += "L" if blast >= LONG_BLAST else "S"
	blasts.clear()
	silence = 0.0
	match pattern:
		"L":
			signal_called.emit("rally")
		"SSS":
			signal_called.emit("attack")
		"SSL":
			signal_called.emit("scatter")
		_:
			signal_called.emit("muddled")
