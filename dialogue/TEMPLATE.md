# Chapter dialogue template

Copy the skeleton below into `dialogue/<yearN_season>/<npc>.dialogue`, then
strip the `# →` guide comments. Every tag/marker the game uses is shown once,
in the order it typically appears. Pair this with the cheat sheet in
[README.md](README.md) and the flag glossary in [FLAGS.md](FLAGS.md).

> This file is `.md`, not `.dialogue`, on purpose: the linter only parses
> `.dialogue`/`.gd`, so the placeholder flags here never pollute `FLAGS.md`.

---

## 1. The `.dialogue` skeleton (one NPC, one chapter)

```
# → File header comment: WHO speaks, WHEN in the story, and the beat it serves.
#   Lines starting with # are comments — never shown to the player.

~ start                                    # → REQUIRED entry point (a "title").

# --- ALREADY-DONE GUARD -------------------------------------------------
# → First branch: if this beat already happened, say the short repeat line
#   and bail. Keeps re-talks from re-running rewards.
if GameState.get_var("your_done_flag") == 1
	Speaker: Short line for when they talk to me again.
	=> END

# --- OPENING LINES ------------------------------------------------------
Speaker: Opening line. "Speaker:" must start with a capital; the exact
Speaker: spelling is the name shown in the balloon (e.g. Elder Mara, Smith).

# --- STATE-GATED VARIANT ------------------------------------------------
# → Read hidden state to change tone/offer. Tabs (not spaces) nest the body.
if GameState.get_var("village_favor") > 0
	Speaker: Warmer variant, plus the actual ask/offer.

	# --- CONDITIONAL CHOICE (needs an item) -----------------------------
	- Hand over the goods [if InventoryManager.count("timber") >= 10 /]
		do InventoryManager.remove_item("timber", 10)   # mutate inventory
		do GameState.set_var("your_done_flag", 1)        # mark beat done
		do GameState.adjust_var("affinity_speaker", 2)   # nudge hidden stat
		Speaker: Reaction to accepting.
		=> END
	# --- PLAIN CHOICE ---------------------------------------------------
	- Ask a question
		do GameState.adjust_var("affinity_speaker", 1)
		Speaker: Lore answer.
		=> END
	- Leave quietly
		=> END
elif GameState.get_var("some_other_flag") == 1
	Speaker: A middle-case variant.
	=> END
else
	Speaker: Cold variant — they haven't earned the offer yet.
	- Ask a question
		do GameState.adjust_var("affinity_speaker", 1)
		Speaker: Lore answer.
		=> END
	- Leave quietly
		=> END

# → Optional extra titles you can jump to with `=> more_lore`:
# ~ more_lore
# Speaker: A reusable side branch.
# => END
```

## 2. Marker reference — what each part is for

| Marker | Meaning | Notes |
|---|---|---|
| `# text` | Comment | Author-only, never shown. |
| `~ title` | **Entry point / jump target.** `~ start` is required. | One per branch you want to reach. |
| `Speaker: line` | A spoken line. | Capitalized name = balloon label. Keep names consistent (see pillars). |
| `if` / `elif` / `else` | **Read** hidden state; pick a branch. | Never shown. Nest the body with **tabs**. |
| `do ...` | **Change** state the moment the line is reached. | `set_var`, `adjust_var`, `add_item`, `remove_item`. |
| `- response` | A player choice (response list). | Indent its outcome one tab under it. |
| `[if COND /]` | Gate a choice — only shows when true. | ⚠ The closing ` /]` is **required**; `[if …]` is silently literal text. |
| `=> title` | Jump to another title in this file. | |
| `=> END` | End the conversation. | Every terminal branch needs one. |

## 3. Flag conventions (hidden state only — NO visible meters)

- Lowercase `snake_case` ints in `GameState`.
- Events: `0/1` — `set_var("beat_done", 1)`.
- Affinities / favor: counters — `adjust_var("affinity_smith", 2)`.
- **Set-and-read pairs:** a flag you `set_var` here should be read somewhere
  (this file, a later chapter, or a `.gd`) or the linter warns. Reading a flag
  nobody sets is an **error** (usually a typo).

## 4. Wire the NPC into the chapter (`game/chapters/<chapter>.gd`)

Spawning is code, not dialogue. Add to the chapter's `_spawn_cast()`:

```gdscript
var npc = VILLAGER.instantiate()
npc.name = "Speaker"
npc.dialogue_file = "res://dialogue/yearN_season/your_npc.dialogue"
npc.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
npc.position = Vector2(300, 240)
npc.add_to_group("chapter_cast")          # so it's cleaned up on season change
nature.add_child(npc)                      # nature = get_parent().get_node("Nature")
```

Set `GameState.set_var("chapter", "yearN_season")` in the chapter's `_ready()`,
and register the chapter in the season map in [game/game.gd](../game/game.gd).

## 5. Pre-flight checklist (before committing)

1. `~ start` exists; every terminal branch ends in `=> END`.
2. Every `=> title` points at a title that exists in the file.
3. Every conditional choice closes with ` /]`.
4. Speaker names match the balloon labels you intend.
5. Run the linter — it also rewrites `FLAGS.md`:

```bash
/Applications/GODOT/Godot.app/Contents/MacOS/Godot --headless \
  --path "/Volumes/The Boneyard/GODOT_projects/BronzeAgeFarmer" \
  -s tools/lint_dialogue.gd
```

6. If you added `class_name` scripts, `--import` before running tests.
