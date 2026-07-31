extends CanvasLayer

## Diegetic token board (Design Pillar 2): clay counting-tokens on a wood
## strip — Bronze Age token accounting, not a modern HUD panel. Hidden when
## empty; one token + tally per item type.

const TOOL_TOKENS = {
	DataTypes.Tools.NONE: "tool_none",
	DataTypes.Tools.AXE: "tool_axe",
	DataTypes.Tools.TILL: "tool_till",
	DataTypes.Tools.WATER: "tool_water",
	DataTypes.Tools.SICKLE: "tool_sickle",
	DataTypes.Tools.HORN: "tool_horn",
}

@onready var board = $Board
@onready var tokens = $Board/Tokens
@onready var hand_slot = $Board/HandSlot

func _ready():
	InventoryManager.inventory_changed.connect(_refresh)
	ToolManager.tool_selected.connect(_update_hand)
	_refresh(InventoryManager.items)
	_update_hand(ToolManager.selected_tool)

## The hand slot: which tool is carried, shown as its own clay token.
func _update_hand(tool):
	var key = TOOL_TOKENS.get(tool, "tool_none")
	hand_slot.texture = load("res://assets/ui/placeholder/token_%s.png" % key)

func _refresh(items):
	for child in tokens.get_children():
		child.queue_free()
	for item_name in items:
		var slot = VBoxContainer.new()
		var icon = TextureRect.new()
		var token_path = "res://assets/ui/placeholder/token_%s.png" % item_name
		if not ResourceLoader.exists(token_path):
			token_path = "res://assets/ui/placeholder/token_generic.png"
		icon.texture = load(token_path)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		slot.add_child(icon)
		var tally = Label.new()
		tally.text = str(items[item_name])
		tally.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tally.add_theme_font_size_override("font_size", 8)
		tally.add_theme_color_override("font_color", Color("e8dcc0"))
		slot.add_child(tally)
		tokens.add_child(slot)
