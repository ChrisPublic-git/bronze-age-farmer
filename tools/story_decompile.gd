extends SceneTree

## Reverse compiler: .dialogue -> .story (see dialogue/STORY_FORMAT.md).
##
## Regenerates screenplay-shaped .story sources from the shipped hand-authored
## Dialogue Manager files, so the whole existing story tree lives in the format
## we author in going forward. Output is MECHANICAL, never paraphrased: it
## inverts exactly the forward mapping, and falls back to raw escapes
## (@do / @raw / `@if expr:`) for anything the tag vocabulary doesn't model, so
## a subsequent forward compile reproduces the original .dialogue byte-for-byte.
## (Verify with: -s tools/story_compile.gd  then  git diff dialogue/.)
##
## Run:  Godot --headless --path <abs> -s tools/story_decompile.gd
## Writes res://story/<chapter>/<scene>.story for every res://dialogue/**/*.dialogue.

const DIALOGUE_ROOT := "res://dialogue"
const STORY_ROOT := "res://story"

var re_speaker: RegEx    # ^Name: text
var re_getvar: RegEx
var re_gv_cmp: RegEx     # get_var("f") OP N
var re_count_cmp: RegEx  # count("i") OP N
var re_setvar: RegEx
var re_adjust: RegEx
var re_add: RegEx
var re_remove: RegEx

var files := 0

func _init():
	re_speaker = RegEx.create_from_string("^([A-Z][A-Za-z \\-']{0,23}):\\s")
	re_getvar = RegEx.create_from_string('get_var\\(\\s*"([^"]+)"')
	re_gv_cmp = RegEx.create_from_string('get_var\\(\\s*"([^"]+)"\\s*\\)\\s*(==|>=|<=|!=|>|<)\\s*(-?[0-9]+)')
	re_count_cmp = RegEx.create_from_string('count\\(\\s*"([^"]+)"\\s*\\)\\s*(==|>=|<=|!=|>|<)\\s*(-?[0-9]+)')
	re_setvar = RegEx.create_from_string('set_var\\(\\s*"([^"]+)"\\s*,\\s*(-?[0-9]+)\\s*\\)')
	re_adjust = RegEx.create_from_string('adjust_var\\(\\s*"([^"]+)"\\s*,\\s*(-?[0-9]+)\\s*\\)')
	re_add = RegEx.create_from_string('add_item\\(\\s*"([^"]+)"\\s*,\\s*([0-9]+)\\s*\\)')
	re_remove = RegEx.create_from_string('remove_item\\(\\s*"([^"]+)"\\s*,\\s*([0-9]+)\\s*\\)')

	var dfiles := []
	_collect(DIALOGUE_ROOT, dfiles)
	dfiles.sort()
	for f in dfiles:
		_decompile(f)

	print("\n=== STORY DECOMPILE ===")
	print("wrote %d .story file(s) under %s" % [files, STORY_ROOT])
	print("Verify: run tools/story_compile.gd, then `git diff dialogue/` (empty = faithful).\n")
	quit(0)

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
		elif name.ends_with(".dialogue"):
			out.append(full)
		name = d.get_next()
	d.list_dir_end()

func _decompile(path: String) -> void:
	var text = FileAccess.get_file_as_string(path)
	var lines = text.split("\n")
	var rel = path.replace(DIALOGUE_ROOT + "/", "")   # e.g. year1_winter/elder_mara.dialogue
	var slash = rel.rfind("/")
	var chapter = rel.substr(0, slash)
	var scene = rel.substr(slash + 1).replace(".dialogue", "")

	# --- pre-scan: dominant speaker + reads (for the header) ---
	var speaker_count := {}
	var reads := {}
	for raw in lines:
		var s = raw.strip_edges()
		var sm = re_speaker.search(s)
		if sm:
			var nm = sm.get_string(1)
			speaker_count[nm] = speaker_count.get(nm, 0) + 1
		for gm in re_getvar.search_all(s):
			reads[gm.get_string(1)] = true
	var dominant := ""
	var best = 0
	for nm in speaker_count.keys():
		if speaker_count[nm] > best:
			best = speaker_count[nm]
			dominant = nm

	# --- body pass ---
	var body := []
	var stack := []   # [{kind:"cond"|"choices", depth:int}]
	for raw in lines:
		if raw.strip_edges() == "":
			continue
		var ind = _indent_of(raw)
		var s = raw.strip_edges()

		# close any contexts whose scope ended at this line
		while not stack.is_empty():
			var top = stack.back()
			var d = top["depth"]
			if ind > d:
				break
			if top["kind"] == "cond" and ind == d and (s == "else" or s.begins_with("elif ")):
				break
			if top["kind"] == "choices" and ind == d and s.begins_with("- "):
				break
			stack.pop_back()
			body.append(_pad(stack.size()) + "@end")

		# handle the line
		if s.begins_with("if "):
			body.append(_pad(stack.size()) + "@if " + _inv_cond(s.substr(3)))
			stack.push_back({"kind": "cond", "depth": ind})
		elif s.begins_with("elif "):
			body.append(_pad(stack.size() - 1) + "@elif " + _inv_cond(s.substr(5)))
		elif s == "else":
			body.append(_pad(stack.size() - 1) + "@else")
		elif s.begins_with("- "):
			if stack.is_empty() or stack.back()["kind"] != "choices" or stack.back()["depth"] != ind:
				body.append(_pad(stack.size()) + "@choices")
				stack.push_back({"kind": "choices", "depth": ind})
			body.append(_pad(stack.size() - 1) + _inv_choice(s.substr(2)))
		elif s.begins_with("do "):
			body.append(_pad(stack.size()) + _inv_do(s.substr(3)))
		elif s.begins_with("=>"):
			var tgt = s.substr(2).strip_edges()
			body.append(_pad(stack.size()) + ("@endscene" if tgt == "END" else "@goto " + tgt))
		elif s.begins_with("~"):
			body.append(_pad(stack.size()) + s)
		elif s.begins_with("#"):
			body.append(_pad(stack.size()) + "@raw " + s)   # DM comment — keep verbatim
		else:
			body.append(_pad(stack.size()) + _inv_speech(s, dominant))

	while not stack.is_empty():
		stack.pop_back()
		body.append(_pad(stack.size()) + "@end")

	_write_story(chapter, scene, dominant, reads, body)

func _indent_of(raw: String) -> int:
	var n = 0
	while n < raw.length() and raw[n] == "\t":
		n += 1
	return n

func _pad(level: int) -> String:
	return "    ".repeat(max(level, 0))

# --------------------------------------------------------------- inversions
func _inv_cond(expr: String) -> String:
	var e = expr.strip_edges()
	# strip a trailing " /]" if this came from a choice gate (handled by caller)
	if e.find(" and ") != -1 or e.find(" or ") != -1:
		return "expr: " + e
	var cm = re_count_cmp.search(e)
	if cm and cm.get_string(2) == ">=":
		return "have %s %s" % [cm.get_string(1), cm.get_string(3)]
	var gm = re_gv_cmp.search(e)
	if gm:
		var flag = gm.get_string(1)
		var op = gm.get_string(2)
		var n = gm.get_string(3)
		if op == "==" and n == "0":
			return "not " + flag
		if op == "==" and n == "1":
			return flag
		if op == "==":
			return "%s == %s" % [flag, n]
		return "%s %s %s" % [flag, op, n]
	return "expr: " + e   # anything exotic: lossless raw escape

func _inv_do(expr: String) -> String:
	var e = expr.strip_edges()
	var m = re_setvar.search(e)
	if m:
		var flag = m.get_string(1)
		var v = m.get_string(2)
		if v == "0":
			return "@clear " + flag
		if v == "1":
			return "@set " + flag
		return "@set %s = %s" % [flag, v]
	m = re_adjust.search(e)
	if m:
		var flag2 = m.get_string(1)
		var n = int(m.get_string(2))
		if n >= 0:
			return "@inc " + flag2 if n == 1 else "@inc %s %d" % [flag2, n]
		return "@dec " + flag2 if n == -1 else "@dec %s %d" % [flag2, -n]
	m = re_add.search(e)
	if m:
		return "@give %s %s" % [m.get_string(1), m.get_string(2)]
	m = re_remove.search(e)
	if m:
		return "@take %s %s" % [m.get_string(1), m.get_string(2)]
	return "@do " + e   # unknown mutation: lossless raw escape

func _inv_choice(rest: String) -> String:
	var body = rest
	var cond = ""
	var mi = body.find("[if ")
	if mi != -1:
		var endp = body.find("/]")
		var rawc = body.substr(mi + 4, endp - (mi + 4)).strip_edges()
		cond = _inv_cond(rawc)
		body = body.substr(0, mi).strip_edges()
	var out = "> " + body
	if cond != "":
		out += " @if " + cond
	return out

func _inv_speech(s: String, dominant: String) -> String:
	var ci = s.find(": ")
	var sm = re_speaker.search(s)
	if sm and ci != -1:
		var name = s.substr(0, ci)
		var line = s.substr(ci + 2)
		# emit bare only if the dominant speaker AND the forward compiler would
		# treat the text as plain speech (not a tag / direction / comment / Name:).
		if name == dominant and _safe_bare(line):
			return line
		return "%s: %s" % [name, line]
	return "@raw " + s   # no speaker prefix — keep verbatim so it round-trips

# True when `text` as a bare .story line would compile back to itself: it must
# not trip any of the forward compiler's special line handlers.
func _safe_bare(text: String) -> bool:
	var t = text.strip_edges()
	if t == "" or t.begins_with("//") or t.begins_with("@") or t.begins_with(">") or t.begins_with("~"):
		return false
	if t.begins_with("(") and t.ends_with(")"):
		return false   # forward drops these as stage directions
	return re_speaker.search(t) == null   # would be read as an explicit Name:

func _write_story(chapter: String, scene: String, dominant: String, reads: Dictionary, body: Array) -> void:
	var dir = "%s/%s" % [STORY_ROOT, chapter]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var out := "---\n"
	out += "scene:   %s\n" % scene
	out += "chapter: %s\n" % chapter
	if dominant != "":
		out += "speaker: %s\n" % dominant
	if not reads.is_empty():
		var names = reads.keys()
		names.sort()
		out += "reads:   [%s]\n" % ", ".join(names)
	out += "---\n\n"
	out += "\n".join(body) + "\n"
	var f = FileAccess.open("%s/%s.story" % [dir, scene], FileAccess.WRITE)
	if f:
		f.store_string(out)
		files += 1
