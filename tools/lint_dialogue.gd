extends SceneTree

## Dialogue authoring safety-net. Scans every .dialogue file (and the game
## scripts that share its flags) and reports the mistakes that otherwise
## fail SILENTLY:
##   - a choice condition written [if ...] without the required closing /]
##     (Dialogue Manager treats it as literal text and the choice always shows)
##   - a => jump to a title that doesn't exist in that file
##   - a story flag READ but never WRITTEN anywhere (almost always a typo)
##   - duplicate titles in one file
## Also writes dialogue/FLAGS.md — a living glossary of every story flag and
## where it's read/set — so you never have to remember flag names.
##
## Run:  Godot --headless --path <abs> -s tools/lint_dialogue.gd
## Exit code 0 = clean, 1 = errors found (handy for a pre-commit check).

const SCAN_DIRS := ["res://dialogue", "res://game", "res://scenes"]

var errors := 0
var warnings := 0
var reads := {}    # flag -> Array of "file:line"
var writes := {}   # flag -> Array of "file:line"
var speakers := {} # name -> true
var issues := []   # [severity, "file:line", message]

var re_flag: RegEx
var re_title: RegEx
var re_jump: RegEx
var re_speaker: RegEx

func _init():
	re_flag = RegEx.create_from_string('(get_var|set_var|adjust_var)\\(\\s*"([^"]+)"')
	re_title = RegEx.create_from_string('^~\\s*(\\S+)')
	re_jump = RegEx.create_from_string('=>\\s*(\\S+)')
	re_speaker = RegEx.create_from_string('^([A-Z][\\w \\-\']*?):\\s')

	var dialogue_files := []
	var all_files := []
	for dir in SCAN_DIRS:
		_collect(dir, all_files)
	for f in all_files:
		if f.ends_with(".dialogue"):
			dialogue_files.append(f)
			_scan_dialogue(f)
		elif f.ends_with(".gd"):
			_scan_flags_only(f)

	_check_unwritten_reads()
	_report(dialogue_files.size())
	_write_flags_doc()
	quit(1 if errors > 0 else 0)

func _collect(dir_path: String, out: Array) -> void:
	var d = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var name = d.get_next()
	while name != "":
		var full = dir_path + "/" + name
		if d.current_is_dir():
			if not name.begins_with("."):
				_collect(full, out)
		elif name.ends_with(".dialogue") or name.ends_with(".gd"):
			out.append(full)
		name = d.get_next()
	d.list_dir_end()

func _short(path: String) -> String:
	return path.replace("res://", "")

func _add(severity: String, where: String, msg: String) -> void:
	issues.append([severity, where, msg])
	if severity == "ERROR":
		errors += 1
	else:
		warnings += 1

func _record(map: Dictionary, flag: String, where: String) -> void:
	if not map.has(flag):
		map[flag] = []
	map[flag].append(where)

func _scan_flags_only(path: String) -> void:
	var text = FileAccess.get_file_as_string(path)
	var lines = text.split("\n")
	for i in lines.size():
		_scan_flags_in_line(lines[i], "%s:%d" % [_short(path), i + 1])

func _scan_flags_in_line(line: String, where: String) -> void:
	for m in re_flag.search_all(line):
		var kind = m.get_string(1)
		var flag = m.get_string(2)
		if kind == "get_var":
			_record(reads, flag, where)
		else:
			_record(writes, flag, where)

func _scan_dialogue(path: String) -> void:
	var text = FileAccess.get_file_as_string(path)
	var lines = text.split("\n")
	var titles := {}
	var jumps := []  # [line_no, target]

	for i in lines.size():
		var line = lines[i]
		var stripped = line.strip_edges()
		var where = "%s:%d" % [_short(path), i + 1]

		_scan_flags_in_line(line, where)

		# titles
		var tm = re_title.search(line)
		if tm:
			var t = tm.get_string(1)
			if titles.has(t):
				_add("ERROR", where, "duplicate title '~ %s' in this file" % t)
			titles[t] = true

		# jumps (collect; validated after titles are known)
		for jm in re_jump.search_all(line):
			var target = jm.get_string(1)
			jumps.append([where, target])

		# the silent-killer: a choice condition missing its closing /]
		if stripped.begins_with("- ") and stripped.find("[if ") != -1 and stripped.find("/]") == -1:
			_add("ERROR", where, "choice condition needs a closing ' /]' (Dialogue Manager treats [if ...] without it as literal text, so the choice always shows)")

		# speakers (Name: line), skipping DM syntax lines
		if not (stripped.begins_with("- ") or stripped.begins_with("~") or stripped.begins_with("=>") \
				or stripped.begins_with("if ") or stripped.begins_with("elif ") or stripped == "else:" \
				or stripped.begins_with("do ") or stripped.begins_with("#") or stripped.begins_with("[")):
			var sm = re_speaker.search(stripped)
			if sm:
				speakers[sm.get_string(1)] = true

	# validate jumps against this file's titles (START is always implicit)
	titles["END"] = true
	titles["start"] = true
	for j in jumps:
		if not titles.has(j[1]):
			_add("ERROR", j[0], "jump '=> %s' has no matching '~ %s' title in this file" % [j[1], j[1]])

## A flag read somewhere but never written anywhere is almost always a typo.
func _check_unwritten_reads() -> void:
	for flag in reads.keys():
		if not writes.has(flag):
			var first = reads[flag][0]
			_add("ERROR", first, "flag '%s' is READ but never SET anywhere — likely a typo (it will always read 0)" % flag)
	for flag in writes.keys():
		if not reads.has(flag):
			var first = writes[flag][0]
			_add("WARNING", first, "flag '%s' is SET but never READ — dead flag?" % flag)

func _report(dialogue_count: int) -> void:
	print("\n=== DIALOGUE LINT ===")
	print("scanned %d .dialogue files; %d flags in the story vocabulary" % [dialogue_count, reads.size() + _only_written_count()])
	var order = {"ERROR": 0, "WARNING": 1}
	issues.sort_custom(func(a, b): return order[a[0]] < order[b[0]])
	for issue in issues:
		print("  [%s] %s\n         %s" % [issue[0], issue[1], issue[2]])
	print("---")
	if errors == 0 and warnings == 0:
		print("clean — no issues found.")
	else:
		print("%d error(s), %d warning(s)." % [errors, warnings])
	print("wrote glossary -> dialogue/FLAGS.md\n")

func _only_written_count() -> int:
	var n = 0
	for flag in writes.keys():
		if not reads.has(flag):
			n += 1
	return n

func _write_flags_doc() -> void:
	var all_flags := {}
	for f in reads.keys():
		all_flags[f] = true
	for f in writes.keys():
		all_flags[f] = true
	var names = all_flags.keys()
	names.sort()

	var out := "# Story flags (auto-generated by tools/lint_dialogue.gd)\n\n"
	out += "Every hidden `GameState` flag the game reads or sets, and where. "
	out += "Regenerate after editing dialogue; never edit by hand.\n\n"
	out += "| flag | set in | read in |\n|---|---|---|\n"
	for name in names:
		var w = writes.get(name, [])
		var r = reads.get(name, [])
		out += "| `%s` | %s | %s |\n" % [name, _cell(w), _cell(r)]
	var file = FileAccess.open("res://dialogue/FLAGS.md", FileAccess.WRITE)
	if file:
		file.store_string(out)

func _cell(locations: Array) -> String:
	if locations.is_empty():
		return "—"
	if locations.size() <= 3:
		return ", ".join(locations)
	return "%s _(+%d more)_" % [", ".join(locations.slice(0, 3)), locations.size() - 3]
