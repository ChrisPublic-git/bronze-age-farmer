class_name DataTypes

## Shared enums for Bronze Age Farmer.
##
## Tool names are period-specific reskins of the reference architecture:
## - SICKLE replaces the generic harvest "axe" — Bronze Age grain (emmer,
##   einkorn, barley, flax) was cut with a curved bronze sickle, not a scythe.
## - TILL is an ard/hoe — breaking soil, no mouldboard plough yet.
## - BELLOWS and LOOM are "tools" so the forge and warp-weighted-loom
##   minigames route through the same HitComponent/tool-validation grammar
##   as everything else (Design Pillar: one input grammar for all tools).

enum Tools {
	NONE,
	AXE,
	TILL,
	WATER,
	SICKLE,
	BOW,
	SLING,
	NET,
	LOOM,
	BELLOWS,
	HORN,
	ATLATL,
}
