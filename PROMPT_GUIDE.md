# Bronze Age Farmer 2.0 — Art Generation Prompt Guide

Companion to `STYLE_BIBLE.md`. That doc captures *what the target looks
like*; this one is the set of ready-to-use prompts for actually generating
the character sprite roster, roundhouse asset kit, and interior mood art
with an image generator, plus the technical constraints so what comes back
is actually importable into the Godot project without rework.

**This guide produces prompts only.** Generating the images, importing them,
and wiring them into scenes are three separate follow-up sessions — one
asset group at a time, per the project's "one feature per session" rule.
Suggested order: characters → roundhouse kit → interiors (characters first
since they're the most reused and the highest-value visual upgrade).

## Before you generate anything: one open decision

The existing in-game placeholder sprites (`tools/gen_placeholder_player.gd`,
`tools/gen_placeholder_villagers.gd`) use a **flat, naturalistic-proportion
pixel style** ("Cainos palette" — muted tan/brown skin+tunic tones, slim
figures, explicitly *not* chibi). The 2.0 concept art is a **different
technique** — chunkier, more voxel/blocky-headed figures for characters,
and painterly/rendered isometric buildings for the roundhouse kit and
interior. Adopting the 2.0 look is a full style pivot, not just "finishing"
the current placeholders.

That's fine — it's clearly the intended direction — but it means the new
art won't drop in next to old placeholder pieces cleanly mid-transition.
Plan on replacing a whole category at once (all characters together, or all
buildings together) rather than mixing styles in the same scene.

## Global style anchor (prefix every prompt with this)

> Bronze Age subsistence village, circa 1200 BCE. Simple, rustic, enduring —
> muted and earthy, never bright or saturated. Palette: olive and moss
> green, tan/khaki, warm gray, ochre and rust brown, dark umber brown,
> blue-gray, near-black shadow. No neon, no pastel, no high-fantasy
> ornamentation, no modern materials. Ambient, slightly melancholy mood —
> quiet survival, not adventure-heroic. Clean readable silhouette at small
> size; the game renders these at a fraction of their native resolution.

## Technical constraints (so it imports cleanly)

- **Format:** PNG, transparent background, no baked drop shadow (Godot
  lighting/shadowing is applied in-engine).
- **World grid is 32×32px per tile** (`assets/tilesets/bronze_ground.tres`).
  Size building footprints as multiples of that so they line up with the
  existing ground tileset — e.g. a small roundhouse footprint should read
  as roughly 3×3 to 4×4 tiles (96–128px wide) at the scale it'll actually be
  placed in `game.tscn`.
- **Characters** need to slot next to the existing player at the same
  apparent height: current player frames are 32×32 cells
  (`tools/gen_placeholder_player.gd`), villagers ~22×30
  (`tools/gen_placeholder_villagers.gd`). Generate character art at a larger
  native resolution for quality (e.g. 512px tall) but keep proportions such
  that it downscales cleanly to roughly that footprint — don't generate
  ultra-detailed faces/hands that turn to mush at 30px tall.
- **View angle:** characters are near-front/three-quarter standing
  reference (matches the concept sheet), buildings and interiors are the
  isometric angle already used in the village/interior mockups. Don't mix
  angles within one category.
- One asset (or tightly-related group, like one building + its variants) per
  generation call — don't ask for a full sheet in one image if the
  generator tends to blend/duplicate figures.

## Part 1 — Character sprite roster

Each entry: `[global style anchor] + [character prompt] + full body,
standing, three-quarter view, plain transparent background, single
character only, pixel-art / low-poly-adjacent rendering, consistent art
style and proportions across the whole set`

| Character | Prompt specifics |
|---|---|
| Young Chieftain | Young adult man, spear in hand, dark blue-gray shoulder cloak with a round clasp, leather belt, dark trousers. Posture: upright, forward-looking. Traits to convey: leader, brave, aspiring. |
| Elder Mara | Elderly woman, white/grey hair, wooden staff, long blue-gray shawl over a paler underdress, slightly stooped. Traits to convey: wise, calm, a keeper of stories. |
| The Smith | Broad-built adult man, dark hair and beard, brown leather apron over a gray tunic, holding a hammer. Traits to convey: builder, strong, crafted work. |
| The Weaver | Adult woman, dark hair, olive-green dress, holding a woven basket of raw wool or grain. Traits to convey: patient, diligent, a creator. |
| The Bard | Adult figure, dark hair, blue-gray robe, holding a small lyre/harp. Traits to convey: observant, a rememberer of stories. |
| Trader Ea-Nasir | Adult man, beard, simple brimmed cap, tan/khaki traveling robe, holding a drawstring pouch of goods. Traits to convey: well-traveled, a negotiator. |
| Villager (F) | Adult woman, plain pale tunic, holding a small woven basket. Plain worker, unremarkable by design — reads as "part of the whole," not a named character. |
| Villager (M) | Adult man, plain brown tunic, holding a pitchfork. Same brief as Villager (F) — plain, steadfast, unremarkable. |

After all eight generate cleanly and hold a consistent style, the natural
follow-up (separate session, not part of this guide) is turning each into a
4-direction walk sheet matching the existing player-sheet convention
(idle/walk/action rows × down/up/side columns) — that's an animation task,
not a one-shot image generation, and likely needs a sprite artist pass or a
different tool than whatever produces the still reference art.

## Part 2 — Roundhouse asset kit

Prompt template: `[global style anchor] + [asset prompt] + isometric view,
game asset icon, plain transparent background, matches a consistent
architectural style across the full building set (wattle-and-daub walls,
thick thatched roofs)`

Group these into a handful of generation passes rather than one per item:

1. **Core buildings** — small roundhouse; large communal roundhouse/hall
   (central hearth visible through an open framed roof, ring of interior
   support posts); smithy hut (with a small anvil/forge detail at the
   doorway); weaver hut (loom visible at the doorway). Same roof/wall
   material and proportions across all four, differing only in size and the
   one identifying prop at the door.
2. **Vegetation/scenery set** — reed clusters (2–3 height variants), a
   couple of standalone trees matching the muted palette.
3. **Walkway/dock kit** — straight boardwalk section, corner/turn section,
   T-junction, round landing platform; a separate dock/landing variant of
   the same pieces at water's edge; a single canoe, side-on.
4. **Palisade/fence kit** — a tall sharpened-post palisade section, a
   shorter fence-rail section, a gate section — all matching post spacing
   so they tile edge-to-edge.
5. **Hearth + storage props** — an outdoor hearth (fire ring, tripod, two
   flanking benches); a small set of clay jars/baskets/storage props (4–6
   individual pieces, each usable standalone as a scatter prop).

Note the reference village layout mockup arranges these radially around a
central hall on a reed-fringed island with boardwalks connecting each hut —
useful as a *layout* reference when these pieces eventually get placed in
`game.tscn`, not something to regenerate as a single image.

## Part 3 — Interior mood art

Prompt: `[global style anchor] + roundhouse interior at night, isometric
cutaway view (roof removed, walls visible), circular wattle wall,
central stone-ringed hearth with a hanging cooking pot and rising smoke,
warm firelight as the only light source, sleeping pallet with furs along
one wall, hanging dried food/herbs, a few clay storage pots, plain
transparent or dark background`

One interior is enough to establish the mood target. If more get generated
later, keep the hearth-as-only-light-source rule consistent — that's what
gives the mockup its atmosphere, and it should hold for every interior
(smithy, weaver hut, hall) so they read as the same game.

## After generation: integration notes (future session)

- Land files under a clearly-separated folder so they don't collide with
  existing placeholders mid-transition, e.g. `assets/characters/v2/`,
  `assets/objects/roundhouse_kit/`, `assets/ui/interiors/`.
- Import settings: pixel-art assets want `filter = false` (nearest-neighbor,
  no blur) and mipmaps off, matching how the existing placeholder textures
  are configured — check `.import` files for the current tilesets/backdrop
  as the reference.
- Buildings replace the `_roundhouse()`-style CPU-drawn placeholders in the
  relevant `tools/gen_*.gd` scripts and the exterior/interior door-pair
  scenes wired in `game.gd` (see `DESIGN_NOTES.md` "Enterable buildings").
  Characters replace `player_sheet.png`/`villager.png` and need the
  `AnimatedSprite2D`/`NodeStateMachine` frame wiring re-checked against the
  new sheet layout.
- Re-run the relevant headless smoke tests after swapping any asset
  (`tests/*_smoke.tscn`) — they check wiring, not pixels, so a bad import
  path or missing `.import` file will surface immediately.
