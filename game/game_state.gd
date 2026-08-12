extends Node

## Hidden narrative/diplomacy state (Design Pillar 1: NO METERS — these
## values are internal only, never rendered as bars or numbers; they gate
## dialogue branches and event availability via Dialogue Manager conditions).

var vars = {
	"village_favor": 0,
	"nature_favor": 0,
	"affinity_ulu": 0,
	"affinity_smith": 0,
}

## Ambient wind (world units/sec) — drifts loosed projectiles sideways, so
## a longer shot is a less certain one. Transient weather, not saved state.
var wind := Vector2.ZERO

func get_var(var_name):
	return vars.get(var_name, 0)

func set_var(var_name, value):
	vars[var_name] = value

func adjust_var(var_name, amount):
	vars[var_name] = get_var(var_name) + amount

## Full reset for a brand-new game (title screen Begin, or the Play Again
## screen after the epilogue) — every hidden flag, and every other
## autoload's transient state, back to its boot-time default. Without this,
## re-entering the game within the same running process (no app restart)
## would resume mid-story: chapters set GameState.vars["chapter"] as they're
## entered, and get_var() has no notion of "unset".
func reset_for_new_game():
	vars = {}
	wind = Vector2.ZERO
	InventoryManager.replace_all({})
	ToolManager.select_tool(DataTypes.Tools.NONE)
	DayNightCycle.day = 0
	DayNightCycle.total_minutes = 8.0 * 60.0
	DayNightCycle.season_index = 0
	Hunger.satiety = 0.8
	Hunger.calories = 0.8
	Hunger.days_since_spoil = 0
	Weather.active = false
