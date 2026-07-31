extends CanvasLayer

## Bellows minigame (brief: forge "hit X!!" loop). Diegetic per Pillar 2:
## the flame itself is the only feedback — it swells with every pump and
## starves as you rest. No bars, no timers on screen. Survive to the pour
## and the Smith casts your first bronze; let it die and you try again.

signal finished(success)

@export var duration = 8.0
@export var decay = 0.35
@export var pump_power = 0.22

var heat = 0.5
var elapsed = 0.0
var done = false

@onready var flame = $Flame

func _process(delta):
	if done:
		return
	elapsed += delta
	heat = clamp(heat - decay * delta, 0.0, 1.0)
	flame.scale = Vector2(0.4, 0.4) + Vector2(1.6, 1.6) * heat
	flame.modulate = Color(1.0, 0.5 + 0.45 * heat, 0.25 * heat)
	if heat <= 0.0:
		_finish(false)
	elif elapsed >= duration:
		_finish(true)

func _unhandled_input(event):
	if not done and event.is_action_pressed("hit"):
		get_viewport().set_input_as_handled()
		pump()

func pump():
	heat = clamp(heat + pump_power, 0.0, 1.0)

func _finish(success):
	done = true
	if success:
		GameState.set_var("forge_lit", 1)
		GameState.adjust_var("affinity_smith", 1)
		# first bronze: a cast sickle — the metal-ages ladder begins
		InventoryManager.add_item("bronze_sickle", 1)
	GameState.set_var("bellows_started", 0)
	finished.emit(success)
	queue_free()
