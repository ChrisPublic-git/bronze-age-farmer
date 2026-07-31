extends CanvasLayer

## Harvest-festival offering rite (Design Pillar 6: festivals are
## mechanics). Diegetic timing game: the hearth fire breathes in a slow
## pulse — cast each of the three offerings as it leaps. Good throws build
## the blessing; hidden village_favor adds the village's own fervor. The
## blessing is real: harvest_blessing >= 2 grants +1 crop yield until the
## next festival (blessing_yield), and each good throw feeds nature_favor.

signal finished(good_throws)

const THROWS = 3
const GOOD_WINDOW = 0.75

var elapsed = 0.0
var throws_made = 0
var good_throws = 0
var done = false

@onready var flame = $Flame

func _process(delta):
	if done:
		return
	elapsed += delta
	var pulse = current_pulse()
	flame.scale = Vector2(0.5, 0.5) + Vector2(1.4, 1.4) * pulse
	flame.modulate = Color(1.0, 0.5 + 0.45 * pulse, 0.2 + 0.2 * pulse)

func current_pulse():
	return 0.5 + 0.5 * sin(elapsed * 3.0)

func _unhandled_input(event):
	if not done and event.is_action_pressed("hit"):
		get_viewport().set_input_as_handled()
		attempt_offering()

func attempt_offering():
	if done:
		return
	throws_made += 1
	if current_pulse() >= GOOD_WINDOW:
		good_throws += 1
	if throws_made >= THROWS:
		_finish()

func _finish():
	done = true
	var blessing = good_throws
	if GameState.get_var("village_favor") >= 2:
		blessing += 1
	GameState.set_var("harvest_blessing", blessing)
	GameState.adjust_var("nature_favor", good_throws)
	GameState.set_var("blessing_yield", 1 if blessing >= 2 else 0)
	GameState.set_var("festival_done", 1)
	GameState.set_var("festival_started", 0)
	finished.emit(good_throws)
	queue_free()
