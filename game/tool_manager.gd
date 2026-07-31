extends Node

## Autoload singleton tracking the currently selected tool.
## Selection UI arrives with the diegetic inventory in Phase 7; until then
## states/tests call select_tool() directly.

signal tool_selected(tool)

var selected_tool = DataTypes.Tools.NONE

func select_tool(tool):
	selected_tool = tool
	tool_selected.emit(selected_tool)

## Diegetic tool switching (one button cycles the hand). The horn joins the
## rotation only once the father's horn is actually carried.
func cycle_tool():
	var rotation = [
		DataTypes.Tools.NONE,
		DataTypes.Tools.AXE,
		DataTypes.Tools.TILL,
		DataTypes.Tools.WATER,
		DataTypes.Tools.SICKLE,
	]
	# ranged weapons join the hand as the hunting progression is acquired
	if InventoryManager.count("sling") > 0:
		rotation.append(DataTypes.Tools.SLING)
	if InventoryManager.count("bow") > 0:
		rotation.append(DataTypes.Tools.BOW)
	if InventoryManager.count("atlatl") > 0:
		rotation.append(DataTypes.Tools.ATLATL)
	if InventoryManager.count("signal_horn") > 0:
		rotation.append(DataTypes.Tools.HORN)
	var index = rotation.find(selected_tool)
	select_tool(rotation[(index + 1) % rotation.size()])
