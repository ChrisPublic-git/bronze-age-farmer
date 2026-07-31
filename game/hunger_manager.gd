extends Node

## Hidden hunger (Pillars 1 & 3: NO meters, scarcity as pressure). Satiety
## burns off across a working day; calories recover slowly and only while
## fed. Nothing is displayed — the world shows it instead: your legs slow,
## and a hollow dawn gets narrated at the hearth.
##
## The village meal happens at dawn, from the stores: raw grain first
## (because it spoils), keeping-grain after. Every third day one raw
## measure turns — preservation is strategy, not flavor (drying rack is
## the counter-move).

signal hungry_morning

const MEAL_FOODS = ["emmer", "dried_emmer"]
const SPOIL_INTERVAL = 3

var satiety = 0.8
var calories = 0.8
var days_since_spoil = 0

var _last_abs_minute = -1

func _ready():
	DayNightCycle.time_tick.connect(_on_tick)
	DayNightCycle.time_tick_day.connect(_on_day)
	# anchor to the clock NOW — a lazy first-tick anchor would swallow the
	# whole first lump advance as zero elapsed time
	_last_abs_minute = DayNightCycle.day * 1440 + int(DayNightCycle.total_minutes)

## Decays by ELAPSED minutes (time_tick can arrive in lumps when the clock
## jumps — sleep, tests, festivals).
func _on_tick(day, hour, minute):
	var abs_minute = day * 1440 + hour * 60 + minute
	if _last_abs_minute < 0:
		_last_abs_minute = abs_minute
	var elapsed = max(abs_minute - _last_abs_minute, 0)
	_last_abs_minute = abs_minute
	satiety = max(satiety - elapsed / 1440.0, 0.0)
	if satiety <= 0.0:
		calories = max(calories - elapsed * 0.5 / 1440.0, 0.0)
	elif satiety > 0.5:
		calories = min(calories + elapsed * 0.25 / 1440.0, 1.0)

func _on_day(_day):
	# dawn meal first — eat it before it can turn
	var fed = false
	for food in MEAL_FOODS:
		if InventoryManager.remove_item(food, 1):
			fed = true
			break
	if fed:
		eat()
	else:
		hungry_morning.emit()
	# then the larder count: raw grain turns on the third day
	days_since_spoil += 1
	if days_since_spoil >= SPOIL_INTERVAL and InventoryManager.count("emmer") > 0:
		days_since_spoil = 0
		InventoryManager.remove_item("emmer", 1)

func eat():
	satiety = min(satiety + 0.6, 1.0)
	calories = min(calories + 0.3, 1.0)

## Read by movement — hunger shows in the legs, never on screen.
func speed_factor():
	if calories < 0.15:
		return 0.65
	if satiety <= 0.0:
		return 0.8
	return 1.0
