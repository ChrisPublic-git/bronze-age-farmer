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
