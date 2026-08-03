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

const TEXT_COLOR = Color("e8dcc0")  # inked cream, matches the tally marks

@onready var board = $Board
@onready var tokens = $Board/Tokens
@onready var hand_slot = $Board/HandSlot

var hand_label: Label

func _ready():
	InventoryManager.inventory_changed.connect(_refresh)
	ToolManager.tool_selected.connect(_update_hand)
	_build_hand_label()
	_refresh(InventoryManager.items)
	_update_hand(ToolManager.selected_tool)

## A small carved name under the hand slot naming the tool in hand.
func _build_hand_label():
	hand_label = _board_text("", 6)
	hand_label.offset_left = -2.0
	hand_label.offset_top = 31.0
	hand_label.offset_right = 26.0
	hand_label.offset_bottom = 41.0
	hand_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board.add_child(hand_label)

## The hand slot: which tool is carried, shown as its own clay token + name.
func _update_hand(tool):
	var key = TOOL_TOKENS.get(tool, "tool_none")
	hand_slot.texture = load("res://assets/ui/placeholder/token_%s.png" % key)
	if hand_label:
		hand_label.text = "" if tool == DataTypes.Tools.NONE else key.trim_prefix("tool_").capitalize()

## A cream board-text Label at the given font size (shared styling).
func _board_text(text: String, size: int) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", TEXT_COLOR)
	return label

func _refresh(items):
	for child in tokens.get_children():
		child.queue_free()
	for item_name in items:
		var slot = VBoxContainer.new()
		slot.add_theme_constant_override("separation", 0)
		slot.alignment = BoxContainer.ALIGNMENT_CENTER
		var icon = TextureRect.new()
		var token_path = "res://assets/ui/placeholder/token_%s.png" % item_name
		if not ResourceLoader.exists(token_path):
			token_path = "res://assets/ui/placeholder/token_generic.png"
		icon.texture = load(token_path)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		slot.add_child(icon)
		# the goods named in text, with the running tally beside the name
		var name_label = _board_text("%s  %d" % [str(item_name).capitalize(), items[item_name]], 7)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.add_child(name_label)
		tokens.add_child(slot)
