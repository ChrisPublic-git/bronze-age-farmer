# Bronze Age Farmer 2.0 — Style Bible

Reference captured 2026-08-18 from user-supplied concept art (pasted images,
no source files on disk). This is the target visual direction. Only the
**title screen** portion has been built against it so far — see below for
what's implemented vs. what's still just reference.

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
- Built as CPU-generated `Image` art (`tools/gen_title_scene_art.gd`,
  `tools/gen_title_art.gd`), per this project's placeholder-art convention —
  not imported bitmaps, since no source files were available.

## Character roster (reference only — not yet built)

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
