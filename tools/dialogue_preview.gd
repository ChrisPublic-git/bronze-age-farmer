extends Control

## Dialogue preview harness (dev tool — lives in tools/, never shipped).
## Open this scene in the Godot editor and press Play-Scene (F6):
##   1. pick a conversation from the left list
##   2. pick which title to start from
##   3. set the hidden flags you want to preview (affinity, favor, events)
##   4. press Play — it re-reads the file fresh and runs it in the real
##      carved-wood balloon. Advance with Space or E.
## Edit the .dialogue file, press Play again — no need to launch the game
## or walk to the NPC.

const DIALOGUE_DIR := "res://dialogue"
const BALLOON := preload("res://scenes/ui/dialogue_balloon.tscn")
const RELATIONSHIP_FLAGS := [
	"village_favor", "nature_favor", "affinity_smith", "affinity_ulu",
	"affinity_fen", "affinity_lake", "affinity_troupe",
]

var _file_paths := []
var _selected_file := ""
var file_list: ItemList
var title_list: ItemList
var flag_spins := {}
var custom_name: LineEdit
var custom_value: SpinBox
var status: Label

func _ready():
	_build_ui()
	_refresh_files()

# ---------- testable logic (no UI) ----------

func scan_dialogue_files() -> Array:
	var out := []
	_scan(DIALOGUE_DIR, out)
	out.sort()
	return out

func _scan(dir_path: String, out: Array) -> void:
	var d = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var name = d.get_next()
	while name != "":
		var full = dir_path + "/" + name
		if d.current_is_dir() and not name.begins_with("."):
			_scan(full, out)
		elif name.ends_with(".dialogue"):
			out.append(full)
		name = d.get_next()
	d.list_dir_end()

func titles_in(path: String) -> Array:
	var out := ["start"]
	for line in FileAccess.get_file_as_string(path).split("\n"):
		var s = line.strip_edges()
		if s.begins_with("~"):
			var t = s.substr(1).strip_edges()
			if not out.has(t):
				out.append(t)
	return out

func build_resource(path: String):
	return DialogueManager.create_resource_from_text(FileAccess.get_file_as_string(path))

func apply_flags(flags: Dictionary) -> void:
	for key in flags:
		GameState.set_var(key, flags[key])

## Applies flags, re-reads the file, and plays it in the real balloon.
func play(path: String, title: String, flags: Dictionary) -> void:
	apply_flags(flags)
	var resource = build_resource(path)
	var balloon = BALLOON.instantiate()
	var layer := CanvasLayer.new()
	layer.layer = 10
	get_tree().root.add_child(layer)
	layer.add_child(balloon)
	balloon.start(resource, title)

# ---------- UI ----------

func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg = ColorRect.new()
	bg.color = Color("2a231a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var row = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 12)
	add_child(row)

	# conversations
	var files_col = _column(row, "Conversations")
	file_list = ItemList.new()
	file_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	file_list.custom_minimum_size = Vector2(240, 0)
	file_list.item_selected.connect(_on_file_selected)
	files_col.add_child(file_list)

	# titles
	var titles_col = _column(row, "Start from")
	title_list = ItemList.new()
	title_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	title_list.custom_minimum_size = Vector2(160, 0)
	titles_col.add_child(title_list)

	# preview state
	var flags_col = _column(row, "Preview state (hidden flags)")
	flags_col.custom_minimum_size = Vector2(260, 0)
	for flag in RELATIONSHIP_FLAGS:
		var line = HBoxContainer.new()
		var label = Label.new()
		label.text = flag
		label.custom_minimum_size = Vector2(150, 0)
		line.add_child(label)
		var spin = SpinBox.new()
		spin.min_value = -10
		spin.max_value = 30
		line.add_child(spin)
		flag_spins[flag] = spin
		flags_col.add_child(line)

	var custom_row = HBoxContainer.new()
	custom_name = LineEdit.new()
	custom_name.placeholder_text = "other flag name"
	custom_name.custom_minimum_size = Vector2(150, 0)
	custom_row.add_child(custom_name)
	custom_value = SpinBox.new()
	custom_value.min_value = -10
	custom_value.max_value = 30
	custom_row.add_child(custom_value)
	flags_col.add_child(custom_row)

	var buttons = HBoxContainer.new()
	var reset = Button.new()
	reset.text = "Reset flags"
	reset.pressed.connect(_on_reset)
	buttons.add_child(reset)
	var play_btn = Button.new()
	play_btn.text = "  ▶ Play  "
	play_btn.pressed.connect(_on_play)
	buttons.add_child(play_btn)
	flags_col.add_child(buttons)

	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.text = "Pick a conversation, set flags, press Play. Advance with Space/E."
	flags_col.add_child(status)

func _column(parent: Node, heading: String) -> VBoxContainer:
	var col = VBoxContainer.new()
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var label = Label.new()
	label.text = heading
	label.add_theme_color_override("font_color", Color("c9a84c"))
	col.add_child(label)
	parent.add_child(col)
	return col

func _refresh_files() -> void:
	_file_paths = scan_dialogue_files()
	file_list.clear()
	for path in _file_paths:
		file_list.add_item(path.replace("res://dialogue/", ""))

func _on_file_selected(index: int) -> void:
	_selected_file = _file_paths[index]
	title_list.clear()
	for t in titles_in(_selected_file):
		title_list.add_item(t)
	if title_list.item_count > 0:
		title_list.select(0)

func _gathered_flags() -> Dictionary:
	var flags := {}
	for flag in flag_spins:
		flags[flag] = int(flag_spins[flag].value)
	if custom_name.text.strip_edges() != "":
		flags[custom_name.text.strip_edges()] = int(custom_value.value)
	return flags

func _on_play() -> void:
	if _selected_file == "":
		status.text = "Pick a conversation first."
		return
	var title = "start"
	if title_list.is_anything_selected():
		title = title_list.get_item_text(title_list.get_selected_items()[0])
	play(_selected_file, title, _gathered_flags())
	status.text = "Playing %s  (from ~%s)" % [_selected_file.replace("res://dialogue/", ""), title]

func _on_reset() -> void:
	for flag in flag_spins:
		flag_spins[flag].value = 0
	custom_name.text = ""
	custom_value.value = 0
	status.text = "Flags reset to 0."
