# Tweaking the story & dialogue

## Where things live

| What | Where |
|---|---|
| All spoken lines, branches, choices | `dialogue/<yearN_season>/*.dialogue` (plain text) |
| Who appears in a chapter, where, which file they speak | `game/chapters/<chapter>.gd` |
| Every story flag / hidden stat | `GameState.vars` (one dictionary; saved automatically) |
| The dialogue box look | `scenes/ui/dialogue_balloon.tscn` |

**Hot reload:** villagers re-read their `.dialogue` file every time a
conversation opens — edit the file while the game is running, talk again,
see the new lines. No restart, no re-import.

**In-editor testing:** the Dialogue Manager tab (bottom of the Godot editor)
has syntax checking and a Test button that plays a conversation without
running the game.

**Starting a new NPC's lines?** Copy the annotated skeleton in
[TEMPLATE.md](TEMPLATE.md) — it shows every tag/marker in order plus the
code-side wiring and a pre-flight checklist.

## Syntax cheat sheet (Dialogue Manager 3.x)

```
~ start                                  # a title (entry point)
Smith: Spoken line.                      # Character: text
if GameState.get_var("village_favor") > 0
	Smith: Warmer line.                  # (tabs for nesting)
else
	Smith: Colder line.
- A choice the player can pick           # response list
	Smith: Reaction to that choice.
	=> END
- Another choice [if InventoryManager.count("timber") >= 10 /]
	do InventoryManager.remove_item("timber", 10)   # mutation
	do GameState.set_var("smith_quest_done", 1)
	=> END
=> some_other_title                      # jump
```

- `if / elif / else` — read hidden state; never shown to the player.
- `do ...` — change state; runs the moment the line is reached.
- `[if ... /]` on a `- response` — the choice only appears when true.
  ⚠ The closing ` /]` is REQUIRED (DM 3.10 syntax); a plain `[if ...]` is
  silently treated as literal text and the choice always shows.
- `=> END` ends the conversation; `=> title` jumps within the file.

## House conventions

- One file per NPC per chapter (`smith_intro.dialogue`, `elder_mara.dialogue`).
- Flags are lowercase snake_case ints in GameState: `0/1` for events
  (`father_died`, `smith_quest_done`), counters for affinities
  (`affinity_smith`, `village_favor`). Never displayed as meters.
- Seed future beats in dialogue early (Mara's tribute warning, the Smith's
  Ea-Nasir grumble) — cheap foreshadowing, no code.

## Check your work (the linter)

After editing dialogue, run the linter. It catches the mistakes that fail
SILENTLY and prints exactly the file + line:

```
/Applications/GODOT/Godot.app/Contents/MacOS/Godot --headless \
  --path "/Volumes/The Boneyard/GODOT_projects/BronzeAgeFarmer" \
  -s tools/lint_dialogue.gd
```

It flags:
- a choice condition written `[if ...]` without the closing ` /]`
- a `=> jump` to a title that doesn't exist in that file
- a flag READ but never SET anywhere (a typo — it would always read 0)
- (warnings) flags SET but never READ, and duplicate titles

It also rewrites **`dialogue/FLAGS.md`** — a glossary of every story flag and
where it's set/read. Check there when you can't remember a flag's name.
"SET but never READ" flags are often intentional (affinity counters and
`*_reckoning` flags set now, paid off by later content) — warnings, not errors.
