# Bronze Age Farmer 2.0 — Style Bible

Reference captured 2026-08-18 from user-supplied concept art (pasted images,
no source files on disk). This is the target visual direction, being rolled
out one asset group at a time (see each section below for implemented vs.
still-reference). Built so far: title screen, player sprite, NPC roster —
originally as procedural placeholders, then replaced same-day with final
ChatGPT-generated art from `BronzeAgeFarmer_ArtDrop` (produced via
`PROMPT_GUIDE.md`'s prompts, dropped into matching asset paths, no code
changes needed since dimensions matched exactly). Still reference only:
roundhouse kit, interiors, terrain, hearth effects — final art already
exists for these too (see "Unused ArtDrop assets" below) but isn't wired
into the project yet.

Tagline for the whole visual language: **"Simple. Rustic. Enduring."**
Palette: muted, earthy, melancholy — olive green, tan/khaki, warm gray,
ochre/rust, mid brown, dark brown, blue-gray, near-black. No saturated or
bright colors anywhere.

## Title screen (implemented)

`scenes/ui/title_screen.tscn` + `scenes/ui/play_again_screen.tscn` (shares
the same backdrop/button language). Composition, confirmed against the
"latest" mockup:
- Night valley at dusk, warm afterglow band low on the horizon fading into
  deep blue-black sky.
- A thatched roundhouse mid-ground with a glowing ember doorway and a wisp
  of smoke; two trees to one side; a standing stone with a small fence
  section on the other side.
- The Pleiades ("the Sisters") as a small crisp overlay cluster above the
  title card — the game's in-world celestial calendar, referenced directly
  in the footer line.
- Title card: dark translucent plate, serif-styled "BRONZE AGE FARMER",
  subtitle "a valley, three years".
- Buttons: Begin / Continue / Quit — carved-wood look, thin bordered box,
  brightens on focus/hover.
- Footer: "when the Sisters leave the sky, you plant."
- Final art: `assets/ui/placeholder/title_backdrop.png` (640×360) and
  `pleiades.png` (48×32), from `BronzeAgeFarmer_ArtDrop`. The earlier
  procedural version (`tools/gen_title_scene_art.gd`, `tools/gen_title_art.gd`)
  is kept in the repo but marked superseded — don't re-run it, it'll
  overwrite the final art with the old placeholder.

## Character roster

**Player sprite — final art.** `assets/characters/placeholder/player_sheet.png`
(256×96, same 8×3 grid as before: idle/walk/action/swim × down/up/side) is
now the ChatGPT-generated Young Chieftain — brown tunic, olive leggings,
blue-gray shoulder cloak, bronze brooch, spear, restrained cloak drag on
the walk frames. Dropped in at the exact existing dimensions, so
`tools/build_player_frames.gd` and the `NodeStateMachine` wiring needed no
changes. `tools/gen_placeholder_player.gd` (the earlier procedural version)
is kept but marked superseded. Verified via `tests/phase2_smoke` and
`tests/water_smoke` (both PASS).

**NPC roster — final art.** `assets/characters/placeholder/{villager,smith,
elder,weaver,bard,trader}.png` (22×30 each) are the ChatGPT-generated
versions, dropped in at matching dimensions — no code changes needed since
`game/game.gd` (Weaver), `game/chapters/year1_summer.gd` + `year2_winter.gd`
(Bard), and `game/chapters/year2_spring.gd` (Ea-Nasir) already pointed at
these paths from the earlier procedural-placeholder pass (which also
removed the old `Sprite.modulate` tint hacks — still gone, still correct).
`tools/gen_placeholder_villagers.gd` is kept but marked superseded.
Verified via `tests/weaver_smoke`, `tests/villager_homes_smoke`,
`tests/year1_summer_smoke`, `tests/year2_spring_smoke`,
`tests/year2_winter_smoke` — all PASS.

**Known mismatch to watch:** `villager.png` renders as a spear-and-cloak
figure close to the Young Chieftain's own look, not a plain unarmed worker.
`villager.png` is reused broadly across the game for one-off minor
characters that aren't the Weaver/Bard/Trader/Smith/Elder — the taxman,
healer, herald, envoy, village child, Ulu, and Tekem — so all of those now
render as a chieftain-lookalike, which reads oddly since the actual player
character already looks like that. Worth a dedicated plain-worker sprite
later if it bothers you in-game; not fixed here.

From "BRONZE AGE FARMER 2.0 — Character Concepts": small pixel-art figures,
simple silhouettes, one held prop each communicating their role.
- **Young Chieftain** — leader, brave, aspiring. Spear, shoulder wrap.
- **Elder Mara** — wise, calm, keeper of stories. Staff, grey hair, shawl.
  (Previously an unapproved pending name per project CLAUDE.md — confirmed
  by the user's own concept art, treat as approved now.)
- **The Smith** — builder, crafted, strong. Apron, hammer.
- **The Weaver** — patient, diligent, creator. Basket of wool/grain.
- **The Bard** — teller, observer, rememberer. Small lyre.
- **Trader Ea-Nasir** — traveler, negotiator, deal maker. Cap, coin/goods pouch.
- **Villager (F/M)** — worker, provider/steadfast, part of the whole. Basket
  / pitchfork.

## Roundhouse style kit (reference only — not yet built)

From "BRONZE AGE FARMER 2.0 — Roundhouse Style Kit": isometric pixel-art
building/prop set —
Small roundhouse, large communal roundhouse/hall (central hearth, ring of
posts), smithy hut, weaver hut, reed clusters, boardwalk/walkway pieces,
palisade/fence sections, dock/landing pieces, canoe, outdoor hearth (fire +
tripod + benches), clay jars/baskets/storage, tiny people example sprites.
Matches a village layout mockup: huts arranged around a central hall on a
reed-fringed island, boardwalks connecting them, a sheep pen, docked canoe.

An interior mockup (roundhouse at night, hearth-lit, beds/pelts/pots along
the curved wall) sets the mood target for indoor scenes.

## Wildlife (implemented — direct replacements)

A second, larger `BronzeAgeFarmer_ArtDrop` landed 2026-08-18, this time in
the correct project. Its 8 direct-replacement wildlife files matched
existing dimensions exactly, same drop-in pattern as the character art:
`assets/characters/placeholder/{bear_sheet,boar_sheet,boar_wild,deer,duck,
goat_sheet,hare,pheasant}.png`. No code changes — `game/wildlife.gd`
already pointed at these paths. `tools/gen_placeholder_npcs.gd` and
`tools/gen_wildlife_art.gd` are now fully superseded (header-commented);
`tools/gen_hunting_art.gd` is only partly superseded — its `_hare()`
is superseded, `_arrow()`/`_meat()` are still live. Verified via
`tests/phase10_smoke`, `tests/phase11_smoke`, `tests/barrier_smoke`,
`tests/water_smoke` — all PASS.

## Unused ArtDrop assets (final art exists, not wired in yet)

The same second drop also contains more final art without an existing
code path to slot into:
- `assets/effects/hearth_fire.png` / `hearth_smoke.png` — 8-frame 64×64
  loop each, plus a combined atlas.
- `assets/environment/buildings/` — 12 individual roundhouse-kit pieces
  (small/communal roundhouse, smithy, weaver hut, palisade, gate,
  boardwalk ×2, dock, canoe, outdoor hearth, granary) at 128×128, plus a
  4×3 atlas.
- `assets/environment/terrain/` — 24 individual ground/water/path/reed
  tiles at 64×64, plus a 6×4 atlas.
- `assets/characters/bard/` — a full performance set beyond the single
  static `bard.png` portrait: front/side idle, two front plucks, two side
  plucks, storytelling gesture, walking-with-lyre (`bard_performance_sheet.png`,
  4×2 grid of 32×32, plus the 8 frames individually). Nothing in the
  codebase currently plays Bard animations — he's a static `Sprite2D`, not
  an `AnimatedSprite2D` — so this needs an actual animation-state addition,
  not a file swap.
- `assets/characters/children/` — four children (older/younger, boy/girl),
  two-frame idle loops each (18×24), plus `child.png` as a convenience
  single-frame sprite and a combined atlas. No child NPC currently exists
  in any chapter — `village_child` (`game/chapters/year3_summer.gd`) reuses
  the generic adult `villager.png`. New content, not a replacement.
- New animals not currently in the game at all: sheep, chicken, village
  dog (`assets/characters/animals/`, each with static + 2-frame sheet).
  `game/wildlife.gd` doesn't spawn any of these species yet.

These would need actual wiring decisions (new TileSet entries, new scene
nodes, new `AnimatedSprite2D`/animation-state wiring, new wildlife spawn
entries) — treat each as its own future session, same as the roundhouse-kit
build-out was already scoped.

## Scope note

This is a full asset-pipeline direction for the whole game (character
sprites, building tileset, interiors) well beyond the current CPU-generated
placeholder art. Treat as a separate future initiative, one piece at a time
(e.g. "replace player sprite" or "build the roundhouse kit" as its own
session) rather than attempting it in one pass — see the project CLAUDE.md
"one feature per session" rule.

See `PROMPT_GUIDE.md` for the actual image-generation prompts for the
character roster, roundhouse kit, and interior mood art, plus the technical
constraints (grid size, view angle, format) needed for a clean import.
