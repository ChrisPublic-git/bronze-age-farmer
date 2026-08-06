extends SceneTree

## .story -> .dialogue compiler + seed/payoff validator.
##
## Reads every res://story/**/*.story (the screenplay-shaped source described in
## dialogue/STORY_FORMAT.md) and writes the matching Dialogue Manager file to
## res://dialogue/<chapter>/<scene>.dialogue. Then validates the flag dependency
## chain across the whole tree: no scene may READ or REQUIRE a flag that is first
## SET in a later chapter (the silent break that reordering scenes causes).
##
## Run:   Godot --headless --path <abs> -s tools/story_compile.gd
## Check: ... -s tools/story_compile.gd -- --check
##        Dry run: parse + validate the whole story/ tree but write NO .dialogue
##        files. Same exit code as a real run, so it drops straight into a
##        pre-commit hook to guard seed-before-payoff ordering.
## Exit: 0 = clean, 1 = errors (nothing written when structural errors exist in a
##       file; ordering errors are reported but non-fatal files still compile).
##
## Caveat: an explicit-speaker line is detected as `Name: text`. A spoken line
## with a mid-sentence colon in the first ~24 chars could be misread as a
## speaker — use an em dash there, or prefix the intended speaker explicitly.

# Season order — MUST mirror SEASON_ADVANCES in game/game.gd. If you reorder the
# seasons there, reorder here too (this is the yardstick for seed-before-payoff).
const CHAPTER_ORDER := [
	"year1_winter", "year1_spring", "year1_summer", "year1_fall",
	"year2_winter", "year2_spring", "year2_summer", "year2_fall",
	"year3_winter", "year3_spring", "year3_summer", "year3_fall",
]

# Non-season output buckets: scenes not tied to a season in the timeline. They
# are treated as always-available (their reads are never "payoff before seed").
const EXTRA_BUCKETS := ["ambient"]

const STORY_ROOT := "res://story"
const DIALOGUE_ROOT := "res://dialogue"
# Where non-.story code already writes flags (minigames, chapter scripts, and any
# still-hand-authored .dialogue). Such flags count as globally-available seeds.
const EXTERNAL_SCAN := ["res://game", "res://scenes", "res://dialogue"]

var errors := 0
var warnings := 0
var dry_run := false        # --check: validate only, write nothing
var written := 0            # count of .dialogue files actually written
var issues := []            # [severity, where, msg]
var re_extern_set: RegEx    # set_var/adjust_var in .gd / .dialogue
var re_getvar: RegEx        # get_var("flag") — for reads inside raw expr:

# Per-scene data, keyed by "chapter/scene"
var scenes := {}            # id -> {chapter, path, reads:{flag:line}, writes:{flag:line}, seeds:{flag:target}, requires:[flag]}
# flag -> smallest CHAPTER_ORDER index at which it is ever set (-1 = external/global)
var flag_first_set := {}

func _init():
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a == "--check" or a == "--dry-run":
			dry_run = true
	re_extern_set = RegEx.create_from_string('(set_var|adjust_var)\\(\\s*"([^"]+)"')
	re_getvar = RegEx.create_from_string('get_var\\(\\s*"([^"]+)"')

	var sources := []
	_collect(STORY_ROOT, sources)
	if sources.is_empty():
		print("no .story sources under %s — nothing to compile." % STORY_ROOT)
		quit(0)
		return

	_scan_external_flags()

	# Pass 1: parse + emit each scene, gathering reads/writes/seeds/requires.
	for src in sources:
		_compile_file(src)

	# Pass 2: whole-tree seed-before-payoff validation.
	_validate_ordering()

	_report(sources.size())
	quit(1 if errors > 0 else 0)

# ---------------------------------------------------------------- file walking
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
		elif name.ends_with(".story"):
			out.append(full)
		name = d.get_next()
	d.list_dir_end()

func _scan_external_flags() -> void:
	var files := []
	for dir in EXTERNAL_SCAN:
		_collect_ext(dir, files)
	for f in files:
		var text = FileAccess.get_file_as_string(f)
		var chap = _chapter_of_path(f)
		var idx = CHAPTER_ORDER.find(chap) if chap != "" else -1
		for m in re_extern_set.search_all(text):
			_note_first_set(m.get_string(2), idx)

func _collect_ext(dir_path: String, out: Array) -> void:
	var d = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var name = d.get_next()
	while name != "":
		var full = dir_path + "/" + name
		if d.current_is_dir():
			if not name.begins_with("."):
				_collect_ext(full, out)
		elif name.ends_with(".gd") or name.ends_with(".dialogue"):
			out.append(full)
		name = d.get_next()
	d.list_dir_end()

func _chapter_of_path(path: String) -> String:
	for c in CHAPTER_ORDER:
		if path.find(c) != -1:
			return c
	return ""

func _note_first_set(flag: String, idx: int) -> void:
	# -1 (external/global, no chapter) wins: available everywhere.
	if not flag_first_set.has(flag):
		flag_first_set[flag] = idx
	else:
		var cur = flag_first_set[flag]
		if idx == -1 or (cur != -1 and idx < cur):
			flag_first_set[flag] = idx

func _short(path: String) -> String:
	return path.replace("res://", "")

func _add(severity: String, where: String, msg: String) -> void:
	issues.append([severity, where, msg])
	if severity == "ERROR":
		errors += 1
	else:
		warnings += 1

# ---------------------------------------------------------------- compile one
func _compile_file(src: String) -> void:
	var text = FileAccess.get_file_as_string(src)
	var lines = text.split("\n")
	var short = _short(src)

	# --- front matter ---
	var header := {}
	var body_start := 0
	if lines.size() > 0 and lines[0].strip_edges() == "---":
		var j = 1
		while j < lines.size() and lines[j].strip_edges() != "---":
			_parse_header_line(lines[j], header)
			j += 1
		body_start = j + 1
	if not header.has("scene") or not header.has("chapter"):
		_add("ERROR", short, "front matter must set both 'scene:' and 'chapter:'")
		return
	var scene = header["scene"]
	var chapter = header["chapter"]
	var is_bucket := not CHAPTER_ORDER.has(chapter)
	if is_bucket and not EXTRA_BUCKETS.has(chapter):
		_add("ERROR", short, "chapter '%s' is not a known season or bucket" % chapter)
		return
	var speaker = header.get("speaker", "")

	var rec := {
		"chapter": chapter, "path": short, "bucket": is_bucket,
		"reads": {}, "writes": {}, "seeds": {}, "requires": [],
	}
	for f in header.get("requires", []):
		rec["requires"].append(f)
	for pair in header.get("seeds", []):
		rec["seeds"][pair[0]] = pair[1]  # flag -> target chapter

	# --- body ---
	var out_lines := []
	var indent := 0
	var stack := []             # [{type:"if"|"choices", at:int, in_choice:bool}]
	var ok := true

	for i in range(body_start, lines.size()):
		var raw = lines[i]
		var line = raw.strip_edges()
		var where = "%s:%d" % [short, i + 1]

		if line == "":
			continue  # source paragraph break — not emitted (DM ignores blanks)
		if line.begins_with("//") or (line.begins_with("(") and line.ends_with(")")):
			continue  # authoring comment / stage direction — dropped

		if line.begins_with("@"):
			var res = _handle_tag(line, where, rec, stack, indent, out_lines)
			if res == null:
				ok = false
				break
			indent = res
			continue

		if line.begins_with(">"):
			indent = _handle_choice(line, where, rec, stack, indent, out_lines)
			if indent < 0:
				ok = false
				break
			continue

		if line.begins_with("~"):
			out_lines.append("\t".repeat(indent) + line)
			continue

		# plain speech
		out_lines.append("\t".repeat(indent) + _speech(line, speaker))

	if not stack.is_empty() and ok:
		_add("ERROR", short, "%d unclosed block(s) — missing @end" % stack.size())
		ok = false

	if not ok:
		return

	var id = "%s/%s" % [chapter, scene]
	scenes[id] = rec
	# record every write's chapter as a potential first-set (-1 = global for buckets)
	var cidx = -1 if is_bucket else CHAPTER_ORDER.find(chapter)
	for flag in rec["writes"].keys():
		_note_first_set(flag, cidx)

	if not dry_run:
		_write_output(chapter, scene, out_lines)
		written += 1

func _parse_header_line(line: String, header: Dictionary) -> void:
	var t = line.strip_edges()
	if t == "" or t.begins_with("#"):
		return
	var c = t.find(":")
	if c == -1:
		return
	var key = t.substr(0, c).strip_edges()
	var val = t.substr(c + 1).strip_edges()
	# strip trailing inline comment
	var hash = val.find("#")
	if hash != -1:
		val = val.substr(0, hash).strip_edges()
	if key in ["reads", "requires", "titles", "seeds"]:
		var items = _parse_list(val)
		if key == "seeds":
			var pairs := []
			for it in items:
				var arrow = it.find("->")
				if arrow != -1:
					pairs.append([it.substr(0, arrow).strip_edges(), it.substr(arrow + 2).strip_edges()])
				else:
					pairs.append([it.strip_edges(), ""])
			header["seeds"] = pairs
		else:
			header[key] = items
	else:
		header[key] = val

func _parse_list(val: String) -> Array:
	var s = val.strip_edges()
	if s.begins_with("["):
		s = s.substr(1)
	if s.ends_with("]"):
		s = s.substr(0, s.length() - 1)
	var out := []
	for part in s.split(","):
		var p = part.strip_edges()
		if p != "":
			out.append(p)
	return out

# ------------------------------------------------------------------ tag emit
# Returns new indent, or null on a structural error.
func _handle_tag(line: String, where: String, rec: Dictionary, stack: Array, indent: int, out: Array):
	var sp = line.find(" ")
	var tag = line.substr(0, sp) if sp != -1 else line
	var rest = line.substr(sp + 1).strip_edges() if sp != -1 else ""

	match tag:
		"@if":
			out.append("\t".repeat(indent) + "if " + _cond(rest, rec, where))
			stack.push_back({"type": "if", "at": indent})
			return indent + 1
		"@elif":
			if stack.is_empty() or stack.back()["type"] != "if":
				_add("ERROR", where, "@elif without an open @if")
				return null
			var at = stack.back()["at"]
			out.append("\t".repeat(at) + "elif " + _cond(rest, rec, where))
			return at + 1
		"@else":
			if stack.is_empty() or stack.back()["type"] != "if":
				_add("ERROR", where, "@else without an open @if")
				return null
			var at2 = stack.back()["at"]
			out.append("\t".repeat(at2) + "else")
			return at2 + 1
		"@choices":
			stack.push_back({"type": "choices", "at": indent, "in_choice": false})
			return indent  # responses emit at this indent
		"@end":
			if stack.is_empty():
				_add("ERROR", where, "@end without an open block")
				return null
			var frame = stack.pop_back()
			return frame["at"]
		"@title":
			out.append("\t".repeat(indent) + "~ " + rest)
			return indent
		"@goto":
			out.append("\t".repeat(indent) + "=> " + rest)
			return indent
		"@endscene":
			out.append("\t".repeat(indent) + "=> END")
			return indent
		"@do":  # raw escape: emit a verbatim `do <rest>` (any GDScript mutation)
			for m in re_getvar.search_all(rest):
				pass  # do-lines don't read for ordering; nothing to record
			out.append("\t".repeat(indent) + "do " + rest)
			return indent
		"@raw":  # raw escape: emit `rest` verbatim at the current indent
			out.append("\t".repeat(indent) + rest)
			return indent
		"@set", "@clear", "@inc", "@dec", "@seed", "@give", "@take":
			var mut = _mutation(tag, rest, rec, where)
			if mut == "":
				return null
			out.append("\t".repeat(indent) + "do " + mut)
			return indent
		_:
			_add("ERROR", where, "unknown tag '%s'" % tag)
			return null

# Returns new indent, or -1 on error.
func _handle_choice(line: String, where: String, rec: Dictionary, stack: Array, indent: int, out: Array) -> int:
	if stack.is_empty() or stack.back()["type"] != "choices":
		_add("ERROR", where, "'>' choice outside a @choices block")
		return -1
	var frame = stack.back()
	if frame["in_choice"]:
		indent = frame["at"]  # close previous choice body
	var rest = line.substr(1).strip_edges()
	var cond = ""
	var g = rest.find(" @if ")
	if g != -1:
		cond = rest.substr(g + 5).strip_edges()
		rest = rest.substr(0, g).strip_edges()
	var text = "- " + rest
	if cond != "":
		text += " [if " + _cond(cond, rec, where) + " /]"
	out.append("\t".repeat(frame["at"]) + text)
	frame["in_choice"] = true
	return frame["at"] + 1

# -------------------------------------------------------------- translation
func _cond(expr: String, rec: Dictionary, where: String) -> String:
	if expr.begins_with("expr:"):  # raw escape: verbatim DM condition
		var raw = expr.substr(5).strip_edges()
		for m in re_getvar.search_all(raw):
			_read(rec, m.get_string(1), where)
		return raw
	var parts = expr.split(" ", false)
	if parts.is_empty():
		_add("ERROR", where, "empty condition")
		return "true"
	if parts[0] == "not" and parts.size() >= 2:
		_read(rec, parts[1], where)
		return 'GameState.get_var("%s") == 0' % parts[1]
	if parts[0] == "have" and parts.size() >= 3:
		return 'InventoryManager.count("%s") >= %s' % [parts[1], parts[2]]
	if parts.size() >= 3 and parts[1] in ["==", "!=", ">=", "<=", ">", "<"]:
		_read(rec, parts[0], where)
		return 'GameState.get_var("%s") %s %s' % [parts[0], parts[1], parts[2]]
	_read(rec, parts[0], where)
	return 'GameState.get_var("%s") == 1' % parts[0]

func _mutation(tag: String, rest: String, rec: Dictionary, where: String) -> String:
	var parts = rest.split(" ", false)
	if parts.is_empty():
		_add("ERROR", where, "%s needs a flag/item" % tag)
		return ""
	var flag = parts[0]
	match tag:
		"@set":
			var val = "1"
			var eq = rest.find("=")
			if eq != -1:
				flag = rest.substr(0, eq).strip_edges()
				val = rest.substr(eq + 1).strip_edges()
			_write(rec, flag, where)
			return 'GameState.set_var("%s", %s)' % [flag, val]
		"@clear":
			_write(rec, flag, where)
			return 'GameState.set_var("%s", 0)' % flag
		"@seed":
			_write(rec, flag, where)
			rec["writes"][flag] = where
			if not rec["seeds"].has(flag):
				_add("WARNING", where, "@seed %s not declared in the header 'seeds:' list" % flag)
			return 'GameState.set_var("%s", 1)' % flag
		"@inc":
			var n = parts[1] if parts.size() >= 2 else "1"
			_write(rec, flag, where)
			return 'GameState.adjust_var("%s", %s)' % [flag, n]
		"@dec":
			var n2 = parts[1] if parts.size() >= 2 else "1"
			_write(rec, flag, where)
			return 'GameState.adjust_var("%s", -%s)' % [flag, n2]
		"@give":
			var gn = parts[1] if parts.size() >= 2 else "1"
			return 'InventoryManager.add_item("%s", %s)' % [flag, gn]
		"@take":
			var tn = parts[1] if parts.size() >= 2 else "1"
			return 'InventoryManager.remove_item("%s", %s)' % [flag, tn]
	return ""

func _speech(line: String, speaker: String) -> String:
	var re = RegEx.create_from_string("^([A-Z][A-Za-z \\-']{0,23}):\\s")
	if re.search(line):
		return line  # explicit Name: text
	if speaker == "":
		return line  # no default; emit verbatim
	return "%s: %s" % [speaker, line]

func _read(rec: Dictionary, flag: String, where: String) -> void:
	if not rec["reads"].has(flag):
		rec["reads"][flag] = where

func _write(rec: Dictionary, flag: String, where: String) -> void:
	if not rec["writes"].has(flag):
		rec["writes"][flag] = where

func _write_output(chapter: String, scene: String, out_lines: Array) -> void:
	var dir = "%s/%s" % [DIALOGUE_ROOT, chapter]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	# trim trailing blank lines
	while out_lines.size() > 0 and out_lines[out_lines.size() - 1] == "":
		out_lines.remove_at(out_lines.size() - 1)
	var path = "%s/%s.dialogue" % [dir, scene]
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_add("ERROR", "%s/%s" % [chapter, scene], "could not write %s" % path)
		return
	f.store_string("\n".join(out_lines) + "\n")

# ------------------------------------------------------- ordering validation
func _validate_ordering() -> void:
	for id in scenes.keys():
		var rec = scenes[id]
		# bucket scenes (e.g. ambient) are always-available: treat as after the
		# last season so their reads are never "payoff before seed".
		var cidx = CHAPTER_ORDER.size() if rec.get("bucket", false) else CHAPTER_ORDER.find(rec["chapter"])
		var needed := {}   # flag -> where (reads + requires)
		for flag in rec["reads"].keys():
			needed[flag] = rec["reads"][flag]
		for flag in rec["requires"]:
			if not needed.has(flag):
				needed[flag] = rec["path"] + " (requires)"
		for flag in needed.keys():
			if not flag_first_set.has(flag):
				_add("ERROR", needed[flag], "flag '%s' is read/required but never SET anywhere (typo? it will always read 0)" % flag)
				continue
			var set_idx = flag_first_set[flag]
			if set_idx != -1 and set_idx > cidx:
				_add("ERROR", needed[flag], "flag '%s' is read in %s but first SET later, in %s — payoff before its seed" % [flag, rec["chapter"], CHAPTER_ORDER[set_idx]])
		# header seed sanity: target should be same-or-later than this scene
		for flag in rec["seeds"].keys():
			var target = rec["seeds"][flag]
			if target != "" and CHAPTER_ORDER.has(target):
				if CHAPTER_ORDER.find(target) < cidx:
					_add("WARNING", rec["path"], "seed '%s -> %s' pays off before it is planted (%s)" % [flag, target, rec["chapter"]])
			if not rec["writes"].has(flag):
				_add("WARNING", rec["path"], "header declares seed '%s' but the body never sets it" % flag)

# ------------------------------------------------------------------- report
func _report(count: int) -> void:
	print("\n=== STORY %s ===" % ("CHECK (dry run)" if dry_run else "COMPILE"))
	if dry_run:
		print("validated %d .story scene(s) — no files written" % count)
	else:
		print("compiled %d .story scene(s) -> %s (%d file(s) written)" % [count, DIALOGUE_ROOT, written])
	var order = {"ERROR": 0, "WARNING": 1}
	issues.sort_custom(func(a, b): return order[a[0]] < order[b[0]])
	for issue in issues:
		print("  [%s] %s\n         %s" % [issue[0], issue[1], issue[2]])
	print("---")
	if errors == 0 and warnings == 0:
		print("clean — no issues.")
	else:
		print("%d error(s), %d warning(s)." % [errors, warnings])
	if not dry_run:
		print("Now run tools/lint_dialogue.gd on the generated .dialogue files.")
	print("")
