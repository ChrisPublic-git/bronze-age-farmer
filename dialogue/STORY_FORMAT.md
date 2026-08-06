# `.story` authoring format — write the movie script, deploy it mechanically

A screenplay-shaped source format for the branching story. You write `.story`
files; a converter turns each into a Dialogue Manager `.dialogue` file and
validates the flag dependency chain (seed-before-payoff) across the whole tree.

**Why it exists:** Dialogue Manager is already a screenplay (`Character: line`).
`.story` adds only what a movie script leaves out — *which chapter/NPC a scene
becomes*, *branch conditions*, *state changes*, and *seed→payoff links* — as a
tiny, unambiguous tag vocabulary. Nothing the engine can do is unexpressible;
every tag maps to exactly one `.dialogue` construct (see the table).

One `.story` file = one scene = one deployed `.dialogue` file. Keep the house
rule of one file per NPC per chapter (`elder_mara.story`).

---

## 1. Scene header (YAML front matter)

```yaml
---
scene:    elder_mara            # REQUIRED → output filename (elder_mara.dialogue)
chapter:  year1_winter          # REQUIRED → output folder; the deploy target.
                                #   Reorder a scene to another season by editing
                                #   THIS ONE LINE — no file move to forget.
speaker:  Elder Mara            # default speaker; bare lines use it
requires: [father_died]         # flags that must be SET before this scene runs
                                #   (precondition; validated against ordering)
reads:    [elder_blessing]      # flags this scene branches on (doc + validation)
seeds:    [tribute_men -> year1_spring]   # forward dependencies this scene plants
titles:   [start]               # entry points; `start` is implicit, list extras
---
```

`requires` / `reads` / `seeds` are the safety net for reordering: the validator
uses them to prove no scene reads or requires a flag before some earlier scene
sets it. `seeds: flag -> chapter` declares "I set this now, it pays off there."

---

## 2. Tag vocabulary

Blocks are **explicitly closed with `@end`** — never significant whitespace
(hand-written screenplays indent inconsistently; the converter emits the tabs).

### Speech & structure
| `.story` | → `.dialogue` | notes |
|---|---|---|
| `Elder Mara: line` | `Elder Mara: line` | any `Name: text` |
| `line` (no prefix) | `<speaker>: line` | uses header `speaker:` |
| `~ title` or `@title name` | `~ title` | declare a jump target |
| `// text` | *(dropped)* | authoring comment, stripped |
| `(she turns away)` | *(dropped)* | action/parenthetical, stripped |

### Branch on hidden state (flag READS)
| `.story` | → `.dialogue` |
|---|---|
| `@if flag` | `if GameState.get_var("flag") == 1` |
| `@if not flag` | `if GameState.get_var("flag") == 0` |
| `@if flag == N` / `>= N` / `> N` / `<= N` / `< N` | same compare on `get_var` |
| `@if have item N` | `if InventoryManager.count("item") >= N` |
| `@elif ...` | `elif ...` (same forms as `@if`) |
| `@else` | `else` |
| `@end` | *(closes the block; emits dedent)* |

### Change hidden state (flag WRITES) — used inside choices/branches
| `.story` | → `.dialogue` |
|---|---|
| `@set flag` | `do GameState.set_var("flag", 1)` |
| `@set flag = N` | `do GameState.set_var("flag", N)` |
| `@clear flag` | `do GameState.set_var("flag", 0)` |
| `@inc flag` / `@inc flag N` | `do GameState.adjust_var("flag", +1 / +N)` |
| `@dec flag N` | `do GameState.adjust_var("flag", -N)` |
| `@seed flag` | `do GameState.set_var("flag", 1)` **+ marks a forward dep** |
| `@give item N` | `do InventoryManager.add_item("item", N)` |
| `@take item N` | `do InventoryManager.remove_item("item", N)` |

`@inc`/`@dec` are the affinity & favor counters (`village_favor`,
`affinity_smith`, …). `@seed` is sugar for `@set` that also feeds the
seed→payoff validator; the same flag should appear in the header `seeds:` list.

### Player choices
```
@choices
> "I know the granary count."
    @inc village_favor
    @set elder_blessing
    Elder Mara: ...He taught you the numbers, at least.
    @endscene
> "The elders should manage the stores." @if have tin 5     // inline gate
    @set elder_blessing
    Elder Mara: Careful.
    @endscene
@end
```
| `.story` | → `.dialogue` |
|---|---|
| `@choices` … `@end` | *(groups the response list)* |
| `> "text"` | `- "text"` |
| `> "text" @if <cond>` | `- "text" [if <cond> /]` (closing ` /]` auto-emitted) |
| a `>` body | tab-indented lines under that response |

A choice body runs until the next `>` or the group's `@end`.

### Flow
| `.story` | → `.dialogue` |
|---|---|
| `@goto title` | `=> title` (jump within file) |
| `@endscene` | `=> END` |

### Escape hatches (for DM constructs the tags don't model)
Lossless fallbacks so *any* Dialogue Manager construct can be expressed. The
reverse compiler (`tools/story_decompile.gd`) emits these automatically; you'll
mostly meet them in already-converted scenes.
| `.story` | → `.dialogue` | when |
|---|---|---|
| `@do <expr>` | `do <expr>` verbatim | a mutation beyond set/adjust/inventory |
| `@raw <line>` | `<line>` verbatim | anything else, e.g. DM `% random-line` gossip |
| `@if expr: <raw>` | `if <raw>` verbatim | compound conditions (`and`/`or`), `count == 0`, etc. |

`@if expr:` still block-structures normally (`@elif`/`@else`/`@end`), and flags
inside a raw expr are still picked up as reads for validation.

### Chapters vs. buckets
`chapter:` is normally a season (`year1_winter` … `year3_fall`, the timeline
order the validator uses). The special bucket **`ambient`** routes to
`dialogue/ambient/` and is treated as *always-available* — its reads are never
"payoff before seed" (villagers gossip about whatever has happened).

---

## 3. Worked example (reproduces the current `elder_mara.dialogue`)

```
---
scene:   elder_mara
chapter: year1_winter
speaker: Elder Mara
reads:   [father_died, elder_blessing]
---

~ start

@if not father_died
    The chieftain is asking for you. Go to him. Nothing else matters tonight.
    @endscene
@end

So. Chieftain at eighteen. Your father led forty winters, and still the hunger found us twice.

@if elder_blessing
    The count, chieftain. Keep the count. Thaw is coming, and the river road with it.
    @endscene
@end

@choices
> "I know the granary count. A quarter full, twelve hearths, ninety days of frost left."
    @inc village_favor
    @set elder_blessing
    ...He taught you the numbers, at least. Very well. The elders will not stand against you. Yet.
    One more thing, and hear it well. At first thaw the tribute men come down the river road. Have the count ready — they weigh honesty like tin.
    @endscene
> "Perhaps the elders should manage the stores until spring."
    @set elder_blessing
    Careful. Hand us the storehouse keys now, and you will knock at your own door forever after.
    @endscene
@end
```

> Note: the tribute-men line above is **text-only foreshadowing** — no flag is
> set, matching the shipped file (see the README's "cheap foreshadowing, no
> code"). Use `@seed`/`seeds:` only when a later scene actually *reads* the flag.
> Example of a real seed: `@seed relocation_stance` in a Year 2 scene, declared
> `seeds: [relocation_stance -> year3_spring]`, paid off by a Year 3 `@if`.

---

## 4. Rules the converter/validator enforces

- **Seed before payoff.** For every `reads`/`requires` flag, some scene in an
  *earlier or equal* chapter (by `SEASON_ADVANCES` order in `game/game.gd`) must
  `@set`/`@seed` it — or it's set outside dialogue (a `.gd`, per `FLAGS.md`).
  A payoff ordered before its seed is a hard error, not a warning. This is the
  silent break that reordering scenes causes; the validator catches it at author
  time instead of in play.
- **Choice gates keep the ` /]`.** `> "..." @if ...` always emits the closing
  ` /]`; a bare `[if ...]` is silently treated as literal text by DM 3.10.
- **Jumps resolve.** Every `@goto` targets a declared `~ title` in the file.
- **Flags are lowercase snake_case ints.** No new visible meters — ever.
- Flags set in `.gd` (minigames, chapters) are legal seed sources; the validator
  reads them from the existing `tools/lint_dialogue.gd` flag map.

Author flow: write `.story` → run converter → run `tools/lint_dialogue.gd` on the
generated `.dialogue` → test in the Dialogue Manager tab. The converter is the
only thing that writes `.dialogue`; don't hand-edit generated files.

**Validate without writing** (pre-commit guard): add `-- --check` to the
converter run. It parses and validates the whole `story/` tree — including
seed-before-payoff ordering — but writes no `.dialogue` files, and exits non-zero
on any error.

```
Godot --headless --path <abs> -s tools/story_compile.gd -- --check
```
