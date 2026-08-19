# Bronze Age Farmer — Design Notes

Running log of decisions made while translating the narrative bible into
concrete systems. Newest entries at the bottom of each section.

## Scope decisions (confirmed with user, 2026-07-15)

- **Project location:** standalone project at `GODOT_projects/BronzeAgeFarmer`,
  sibling to SunnyLand / Wizardland — not inside an existing repo.
- **Engine:** Godot **4.5** (the CLI installed on this machine), not the 4.3
  named in the brief. Everything in the build plan uses APIs that are the same
  in both. CLI: `/Applications/GODOT/Godot.app/Contents/MacOS/Godot`.
- **Platform/input:** desktop only for now; every input action gets both
  keyboard and gamepad bindings from day one so the unified combat grammar
  (press = hit, hold = block, hold-and-aim) works on both.
- **Save location:** `user://` (Godot default per-platform app-data dir),
  via custom Resources per Phase 7.

## Content boundaries (hard constraints — amended 2026-07-15)

- **No sexual content of any kind exists anywhere in this game, ever.**
- Narrative is organized as **Season Chapters** — Winter/Spring/Summer/Fall
  across 3 years, 12 chapters, written ONE chapter at a time in Phase 8.
- **Canonical ages (user decision 2026-07-16):** the protagonist is **18 at
  Year 1 Winter** and ~21 by Year 3 Summer. Ulu is his adult peer (18+ from
  first meeting). The earlier 14-start and its timeline-arithmetic problem
  are superseded. The "too young, untested" theme stays — he is the
  youngest chieftain the valley has known, not a child.
- Romance pacing is now a *narrative* choice, not a compliance gate: Ulu is
  friendship/alliance through Years 1–2, with a tasteful, non-sexual,
  dialogue-based courtship thread no earlier than Year 3 — earned slowly,
  matching the game's restrained tone. Family relationships are never
  romantic. (And regardless of ages: this game contains no sexual content,
  full stop.)
- Violence exists (Old Mr. Brown, ambush trails, the kingdom's threat) but is
  survival-framed and non-graphic, matching the muted, tactile tone.

## Dialogue system (Phase 7 spec, amended 2026-07-15)

- **Dialogue Manager addon**; all conversations as external `.dialogue`
  files under `dialogue/<yearN_season>/` (e.g. `dialogue/year1_winter/`),
  never embedded in GDScript.
- Custom classic-RPG balloon replacing the default: bottom-anchored bordered
  box, name plate, optional portrait, typewriter reveal, blinking continue
  indicator, vertical choice list — carved-wood/inked-icon diegetic styling.
- Branching via DM condition/mutation syntax on hidden state variables
  (`affinity_ulu`, `village_favor`, ...) — never surfaced as meters.

## Rendering & display (Phase 1)

- Forward+ renderer (Godot default; nothing written to project.godot).
- Base resolution 640x360; test window override 1280x720.
- Stretch: `viewport` / `keep` / `integer` for pixel-perfect scaling.
- Default texture filter: **Nearest** (crisp pixel art).

## Input map (Phase 1)

| Action | Keyboard | Mouse | Gamepad |
|---|---|---|---|
| `move_left/right/up/down` | WASD + arrows | — | left stick (axes 0/1) |
| `hit` | Space | Left click | bottom face button (A/Cross) |
| `interact` | E | — | left face button (X/Square) |

- `hit` is the *only* combat/tool input by design (Design Pillar: unified
  control grammar). Press = strike/use, hold = block/parry, hold-and-release =
  aim (bow/sling/atlatl). States interpret the hold, not separate actions.
- Physical keycodes are used so WASD works on non-QWERTY layouts.

## House style

- Plain GDScript with tabs, following the user's established style in their
  other Godot projects. One folder per entity, scene + script together.
- Exception to "no class_name": the Phase 2 reusable base classes
  (`NodeStateMachine`, `NodeState`, components) get `class_name` so scenes can
  reference them as node types — that's the point of them being base classes.
- Small, signal-driven, decoupled components (Hit/Hurt/Damage/Collectible
  pattern) over monolithic scripts.

## Art standard (Phase 3, user decision 2026-07-15)

- **Guiding standard: Cainos "Pixel Art Top Down — Basic" v1.2.3** (user's
  pick; "spectacular" — all future art must sit comfortably next to it).
  Concretely that means: **32×32 tiles**, muted olive/sage greens and cool
  stone greys, soft dark outlines, painterly cluster shading, restrained
  dithering, small warm accents (terracotta pots) — which happens to match
  the "beauty in scarcity" palette brief exactly.
- The pack covers environment only. Its "player" is a mascot block — **no
  usable character art**, so characters stay programmer-placeholder until a
  sheet matching these proportions/palette is found or commissioned.
- Pack gaps filled with generated placeholders in the same palette: water
  (animated) and tilled dirt (terrain blob), via `tools/gen_placeholder_art.gd`.
- Cainos slab/path tiles are *scatter* tiles by design (no terrain
  transitions); grass variants are painted randomly. Terrain-set autotiling
  is used for Tilled Dirt (16-tile MATCH_SIDES blob).
- License confirmation for all staged packs is tracked in CREDITS.md.

## Movement & depth systems (Phase 4, per user's technical direction)

- **Movement:** states set `velocity`, then call `move_and_slide()` with no
  arguments — never manual `position += velocity * delta` (skips collision).
  Player CharacterBody2D uses `motion_mode = Floating` (top-down, no gravity).
- **Y-sort structure:** Y-sort is OFF on the Game root (it would shuffle the
  ground TileMapLayers, which all sit at y=0). The **Nature TileMapLayer is
  the single shared sort parent** — player, NPCs, trees, and buildings all
  live under it, because Y-sort only compares siblings.
- **Ground-contact origin convention:** every sorted entity keeps its node
  origin at the feet/base; sprites are offset upward to compensate (player:
  `centered = false, offset = (-16, -30)`). Scene tiles use TileData
  y_sort_origin the same way.
- **Canopy reveal (built now, applied to trees in Phase 5):**
  `assets/shaders/canopy_reveal.gdshader` — smoothstep alpha fade around
  `player_world_position`, a **global shader uniform** registered in
  project.godot and written ONCE per frame by the player via
  `RenderingServer.global_shader_parameter_set()`. Never set per-tree
  shader params. Canopies are separate Sprite2Ds above the sort, trunks are
  the Y-sorted StaticBody2D that collides/chops.
- **Gotchas learned:** (1) hand-authored .tscn node-reference exports need
  `node_paths=PackedStringArray(...)` in the node header or the property
  silently loads as null; (2) NodeStateMachine defers initial-state entry
  until `owner.ready` because parents' @onready vars don't exist while
  children ready; (3) headless runs return null for shader globals — verify
  those in windowed runs.
- Placeholder player sheet (3 rows down/up/side × 6 cols idle/walk/action)
  is generated by `tools/gen_placeholder_player.gd`; SpriteFrames built by
  `tools/build_player_frames.gd`. Side row faces right, `flip_h` for left.

## NPCs & navigation (Phase 6)

- NPCs (goat, boar, bear) reuse the player's NodeStateMachine. Movement runs
  through **NavigationAgent2D avoidance**: states set `nav_agent.velocity`
  (desired), `velocity_computed` returns the safe velocity, and the NPC base
  applies it via move_and_slide() — same no-manual-position rule as the player.
- Wander targets come from `NavigationServer2D.map_get_random_point` inside
  the meadow NavigationRegion2D; Idle pauses are randomized per entry
  (1–3s). First-frames guard: if the nav map hasn't synced (iteration id 0),
  Wander finishes immediately and Idle retries.
- **Old Mr. Brown** (bear.gd extends npc.gd) layers a threat system on top:
  an 80px ThreatRange Area2D sets `threat_target`, Idle/Wander check it via
  `owner.get("threat_target")` (null on non-threat species), and Chase
  re-targets every 0.2s at higher speed. Harm-on-contact is deferred to the
  save-point failure system (Phase 7+), per "save points, not death".
- Known placeholder gap: the nav polygon is a plain meadow rectangle — tree
  bases/hut aren't carved out, so NPCs can path into them and slide around
  via collision. Carve obstacles (or bake at runtime) when real maps arrive.

## Phase 7 systems (decisions)

- **Autoload spine:** ToolManager, GameState (hidden vars), InventoryManager,
  DayNightCycle, SaveManager, DialogueManager. Seasons live INSIDE
  DayNightCycle (one time source; `season_changed` every 7 days, starts
  winter per the narrative). Both former open questions now resolved.
- **Dialogue Manager pinned at 3.10.1** (cloned 2026-07-16). Gotcha: the
  typewriter label script lives at
  `addons/dialogue_manager/nodes/dialogue_label/dialogue_label.gd`.
  Custom balloon: `scenes/ui/dialogue_balloon.tscn` (carved-wood, name
  plate, portrait slot, typewriter, blinking indicator, choice list).
  Conversations are `.dialogue` files under `dialogue/<yearN_season>/`;
  branching/mutations go through GameState hidden vars (no meters).
- **Save system:** SceneDataResource snapshot (time, season, inventory,
  hidden state, player pos, variable save point) + NodeDataResource per
  "persist_node" (crops implement save_data/apply_save). Failure states call
  SaveManager.respawn_at_save_point() — never a game-over screen.
- **Crops:** stage-per-day growth gated on watering; watering/harvest run
  through the normal tool grammar (Water jar / Sickle HurtComponents).
  Watered feedback is a subtle damp tint — deliberately not a status icon.
- **Diegetic inventory:** clay counting-tokens on a wood board (hidden when
  empty). Numeric tallies are carved-count style, not a meter; acceptable
  under Pillar 1 (quantities are diegetic bookkeeping, not hidden state).
- **Audio:** Music/SFX buses in default_bus_layout.tres; generated thump
  SFX through an AudioStreamRandomizer (pitch-varied) on player swings —
  the template for all future ambient/NPC audio.

## Phase 8 — chapter architecture (Year 1 Winter built)

- Chapters are self-contained orchestration nodes (`game/chapters/<id>.gd`);
  only the active season chapter loads. Each spawns its cast (villager
  scenes with per-NPC dialogue files), plays its opening beat, and leaves
  all persistent consequences in GameState hidden vars — so save/load and
  later chapters read one source of truth.
- Talkable NPCs: `scenes/npcs/villager.tscn` (InteractableComponent range +
  interact press → balloon). Dialogue is runtime-parsed from text files.
- **Y1 Winter beats:** father's passing (succession flags), Elder Mara's
  regency choice (village_favor branch; her warning seeds the tribute-men
  arrival for Y1 Spring — that's where the fraud twist lands), the Smith's
  timber-sled quest (inventory-gated response consuming 10 timber, unlocks
  smithing mentorship, "done" line seeds Ea-Nasir).
- Cast naming: "Elder Mara" is an invented name for the lead regent (the
  bible names the role, not the person). Flag for user approval.
- Test-harness gotcha: `Input.action_press()` doesn't reach
  `_unhandled_input` — dispatch a real `InputEventAction` via
  `Input.parse_input_event()` instead.

## Y1 Spring (chapter 2)

- **Chapter advancement is season-driven:** game.gd maps
  (current chapter, new season) -> next chapter and swaps the orchestration
  node; cast cleanup via the "chapter_cast" group. Chapter id persists in
  GameState so saves resume mid-chapter.
- **Sowing:** interact on empty tilled soil with `emmer_seed` plants a crop
  (one per cell). Seeds are granted narratively by Mara's thaw scene —
  mechanics unlock through story, not menus.
- **The fraud:** false collectors (mummers) arrive first; pay/refuse/stall
  all set flags; the real Taxman spawns after the encounter resolves and
  the reveal branches on whether you paid (favor swing both ways). The
  troupe is now a live recurring thread ("the mummers went upriver").
- Both smoke tests (winter regression + spring) pass.

## Y1 Summer (chapter 3)

- **Summer wilt rule (crop.gd):** in summer, a dry day withers a crop one
  stage (min 0). Telegraphed by Mara's heat line, never by an icon.
- **Bellows minigame** (`scenes/minigames/bellows_minigame.tscn`): the
  flame IS the interface — swells per pump, starves on rest; survive to the
  pour. Success lights the forge (`forge_lit`), casts the first
  `bronze_sickle` (metal-ages ladder rung 1), +affinity_smith. Failure
  resets `bellows_started` for a free retry via the Smith. Dialogue
  triggers minigames via flags the chapter node watches — the pattern for
  the loom/festival minigames.
- **Bard debut:** his verse is world-state-reactive (mocks the mummers
  affair if `fraud_revealed`, else sings the fen-village rumor); either way
  seeds `fen_rumor` for the Act 2 fen village.
- All three chapter smoke tests pass together (winter, spring, summer).

## Y1 Fall (chapter 4) — Year 1 complete

- **Harvest bonuses stack diegetically:** base yield 2, +1 owning the
  bronze sickle (metal ladder), +1 under `blessing_yield` (festival). No
  numbers shown; players feel it in the granary.
- **Festival offering rite** (`scenes/minigames/festival_offering.tscn`):
  timing game on the hearth-fire pulse, 3 throws; blessing = good throws
  (+1 if village_favor >= 2, the village's own fervor); feeds nature_favor
  and sets blessing_yield when >= 2. Pillar 6 delivered: rites grant real,
  mechanical blessings scaled by hidden favor.
- **Drying rack:** emmer -> dried_emmer in batches of 3; the intake side of
  the preservation layer (spoilage lands with the calorie system).
- **Mara's reckoning** closes Act 1's opening movement: "the land is thin"
  — aiming Year 2 at scouting/relocation. Branch acknowledges festival
  strength.
- All four Year 1 chapter tests pass together.

## Y2 Winter (chapter 5)

- **Consequence chapter:** Mara's stores count reads Y1's preservation
  directly (dried_emmer >= 3 -> village eats, favor up; else lean_winter +
  favor down). Choices echo across chapters via nothing but hidden vars.
- **The threshold made mechanical:** the wall gate is an interactable whose
  crossing option is provision-gated (2 dried_emmer) — leaving home costs,
  per the pillar. Scout event names Old Mr. Brown and sights the fen
  village; Bard follow-up reacts if scouts were seen.
- **Fen contact opened:** gift or promise, both set fen_contact; the gift
  starts hidden affinity_fen. Y2 Spring owes the fen-folk's answer.
- **⚠ DM 3.10 syntax bug found & fixed everywhere:** response conditions
  MUST be `[if cond /]` — plain `[if cond]` is silently literal text and
  the choice always shows. Also: DM returns unallowed responses flagged
  `is_allowed=false`; the balloon now hides them (no greyed teasers), and
  smoke tests count allowed responses only. Cheat sheet updated.

## Map workflow (baked 2026-07-18)

- Terrain now lives as baked TileMapLayer data inside game.tscn — **edit
  the map by opening game.tscn in the Godot editor and painting** (terrain
  autotiling, animated water, and scene tiles all work in the palette).
- `tools/bake_village_map.gd` regenerates the original demo layout
  (fixed-seed) — it OVERWRITES hand edits; it exists for reset/reference,
  not as part of the normal workflow. game.gd no longer paints ground.

## Y2 Spring (chapter 6)

- **Fen journey** rides the wall gate: refused if unsung (fen_contact
  required), first grain->copper trade with Forge-Mistress Senna
  (affinity_fen), and her Ea-Nasir warning lands the same beat he debuts.
- **Ea-Nasir** sells `ea_nasir_copper` (distinct item from honest
  `copper_ore`) — the Y2 Summer smelt pays off the difference.
- **Mummers as healers:** the recognize option exists only for fraud
  survivors ([if fraud_revealed /]); calling them out warms affinity_troupe
  and seeds their Act 3 heist skills ("a crowd distracted, a wall climbed,
  a very convincing funeral").
- Cast naming: "Forge-Mistress Senna" invented for the fen leader — flag
  for user approval alongside Elder Mara.
- Full suite: 7 chapter/system tests pass together.

## Y2 Summer (chapter 7)

- **The smelt pays off spring's purchases:** copper_ore -> bronze_ingot
  (arsenical rung; smith warns it's a "liar's metal" -> tin_rumor names the
  lake village). ea_nasir_copper -> slag + forge_scare (the brief's
  forge-fire risk event, story-form, favor hit) + the complaint-tablet
  line ("EA-NASIR SELLS BAD COPPER") — the Nanni tablet wink.
- Items are the memory: honest vs. bad copper stayed distinct items from
  purchase to pour, so the payoff needed zero extra plumbing.
- Mara reacts to both outcomes independently (scare scold + ingot pride).
- Suite: 8 tests green.

## Y2 Fall (chapter 8) — Year 2 complete

- **Festival flags reset per fall** (chapter _ready zeroes festival_done/
  started/harvest_blessing/blessing_yield): each year's rite stands alone;
  blessings last exactly one year. Same offering minigame reused.
- **Lake village first contact:** envoy arrives as passes close; doctrine
  is toll-keeping/exact-terms (fen = trade, lake = tolls+strength). Showing
  the bronze_ingot earns tin_promise (first-thaw terms) + affinity_lake.
  Ötzi nod: "found in spring — still crossing."
- **Relocation stance recorded:** Mara's second reckoning asks it plainly;
  relocation_stance = 1 (scout new ground) / 2 (stay and ally harder) —
  Year 3 reads this. Either answer is valid per Pillar 4.
- Test gotcha for future chapters: if a dialogue sets flags mid-walk
  BEFORE its responses (lake_envoy), tests must collect text and responses
  in ONE walk — a second walk-from-start hits the done-state.
- Suite: 9 tests green. Lake envoy unnamed for now (role-title only).

## Y3 Winter (chapter 9)

- **Meteor auto-scene** (year1_winter pattern): falls out of the Sisters'
  corner into Old Mr. Brown's wood — sword arc opens; retrieval is the Y3
  Spring bear beat (sky_iron_pledged gates it).
- **Council pays out the stance:** movers pick a caravan-load doctrine
  (caravan_load 1 build / 2 survive / 3 be-welcomed — Pillar 4's
  what-to-carry choice in story form; the mechanical pack sim remains
  Phase 9); stayers pick first-envoy focus (ally_focus 1 fens / 2 lake).
- **Kingdom pressure begins:** bard's verse — clean boots asking after
  three villages BY NAME; branches acknowledge fen/lake contact;
  kingdom_rumor set. "Shining city" named for the first time.
- Suite: 10 tests green.

## Y3 Fall (chapter 12) — the raid

- **Militia command layer** (`scenes/npcs/militia.gd`): never individually
  controlled — the horn broadcast is one signal; each militiaman filters
  it through HEARING radius (140px — commands travel at the speed of
  sound; stragglers keep stale orders) and hidden courage (fed by
  village_favor and the forged sword; damaged courage breaks toward home).
  Rally is always answered and restores 1 courage — standing somewhere
  dangerous IS the leadership mechanic.
- **Bloodless by design:** militia at 0 courage/max damage scatter home
  alive; raiders break and run at max damage (queue_free + aftermath
  narration). The children are behind walls in the muster line itself.
- **Tool-channel trick for sides:** raider strikes are tool-NONE (hurt
  player + militia, whose HurtComponents listen on NONE); defender strikes
  are tool-AXE (hurt raiders, who listen on AXE). No friendly fire, no
  faction system needed.
- **The meteor sword** (smith_sword): sky_iron -> meteor_sword, Sisters on
  the hilt; +1 militia courage while forged — legitimacy made mechanical.
- Aftermath seeds the finale: herald_seeded — the kingdom watched the
  whole fight from the far bank. Suite: 13 tests green.

## Phase 9 — vertical slice systems

- **Hidden hunger (Hunger autoload):** satiety burns across a working day;
  calories move slowly. NO display — hunger shows in the legs
  (speed_factor 1.0 / 0.8 / 0.65) and in a hollow-morning signal. Dawn
  meal auto-consumes from stores (raw grain first, because it spoils);
  every third day one raw measure turns — the drying rack is the
  counter-move. Hunger state itself is not yet persisted in saves (v1).
- **Save-fires:** two banked-ember stones (hut + shrine); interacting
  saves THERE — variable save points per Pillar 7.
- **Tool cycling:** one button (Q / pad button 3) turns the hand;
  ToolManager.cycle_tool() rotation; horn joins once carried. Hand token
  on the board's left shows the held tool — diegetic, not a HUD.
- Engine gotchas recorded the hard way: (1) elapsed-minutes anchors must
  init from the clock, not lazily on first tick, or lump advances vanish;
  (2) `is_action_just_pressed` polling belongs on the PHYSICS tick —
  process-frame stamps miss presses made during physics awaits; (3) the
  Godot editor re-saves project.godot and can clobber concurrent file
  edits — recheck [input]/[autoload] after editor sessions.
- Suite: 15 tests green.

## The enormous world (baked 2026-07-19)

- 96x64 tiles (3072x2048 px, ~30 screens), baked by
  `tools/bake_world_map.gd` (fixed seed; OVERWRITES hand edits — after
  baking, paint in the editor; the camera bounds follow the water layer
  automatically).
- Regions: home village unchanged at its original coordinates (top-west —
  every chapter/test/NPC position still valid); deep woods east (60
  scattered trees); the RIVER channel near x=66 with ONE ford (rows
  29-31) — the threshold motif in terrain: crossing to the fens is a
  place, not a loading screen; marsh-speckled fen-lands beyond (sparse
  trees); open meadows and stony ground south (24 rocks). A slab road
  runs east from the village to the ford.
- Wilds scatter is seeded code (`game.gd _spawn_wilds`) so it survives
  rebakes; NavigationRegion2D now spans the land (NPCs may wander far —
  intended).
- Story gating unchanged: the wall-gate/journey dialogues remain the
  narrative thresholds even where the terrain is walkable.

## Fire Stick / Android export (prepped 2026-07-19)

- Input map now includes gamepad D-pad on movement (buttons 11-14)
  alongside stick axes; A=hit, X=interact, Y=cycle tool. Dialogue choices
  ride the built-in ui_* actions.
- `renderer/rendering_method.mobile="gl_compatibility"` — Android exports
  use GLES3 Compatibility (bulletproof on Fire OS); desktop stays Forward+.
- `export_presets.cfg`: "Android (Fire Stick)" preset — armv7+arm64, APK
  to `build/`, show_in_android_tv=true (required for the Fire launcher),
  immersive mode, tests/tools excluded, `*.dialogue` files included
  (runtime-parsed text must ship!).
- One-time editor setup on the Mac: install Android export templates
  (Editor > Manage Export Templates), point Editor Settings at a JDK 17 +
  Android SDK, let Godot make the debug keystore. Then Project > Export >
  Android > Export Project.
- Sideload: enable ADB debugging on the stick (Settings > My Fire TV >
  Developer Options), then:
  `adb connect <stick-ip>:5555 && adb install build/bronze_age_farmer.apk`
- Watch on first TV run: overscan clipping the token board (fix = nudge
  UI margins); pixel shimmer under camera smoothing (fix =
  snap_2d_transforms_to_pixel).

## Architecture & interiors (Must Farm pass, 2026-07-19)

- **Building style split (user decision):** ROUNDHOUSES (conical thatch,
  `roundhouse.tscn` dwelling + `roundhouse_hall.tscn` great hall) are the
  GENERAL Bronze Age style — home village and inland halls. The Must Farm
  stilts-over-water / pile-dwelling treatment is reserved for the FEN
  VILLAGE specifically (arrives with its Act 2 map region). Palisade posts
  ring the home village (water-line, gapped at the east road + south
  causeway gates).
- **Walk-in interiors:** `door.tscn` teleports the player to an interior
  scene living far off in the fen corner of the same world (INTERIOR_POS)
  — same clocks, hunger, and state keep running; camera snaps across. The
  flagship is `scenes/interiors/hearth_hall.tscn` (radial plank floor,
  central hearth = a save-fire, hanging larder racks, a Hearthkeeper).
  Pattern generalizes: any building → its own interior scene + a door pair.
- **Everyone converses:** villager.gd falls back to
  `dialogue/ambient/*.dialogue` (world-state-reactive small talk) when an
  NPC has no chapter part — no more mute villagers/children.
- **Foliage density:** grass tufts + flowers scattered on every grass cell,
  reeds along the river and fens, richer tree trunk/canopy + emmer sheet
  (same canvas sizes, so no scene offsets changed).

## The in-game map (design decision, 2026-07-23)

- The IN-GAME map is diegetic, hand-drawn, and **progressive**: a fog-of-war
  inked parchment that shows ONLY areas the player has actually discovered
  (Design Pillar 2). No god's-eye overview, no full-valley minimap, no
  title-screen map. Regions ink themselves in as the player first reaches
  them. (Not yet built — future system.)
- `design_reference/world_map.png` is a WORLDBUILDING REFERENCE for us only
  — the whole-game overworld (all 3 acts, all regions/thresholds). It is NOT
  a game asset and must never be shipped or shown in-game. Regenerate with
  `design_reference/gen_world_map.gd` (headless, CPU-drawn + bitmap font).

## Environment gotcha — TWO project copies on disk (2026-07-23)

- The REAL project is `/Volumes/The Boneyard/GODOT_projects/BronzeAgeFarmer`
  (all code, art, .git, what the editor opens). A near-empty STRAY copy sits
  at `/Users/christopherdell/Documents/GODOT_projects/BronzeAgeFarmer`.
- Editor/CLI resolve `res://` to whichever project `--path` points at, and a
  bare `$PWD`/`cd` can land on the stray copy — files then generate into the
  wrong place and the editor shows "missing dependencies". **Always run Godot
  with the explicit absolute `/Volumes/...` path.** File tools (Read/Edit/
  Write) currently root at `/Volumes` too.
- Also: windowed Godot runs HANG in this environment (4.7.1) — no window
  opens. Visual verification must be done by CPU-drawn Image generators
  (headless), not viewport screenshots.

## Ranged combat & hunting (Phase 10 v1, 2026-07-23)

- **Draw-aim-loose** completes the unified grammar: ranged tools (SLING/
  BOW/ATLATL) map to a new `Aim` player state — press begins the draw,
  holding builds power (to MAX_DRAW 0.5s), release looses. Power scales
  missile speed & range (0.5..1x range, 0.6..1x speed). Melee still
  press=swing / hold=block; ranged never reaches Block (guarded in
  idle/walk via `player.is_ranged_tool()`).
- **Projectile** (`scenes/combat/projectile.tscn`): carries a HitComponent
  stamped with the weapon's tool type, so the same hit/hurt grammar that
  fells trees takes game. Flies a fixed range, DRIFTS with `GameState.wind`
  (a longer shot is a less certain one — distance matters), despawns on
  first hurtbox or when range runs out.
- **Huntable game** (`scenes/npcs/huntable.gd`, hare.tscn): wander until
  startled by a shot's NOISE (per-weapon radius) or a glancing hit, then
  bolt from the threat; brought down, drops `raw_meat` collectibles.
  HurtComponent gained `extra_tools` so game accepts BOW/SLING/ATLATL (but
  not the wood-axe). ATLATL added to the Tools enum (at end — indices
  preserved).
- **Progression:** ranged weapons join the tool-cycle only once owned
  (inventory items `sling`/`bow`/`atlatl`). The Phase 9 slice hands a sling
  at start so hunting is playable now; the final game gates it behind
  crafting/trade (snares -> sling -> bow -> atlatl).
- **v1 boundaries (deliberate, follow-ups):** no ammo consumption yet
  (scarcity layer); no random spread (accuracy is wind+distance only); no
  time-limited butchering/spoilage for large game; boar not yet huntable
  (reuses huntable.gd trivially); snares unbuilt. All verified headless
  (17 smoke tests green) — feel/aim tuning needs a human playtest since
  windowed runs hang here.

## Randomized wildlife (Phase 11, 2026-07-23)

- `game/wildlife.gd` (static `Wildlife.populate(parent, rng)`) seeds the
  wilderness by SPECIES x HABITAT: deer, boar, pheasant, hare, duck. Each
  species config sets herd size (min,max), group count, speeds, meat yield,
  hp, scale, and temperament. Some move in herds (jittered clusters), some
  solo. game.gd calls it with a randomized RNG (truly random per
  playthrough) plus a few guaranteed hares in the start meadow; tests seed
  the RNG for determinism.
- One generic `scenes/npcs/wild_animal.tscn` configured per-species at spawn
  (texture, offset, stats) — no per-species scene. `huntable.gd` now a
  GRAZE/FLEE/CHARGE state machine with temperament flags: `flighty` prey
  (deer/pheasant/duck) bolt fast & far; `dangerous` boar turns a wounding
  hit into a CHARGE, its `ContactHit` gore-box live only while charging
  (tool NONE, so it hurts the player like a raider), then breaks off.
  Stable `species` id field (node names auto-suffix on duplicates).
- Habitats are land rects clear of the village core / water. 4 habitats
  (meadow/woods/south/fen) mapped in world px on the 3072x2048 map.
- **Follow-ups:** habitat rects are coarse (may occasionally drop an animal
  on a scattered water tile — fine for placeholder); no herd cohesion
  (herds are spawn-clusters that then wander independently); day/season
  spawn variation and predator/prey behaviour unbuilt. 19 smoke tests green.

## Web build, hosting & touch controls (2026-07-24)

- **Live web build:** https://bronze-age-farmer.netlify.app (Netlify
  site id f2f49d44-3812-4fa0-b76c-25d7da2eafb5, user's `chrispublic` team;
  renamed from the original -32304 subdomain, which now 404s).
  Godot Web preset "Web" in export_presets.cfg, **single-threaded**
  (`variant/thread_support=false`) — only the `web_nothreads_*` templates
  are installed, and no-threads needs no COOP/COEP headers, so it hosts on
  any static host. Re-deploy after changes:
  `Godot --headless --path <V> --export-release "Web" build/web/index.html`
  then `netlify deploy --dir=build/web --prod --site=f2f49d44-...`.
- **Touch controls** (`scenes/ui/touch_controls.tscn`, in game.tscn):
  7 built-in `TouchScreenButton`s mapped straight to input actions — a
  d-pad (move_*) bottom-left, hit/interact/cycle bottom-right. Native
  multitouch (walk + act together). `visibility_mode=1` (touchscreen-only)
  auto-hides them on desktop/Fire Stick; the script also hides the layer
  during dialogue so choices stay tappable and the hero holds still.
  `hit` button covers press/hold/release, so melee/block/bow-draw all work
  by thumb. Title-screen buttons are tappable already via Godot's default
  emulate-mouse-from-touch.
- Env note: windowed Godot hangs here, but headless `--export-release`
  works fine (templates present). 20 smoke tests green (phase8 interact
  test is mildly input-timing flaky under sequential load; passes solo).

## Water traversal — wade + swim (2026-08-03)

- **The problem:** the `$Water` layer was decorative — a full under-everything
  plane of animated tiles with NO physics — so the player walked on rivers and
  fens. User's call (over block/pure-swim): **wade shallow, swim deep, no
  drowning** (safe traversal, per the save-points-not-death pillar).
- **Shallow is DERIVED, not baked.** `game.gd._paint_shallow_margin()` runs at
  load: every deep-water cell (source 3) touching land (8-neighbour grass/
  tilled) is repainted shallow (source 5). So repainting land in the editor
  keeps the margin correct with NO re-bake. A one-time ~W*H scan.
  - Why not bake it into game.tscn: re-running `bake_world_map.gd` re-serializes
    the whole editor-authored scene (ext_resource reorder, `unique_id` on every
    node, tile-data reformat) — a huge noisy diff. **Do NOT re-bake to add
    derived terrain; compute it at load.** (Bake tool left pristine.)
- **New tile source 5** = animated shallow placeholder (`shallow_atlas.png`,
  lighter + sandy bed showing through). Added in `build_tileset.gd` +
  `gen_placeholder_art.gd`. Ripple splash art also generated (`ripple.png`).
- **Player:** `terrain_at_feet()` → LAND / SHALLOW / DEEP (enum), reads the
  sibling tile layers via `owner` (the Game root the instanced player carries;
  guarded so a standalone-player test reads LAND). Land painted over water wins.
- **States:** `walk.gd` slows to `WADE_FACTOR` (0.55) + spawns ripples in
  shallow, and transitions to the new **`Swim`** state on DEEP. `idle.gd` also
  → Swim if shoved into deep water. `swim.gd` (state node "Swim" in player.tscn
  — note "Water" was already taken by the watering-can tool state): 0.5 speed,
  ripples, cool translucent tint, and it **never** transitions into a tool/
  block/aim state, so **tools are locked** while swimming with no extra guard.
  Exits to Walk/Idle on reaching shallow/land. No damage, no item loss.
- **Swim animation** (added 2026-08-03): dedicated `swim_down/up/side` frames
  now exist — the body submerged to the chest (no legs; lower torso a faint
  shape through the water), head + shoulders above a rippling waterline, arms
  stroking. Two-frame treading-water loop (sheet cols 6-7; `gen_placeholder_-
  player.gd` `_draw_swim` + `build_player_frames.gd`, sheet is now 8×3 cells).
  `swim.gd` plays it in all cases (drifting or holding) and the old blue tint
  is gone — the art carries the read. Splash is still the generated ripple.
- Verified headless: `tests/water_smoke.gd` (margin derived, river banks
  shallow, terrain query at deep/shallow/land, deep→Swim, tools-locked mid-
  swim, swim ends on land). Visual proof: `tools/water_map.tscn` renders a
  top-down land/shallow/deep PNG (the sanctioned CPU-image check). Movement
  regression-checked: phase7/8/9/10/11 still green. **Pre-existing (NOT mine):
  phase4 (3 fails), phase5 ("Hut"), phase6 ("Bear") fail on clean HEAD too —
  stale node names / assertions from earlier refactors.**
- **Follow-ups:** deep water has no current/drift (user chose safe traversal);
  no reeds-slow or swimming-tires layer; large game can't be hunted from water.

## Wildlife respects water (2026-08-03)

- Land animals no longer walk on rivers/fen. `huntable.gd` gained a terrain
  query (`_is_deep_water`, reusing the same tile-layer read as the player —
  layers found by walking up from the parent, since animals are `add_child`'d
  and have no `owner`). Deep water (source 3) is impassable; **shallows are
  fine** (they wade, like the player).
- Steering is one choke point: `_avoid_water(velocity)` runs right before
  `move_and_slide()` in ALL modes (GRAZE/FLEE/CHARGE). A ~12px lookahead into
  the heading; if it hits deep water, deflect ±45/90/135° to slide along the
  shore; if boxed in, hold. Re-evaluated every frame, so a fleeing deer turns
  at the bank instead of crossing. GRAZE also rejects water-bound wander
  targets (`_pick_wander_target`, 6 tries).
- **Ducks are the exception:** new per-species `aquatic` flag (duck = true) —
  they ignore the block entirely and stay in the fen water. Set in
  `wildlife.gd` SPECIES + `make_animal`.
- **Spawn guard:** `Wildlife.populate` nudges land-animal spawns off deep water
  (habitat rects are coarse and clip a little channel/fen water at the edges) —
  8 resamples within the habitat rect. Without this a land animal could spawn
  mid-channel and, once there, be boxed in by avoidance and never leave.
- Verified: `tests/water_smoke.gd` (fleeing boar never bolts into deep water;
  duck heading undeflected + reads deep as passable; seeded populate strands
  no land animal). Visual: `tools/water_map.tscn` now also plots animals —
  red land game on land/shallow, yellow ducks on fen water. phase10/11 green.
- **Follow-ups:** no drinking-at-shore behaviour; avoidance is per-frame greedy
  (no true pathfinding), fine for the open shorelines here.

## Water avoidance extended to goats & combat NPCs (2026-08-03)

- Extracted the deep-water logic into `scripts/water_terrain.gd`
  (`class_name WaterTerrain`, all static): `find_layers(node)` (walks up to the
  Game root's tile layers), `is_deep_water(layers, pos)`, and
  `avoid(layers, pos, vel, lookahead)` — the ±45/90/135° shore-deflect. Now the
  single source of truth; `huntable.gd` delegates to it (its `_is_deep_water` /
  `_avoid_water` kept as thin aquatic-aware wrappers so tests are unchanged).
- **Goats & the bear** (`npc.gd`, NavigationAgent2D movers): gate the final
  velocity in `_on_velocity_computed` AND — because the nav mesh is one big rect
  covering water too — reject deep-water random wander targets in
  `npc_wander.gd` (6 resamples). Without the target rejection an NPC pathing to
  an in-water point would press against the bank forever (never "arrives", so
  never re-picks). Chase self-corrects (retargets every 0.2s), so only Wander
  needed the target guard.
- **Raiders & militia** (`raider.gd`, `militia.gd`, own `move_and_slide`): gate
  velocity before the slide. Matters more now the player can swim — a militia
  rallying to a swimming chieftain, or a raider chasing one, holds at the bank
  instead of walking on water. (The Y3 raid arena is landlocked, so no behaviour
  change there; this is future-proofing + the swim interaction.)
- **Villagers** are `StaticBody2D` (stationary) — nothing to do.
- Verified: `tests/water_smoke.gd` adds a goat driven straight at the channel
  that steers along the bank instead. Full suite unchanged (24 green; the same
  pre-existing phase4/5/6 still red). No regression in the raid (year3_fall).

## Open questions

- User approval pending: "Elder Mara" as the lead regent's name.
- User approval pending: "Forge-Mistress Senna" as the fen village leader.
- User approval pending: "Tekem" as the old hunter's name.
- Phase 9 slice awaiting USER PLAYTEST confirmation (per brief) before
  further content expansion.

## Ambient dialogue variety (repeat-talk cycling)

- The three ambient encounters (`dialogue/ambient/villager_small_talk`,
  `child_play`, `hearth_home`) resolved each branch of their `if`-tree to a
  single fixed line, so talking to the same villager twice gave the identical
  reply. Now each branch is a Dialogue Manager `%` random-line group (2-3
  variants per branch, DM 3.10.1 weighted-sibling random), so re-interacting
  cycles through a small variety. State branches (raid_won / fraud_revealed /
  chieftain / war_games_done / horn_received / festival_done) unchanged in
  meaning — each just gained alternates.
- Approach-gating already correct: `villager.gd` only opens dialogue on
  `interact` inside the `InteractableComponent` range (24px), never at a
  distance or automatically. No code change needed there.
- Verified headless: `create_resource_from_text` + repeated `get_next_dialogue_line`
  on "start" returns 3 distinct lines per file; lint clean (0 errors).

## Open-world foundation: hard natural barriers (BarrierTerrain)

Direction (user): the map is open world — you can walk in any direction — and
will eventually be ringed by natural barriers (mountain range, fast river,
desert, vast ocean). Chosen first step: the barrier *mechanism* (authoring the
terrain comes later, via a generator tool).

- The map already has ZERO tile collision and the player uses floating motion,
  so free roam in all directions already worked. The only hard edge was the
  camera clamp in `game.gd:_setup_camera` (locked to the painted Water rect) —
  left unchanged this pass; decoupling it is the next step.
- New `scripts/barrier_terrain.gd` (`class_name BarrierTerrain`) mirrors
  `WaterTerrain`, but is a HARD barrier: it stops the player too (water is soft
  — the chieftain swims it, ducks ignore it). Any painted cell on the new
  `Barrier` TileMapLayer is impassable, whatever art source it uses, so one
  generator can lay mountains/ocean/dune/rapids into the same layer. Same
  script-gate philosophy as water (no physics collision on the plane).
  - `is_barrier(layers, pos)` — cell painted on the Barrier layer.
  - `block(layers, pos, vel, lookahead=10)` — deflect to slide along the face,
    hold (zero) if boxed in; leaves an already-embedded mover free to walk out.
- Wiring (mirrors the deep-water coverage exactly):
  - Player: `player.gd` caches `_barrier_layers`, new `move_gated()` gates
    velocity before `move_and_slide()`; `walk.gd` + `swim.gd` call it (the only
    two states with non-zero velocity).
  - NPCs: `npc.gd` (base wander), `huntable.gd` (wildlife), `raider.gd`,
    `militia.gd` gate after the existing `WaterTerrain.avoid` line; `npc_wander`
    and `huntable._pick_wander_target` also reject barrier points.
  - Merged the barrier layer into each mover's existing `_layers` dict where it
    had one (raider/militia/huntable) to avoid a second cached field.
- Added an empty `Barrier` TileMapLayer to `game/game.tscn` (ground level, above
  TilledDirt, below Nature) so the mechanism is live and the generator has a
  target. Nothing blocks until terrain is painted.
- Verified: new `tests/barrier_smoke` (player + a goat driven at a painted wall
  are both held on the near side; detection + deflection asserted). NOTE a
  single-cell barrier is correctly walked *around* — barriers must be large
  contiguous regions (mountain range/coastline), which real authoring will be.
  Regression: water_smoke green, year3_fall (raider+militia raid) green,
  phase7 green; phase6 "Bear" red is pre-existing.

Next step (deferred): generator tool `tools/gen_*.gd` to paint the four barrier
types into the Barrier layer, then decouple the camera clamp from the water
layer so it follows the barrier ring / full map extent.

## Tree canopy consistency + token board text

- **Canopy inconsistency root cause:** two generators wrote the SAME file
  `tree_canopy.png` with DIFFERENT art — `gen_placeholder_props._tree_canopy`
  (3 flat same-tone blobs = a flat disc) and `gen_mustfarm_art._tree_canopy`
  (5 blobs + glints). Every tree shares the one texture, so "bushy" clumps were
  just overlapping trees and the "rings" were the canopy_reveal shader fading a
  flat disc's centre. Fixed: both `_tree_canopy` now paint the identical layered
  crown (dark bumpy rim / mid body / top-left highlight clumps / glints), kept
  in sync (comment on both). Regenerated via gen_placeholder_props + --import.
  Now every tree reads the same and the reveal shader parts foliage, not a hole.
  Verified with a CPU composite (trunk+canopy over grass) — reads as a tree.
- **Token board text** (`inventory_panel.gd`): the diegetic token board showed
  icon + bare tally only. Added text: each token now reads "Name  N"
  (e.g. "Timber  3", item name via String.capitalize()), and a small cream label
  under the hand slot names the tool in hand ("Axe"; blank for bare hands).
  Shared `_board_text()` helper keeps the inked-cream styling (e8dcc0). Verified
  headless: labels build with the expected text; full game loads clean.

## Seasons — step 1: seasonal trees (real art from TreesPack/trees.png)

User is developing a seasons system. The temporal backbone already existed:
`DayNightCycle` cycles SEASONS ["winter","spring","summer","fall"] (7 days each,
opens in winter) and emits `season_changed(season)`. Missing piece = seasonal
*expression*; trees are step 1 (ordered plan: 1 trees → 2 ground/light snow →
3 seasonal crop/scarcity gameplay → 4 ambient leaves/snow).

- Asset: `assets/TreesPack/trees.png` — a 32×32, 8-col sheet of trees (autumn
  top rows, greens middle, snow/winter bottom). The four big `IMG_0071-74`
  (2560²) are reference renders, not sprites — inspiration only.
- `scenes/world_objects/tree.gd` extends `destructible.gd`; on _ready it reads
  `/root/DayNightCycle` (guarded — null in isolated tests) and sets the Visual
  sprite's atlas `region_rect` to the season's cell, reconnecting on
  `season_changed`. Cells (col,row): winter (3,7) snow, spring (4,3), summer
  (3,4), fall (3,0) — one broadleaf oak silhouette dressed per season.
- `tree.tscn` collapsed the old split trunk+canopy into ONE `Visual` Sprite2D
  (region into trees.png, `texture_filter=1` nearest, `offset (-16,-27)` so the
  trunk base sits at the node origin for Y-sort). Winter region (96,224) is
  baked as the default, so trees read winter at spawn (the game opens in winter)
  and in the editor. Chop-to-timber + hit-shake inherited from destructible,
  unchanged. Trees are placed via the Nature scene-tile (tileset source 4 →
  tree.tscn), so this propagates to every painted tree with no tileset rebuild.
- TRADE-OFF: dropped the canopy_reveal shader (it needed a separate canopy
  sprite). The player can now be occluded by a tree crown. Acceptable at 32px;
  re-adding a canopy-only reveal (split sprite or a top-fade shader) is a
  follow-up. `tree_canopy.png`/`tree_trunk.png` + their generators are now
  orphaned (harmless; left in place).
- Verified: default region = winter, `season_changed` swaps the region, texture
  is trees.png; full game loads; full smoke suite green except the pre-existing
  phase4/5/6 reds. Four-season composite rendered for sign-off.

## Seasons — vast mixed forests + bare-tree art

- `tools/gen_bare_trees.gd` -> `assets/objects/placeholder/bare_trees.png`: two
  32x32 leafless winter trees (snow-dusted branch crown), trunk base at (16,27)
  so they share tree.tscn's Sprite offset with the sheet trees. TreesPack has no
  bare trees, so these fill the "snowy + bare" winter mix the user asked for.
- `tree.gd` now carries a 6-entry SPECIES table (season -> [sheet, atlas cell]),
  mixing snow-capped broadleaves (sheet), bare broadleaves (generated), and an
  evergreen conifer. Broadleaves leaf green (spring/summer) and turn orange
  (fall); winter dress is snowy or bare. `@export species` (spawner-set; -1 =
  position-derived so painted trees stay stable). Adds itself to group "tree".
- `game.gd._spawn_forests()`: deterministic (seed 90210) jittered 64px grid over
  three big FOREST_REGIONS (deep woods east, southern woods, far-east fen),
  ~628 trees, each a random species. `_forest_ok` skips the village ellipse
  (center 384,236 radii 430,280), the farmland (TilledDirt), non-grass cells,
  the hidden interior (2560,1700) and BarrierTerrain cells. Replaced the old
  sparse 60+16 tree scatter in `_spawn_wilds` (rocks/tufts/reeds kept).
- Verified `tests/forest_smoke`: 628 trees, even 6-species spread, 0 on water,
  0 off-grass, bare trees well represented. barrier/water regressions green.
  Overhead placement map confirmed woods fill the wilds, clear of the NW village.
- Reference renders `assets/TreesPack/IMG_0071-74.PNG` (+ their .import) are
  git-ignored (inspiration only, 2560² each).

## Winter cold-open cinematic (intro) + synthesized wind

First audio in the project, and it's procedural (no recorded assets).
- `tools/gen_wind_sound.gd` -> `assets/audio/wind.res`: an 8s looping
  AudioStreamWAV synthesized from filtered noise (the rush) + gust LFOs whose
  periods divide the loop length (seamless envelope) + a wavering band-pass
  "howl". Saved as a .res resource so loop_mode persists (no import step).
- `scenes/ui/intro_prologue.tscn/.gd`: the Begin cold-open. Beats: black ->
  wind rises + fade in -> narration ("The winter was long and cold; the harvest
  had been poor. / The old chieftain is dying...") -> the hero (villager sprite,
  dark low-alpha silhouette) presses upward through a CPUParticles2D snowstorm
  (wind-driven, CPU-drawn flake texture) -> the wind fades to silence and the
  snow thins -> fade to black into game.tscn (the village = gameplay). Any input
  skips. All nodes built in code; cream text matches the title.
- `title_screen.gd` Begin now routes to the intro; Continue still loads the save
  straight into game.tscn (skips the cinematic). The existing year1_winter
  opening (father_passing) plays after, so the beats chain: prologue -> arrive ->
  the passing.
- Verified headless: structure (wind playing, 340-flake storm emitting, fade
  animating), a 6s boot and a full ~22s boot through the handoff into the game
  both run error-free; title/forest/barrier smokes green. (Can't screenshot the
  cinematic headless — hit Begin to see/hear it.)
- Follow-ups: wind doesn't persist across the scene-change (fades to silence
  first, so it's fine); could add a winter ambience bed in-game later.

## Trees reverted to the game's own style, kept multi-season

User disliked the imported round-tree pack. Removed `assets/TreesPack/trees.png`
and the generated `bare_trees.png` (+ `tools/gen_bare_trees.gd`); the 2560²
`IMG_007x` references stay on disk, git-ignored. Trees are back to the split
trunk + canopy with the canopy-reveal shader (the original design), now seasonal.
- `tools/gen_season_trees.gd` -> `tree_trunk.png` + `tree_canopy_{winter,spring,
  summer,fall}.png` in the layered-blob placeholder style: bumpy-rim leafy domes
  (spring light green, summer deep green, fall orange/gold) and a leafless,
  snow-dusted branch crown for winter.
- `tree.gd` swaps the Canopy sprite's texture on `season_changed` (winter =
  default, since the game opens in winter) and gives each tree a stable
  position-seeded flip + 0.9–1.12 scale so a wood looks varied, not stamped.
  Dropped the old multi-SPECIES atlas scheme; `game.gd._spawn_forests` no longer
  sets a species (trees self-vary). Reveal shader restored via tree.tscn.
- `tests/forest_smoke` updated: drops species asserts, checks trees open in the
  winter canopy, and (fix) gained a 60s watchdog — a mis-placed helper had made
  an earlier version never quit.
- Verified: season swap (winter default -> fall on season_changed), forest_smoke
  (628 trees, all on grass, none in water), barrier/water green.

## Winter trees: snow-laden variant added

Per feedback, winter woods now mix two crowns: the leafless bare tree and a new
snow-laden dome. `gen_season_trees._snowy()` paints a cold-green dome
(tree_canopy_winter_snow.png) then blankets snow along its top contour.
`tree.gd` picks bare vs snowy per tree from the same position seed (stable
across reloads), via WINTER_BARE / WINTER_SNOW in `_show_season`. `forest_smoke`
now asserts both winter variants actually appear. Verified green.

## Bigger map (grow NW) + enterable-building template

Two problems solved together: the map wouldn't scroll north/west (the player
spawn at (352,250) sat in the top-left corner, and the camera limits derive
from `$Water.get_used_rect()` whose origin was (0,0)), and buildings weren't
enterable beyond the great hall.

- **Map grow.** `tools/grow_map.gd` extends the Water + Grass layers 48 tiles
  north and west into NEGATIVE tile coords (world is now 144x112 = 4608x3584px;
  camera limits reach left/top -1536). It is ADDITIVE — only fills empty cells,
  so hand-painted terrain/village/interior are untouched. Re-runnable.
  `tools/inspect_map.gd` prints bounds/spawn.
- **GOTCHA (cost an hour):** do NOT grow the map by instantiate()+`PackedScene.
  pack()`+save (the way `bake_village_map.gd` does). When run via `-s`, several
  scripts hit "Compilation failed" at load; `pack()` then silently re-saves the
  scene with those scripts DROPPED — the root Game node lost its `game.gd`, so
  `_ready` never ran (no camera setup, no world objects). Instead grow_map edits
  ONLY the two `tile_map_data` PackedByteArray blocks by base64
  (`Marshalls.raw_to_base64`) and string-splices them into the scene text,
  leaving every script/node byte-identical.
- **Enterable-building template.** Reuses the hall's `door.gd` carry-through
  pattern (interiors live in the same world at a hidden location; a door
  teleports player in/out via its `target`). Interiors sit in the new NW void,
  hidden behind their own black backdrop, at a small registry of slots in
  `game.gd`: SMITHY (-1100,-1100), WEAVER (-1100,-800), HERO_HOME (-1100,-500),
  TEKEM (-800,-1100), EANASIR (-800,-800). Each building = exterior (StaticBody
  + walls + EntryDoor) + interior (backdrop/floor + furniture + ExitDoor), wired
  in `game.gd`; `_place_home()` factors the villager-home case.
- **Buildings added:** smithy (Senna — forge/anvil/bellows/tool-rack/ingots/
  wares), weaver (warp-weighted loom, madder/woad/weld dye pots, spindle,
  cloth), hero's home (hearth/bed/quern/pots/stool — the shared domestic kit),
  Tekem's home (domestic kit), Ea-Nasir's home (domestic + copper ingots/clay
  tablets/trade chest). Two anonymous roundhouses became Tekem/Ea-Nasir; one
  remains. NPCs use ambient `villager_small_talk.dialogue` (story dialogues like
  `smith_intro` deliberately NOT wired — they branch on chapter flags).
- Placeholder art via `tools/gen_smith_art.gd`, `gen_weaver_art.gd`,
  `gen_home_art.gd`, `gen_merchant_art.gd` (same CPU-Image convention).
- Verified: 5 smoke tests (smithy/weaver/hero_home/villager_homes + phase9) all
  green; the only suite failures are the pre-existing phase4/5/6 combat-input
  tests, unchanged on main.

## `.story` authoring format + compiler (story tree deploy pipeline)
- New source format for the branching narrative: `res://story/**/*.story`,
  screenplay-shaped with a tiny `@tag` vocabulary. Spec + full tag table:
  `dialogue/STORY_FORMAT.md` (pointer added to CLAUDE.md).
- `tools/story_compile.gd` (`extends SceneTree`) compiles each `.story` to
  `res://dialogue/<chapter>/<scene>.dialogue` (routed by the header `chapter:`/
  `scene:` — so reordering a scene to another season is a one-line header edit).
- The header `chapter:` also feeds a whole-tree **seed-before-payoff validator**:
  no scene may read/require a flag first SET in a later season (CHAPTER_ORDER,
  which mirrors SEASON_ADVANCES in game/game.gd). Errors are the silent break
  that reordering events otherwise causes; exits non-zero for pre-commit use.
  Flags set in `.gd`/existing `.dialogue` count as global seeds (no false errors).
- Verified: `elder_mara.story` compiles **byte-identical** to the shipped
  hand-authored `elder_mara.dialogue` (round-trip proof); a negative test
  (a Y1 scene reading `meteor_fallen`, set in Y3 winter) is correctly flagged.
- Generated `.dialogue` is canonical output — don't hand-edit; still run
  `tools/lint_dialogue.gd` on the result. Existing hand-authored `.dialogue`
  files are untouched until a scene is migrated to `.story`.
- `-- --check` flag on the compiler = dry run: validates the whole story/ tree
  (structure + seed-before-payoff) but writes NO .dialogue and still exits
  non-zero on error — drop-in for a pre-commit hook.

## Full story tree migrated to `.story` (reverse compiler + read-through doc)
- `tools/story_decompile.gd` (`.dialogue` -> `.story`) regenerates screenplay
  sources for all 40 shipped scenes. Mechanical, never paraphrased: it inverts
  the forward mapping and falls back to lossless raw escapes for anything the
  tag vocabulary doesn't model. Verified: decompile -> recompile reproduces all
  40 `.dialogue` files **byte-for-byte** (`git diff dialogue/` empty).
- Forward compiler (`story_compile.gd`) gained the escapes those needed:
  `@do <expr>` (raw mutation), `@raw <line>` (verbatim, e.g. DM `% random-line`
  gossip — 52 such lines in the ambient files), and `@if expr: <raw>` (compound
  conditions / `count == 0` — 2 cases). Plus an `ambient` chapter bucket that
  routes to dialogue/ambient/ and is exempt from seed-before-payoff ordering.
- `story/**/*.story` — the 40 editable sources, one per scene, grouped by season.
- `tools/story_bible.gd` assembles them into `STORY_TREE.md`, a single ordered
  read-through (TOC + fenced `story` blocks). Regenerate when scenes change.
- Existing `.dialogue` files are unchanged; `.story` is now the source of truth
  going forward — edit `.story`, recompile, don't hand-edit generated `.dialogue`.

## Randomized storms (autoload "Weather")

Ambient weather layered onto normal play, not a separate level.
- `game/weather_manager.gd` (autoload `Weather`): rolls on a REAL-time
  cooldown (170-300s, 40% chance), not the game clock — a fast-forwarded
  in-game day (sleep, festivals) can never trigger one mid-test, since the
  shortest roll interval outlasts every smoke test's watchdog (<=90s). While
  active: drives `GameState.wind` gusts (also drifts arrows, see the Phase 10
  wind mechanic), and `speed_factor()` (0.75x, mirrors `Hunger.speed_factor()`)
  read by `walk.gd`. Storms last 40-90s.
- Lightning is deliberately rare (one interval per 22-50s of an active storm,
  so most storms have 0-2 strikes) and telegraphed: `lightning_warning(pos,
  time)` fires 0.5s before `lightning_strike(pos)`, so a player who moves off
  the marked spot escapes unscathed. Can't strike indoors — `game.gd`
  registers a `Rect2` per hidden interior slot (`INTERIOR_POSITIONS`, derived
  from the Backdrop sprite size in `scenes/interiors/*.tscn`) via
  `Weather.register_indoor_zones()`; both the schedule and the resolve step
  check it, so ducking inside mid-telegraph still saves you.
- A landed strike near the player calls `player.knock()` (new): a shove +
  brief `invulnerable` window (reused from the hurt-cooldown flag) + a forced
  transition straight into a new `Stagger` player state
  (`scenes/player/states/stagger.gd`) — entered directly via
  `StateMachine.transition_to()`, not through any other state's
  `_on_next_transitions()`, since it's a status effect the storm imposes, not
  an input-driven transition.
- Every landed strike (hit or miss) leaves a permanent scorch —
  `scenes/effects/scorch_mark.gd/.tscn`, persisted the same way crops are
  (`persist_node` group + `save_data()`/`apply_save()`), so it survives a
  save/reload.
- Visuals/audio are two separate pieces, both only instanced while game.tscn
  is loaded (so nothing plays on the title screen even though `Weather`
  itself keeps ticking as an autoload): `scenes/effects/storm_layer.gd`
  (screen-space clouds via `ParallaxBackground`/`ParallaxLayer` tied to the
  active Camera2D, a flash `ColorRect` layered *behind* the clouds so
  lightning washes up through them, foreground rain `CPUParticles2D`) reacts
  to `Weather`'s signals only; `scripts/effects/lightning_bolt.gd`
  (world-space telegraph ring + jagged `Line2D` bolt + positional thunder) is
  spawned per-strike by `game.gd`.
- New synthesized audio (same technique as `tools/gen_wind_sound.gd`, the
  project's only prior audio):`tools/gen_rain_sound.gd` -> `rain.res` (looping
  hiss + scattered drop clicks) and `tools/gen_thunder_sound.gd` ->
  `thunder.res` (one-shot crack sweeping into a rumble).
- Verified `tests/storm_smoke`: quiet by default, a direct strike forces
  Stagger + knockback + a scorch mark, consecutive strikes don't stack while
  invulnerable, stagger wears off on its own, a distant strike is a no-op,
  indoor zones block both scheduling and resolving a strike, `force_storm()`
  drives wind resistance + gusts and ends on schedule. Full suite green
  (phase4/5/6 fail identically on clean HEAD — pre-existing, unrelated).

## Play Again screen + GameState.reset_for_new_game()

Title screen and the winter cold-open cinematic already existed; the actual
gap was the epilogue's dead end — nothing listened to `epilogue_finished`,
so finishing the story just `queue_free()`d the epilogue and left the player
sitting in frozen finale gameplay forever.
- `scenes/ui/epilogue.gd`: the final `advance()` now
  `change_scene_to_file()`s to the new `scenes/ui/play_again_screen.tscn`
  (same carved-wood visual language as the title screen, reusing its
  StyleBoxFlat buttons/backdrop/Pleiades) instead of just freeing itself.
- Found in the process: chapters stamp `GameState.vars["chapter"]` as they're
  entered and nothing ever cleared it, so replaying within the same running
  process (no app restart — exactly what Play Again enables) would resume
  mid-story instead of at Year 1 Winter. Fixed with
  `GameState.reset_for_new_game()`: wipes `vars`/`wind` and resets
  Inventory/ToolManager/DayNightCycle/Hunger/Weather to boot defaults. Both
  `title_screen.gd _on_begin()` and `play_again_screen.gd _on_play_again()`
  call it before opening the intro cinematic, so a stale mid-process replay
  can no longer happen from either entry point.
- `tests/finale_smoke.gd`: stops one `advance()` call short of the finish
  branch (which now changes the scene) — same convention `title_smoke.gd`
  already documents for `_on_begin`/`_on_continue`: a real scene change would
  free the test's own root, so it's exercised manually/visually instead.
- Verified `tests/play_again_smoke`: wiring/focus, and
  `reset_for_new_game()` actually clearing chapter/flags/wind/inventory/tool/
  clock/hunger/storm state set to simulate a just-finished playthrough.

## 2.0 art direction — player sprite (first asset replaced)

User wants to move the whole game toward the "2.0" style captured in
`STYLE_BIBLE.md`. No image-generation tool is available in this
environment, so the actual replacement work is procedural — reworking the
same `tools/gen_*.gd` CPU-drawn `Image` approach the placeholder art
already uses, just with the new palette/silhouette details. `PROMPT_GUIDE.md`
remains the path to real final-fidelity art via an external generator.
Confirmed with the user to do this one asset group at a time rather than
attempting the whole game at once; started with the player sprite since
it's the most-seen asset and sets the proportions/shading approach.

- `tools/gen_placeholder_player.gd`: player now reads as the Young
  Chieftain — olive tunic, dark trousers, blue-gray shoulder cloak with a
  brass clasp, a belt line. Frame layout (32×32 cells, 8 cols × 3 rows,
  idle/walk/action/swim × down/up/side) is unchanged, so
  `tools/build_player_frames.gd` (re-run after regenerating the sheet) and
  the state-machine animation wiring didn't need touching.
- Verified `tests/phase2_smoke` and `tests/water_smoke` — both PASS (the
  `use_tool`/`cycle_tool` InputMap warning in water_smoke is pre-existing,
  unrelated to this change).
- Next up (pending user direction): the roundhouse building kit, then
  interiors.

## 2.0 art direction — NPC roster

`tools/gen_placeholder_villagers.gd` reworked: 2.0 palette across the
board, plus a small held/worn prop per character so each reads distinctly
at 22×30 (`villager`/pitchfork, `smith`/hammer, `elder`/staff,
`weaver`/basket, `bard`/lyre, `trader`/pouch — mapping to Forge-Mistress
Senna, Elder Mara, and Ea-Nasir).
- Three NPCs previously faked visual variety with a `Sprite.modulate` tint
  over the generic `villager.png` (Bard: cyan tint in
  `game/chapters/year1_summer.gd` + `year2_winter.gd`; Ea-Nasir: orange
  tint in `year2_spring.gd`) — now point at real dedicated sprites and the
  modulate lines are gone. The Weaver (`game/game.gd`, spawned inside
  `WeaverInterior`) also moved off the generic texture onto `weaver.png`.
- Verified `tests/weaver_smoke`, `tests/villager_homes_smoke`,
  `tests/year1_summer_smoke`, `tests/year2_spring_smoke`,
  `tests/year2_winter_smoke` — all PASS.

## 2.0 art direction — final art drop replaces the procedural placeholders

User ran `PROMPT_GUIDE.md`'s prompts through ChatGPT and produced a
`BronzeAgeFarmer_ArtDrop` folder (title backdrop, Pleiades, player sheet,
6 NPC portraits, plus hearth-effects/roundhouse-building/terrain art not
wired in yet — see STYLE_BIBLE.md "Unused ArtDrop assets"). Every dropped
file matched this project's existing placeholder dimensions exactly (640×360
backdrop, 48×32 Pleiades, 256×96 8×3 player sheet, 22×30 NPCs), so this was
a straight file copy over the same paths — zero code changes.
- **Found first in a different checkout.** The drop folder was sitting in
  `/Volumes/The Boneyard/GODOT_projects/bronze-age-farmer` (lowercase) —
  a second, separate clone of this same GitHub repo, on branch
  `rebuild/new-look`. That branch is a dormant side-experiment from
  2026-08-13 (5 commits, all user-authored, SVG-based "deep winter"
  reimagining with its own opening scene) predating today's style-bible
  work and unrelated to it. Confirmed with the user before touching
  anything: copy the matching PNGs into *this* project
  (`BronzeAgeFarmer`, mixed-case), leave `rebuild/new-look` untouched.
  Worth remembering this second checkout exists if title-screen/NPC art
  ever seems to have "already been done" in a future session — check
  which checkout you're actually in.
- The three superseded `tools/gen_*.gd` procedural-art scripts
  (`gen_title_scene_art.gd`, `gen_title_art.gd`, `gen_placeholder_player.gd`,
  `gen_placeholder_villagers.gd`) are kept in the repo but header-commented
  as superseded, since re-running any of them would silently overwrite the
  final art with the old placeholder.
- **Known content mismatch:** the dropped `villager.png` reads as a
  spear-and-cloak figure close to the player's own Young Chieftain look,
  not a plain worker — see STYLE_BIBLE.md for detail. It's reused for
  several unrelated minor NPCs (taxman, healer, herald, envoy, village
  child, Ulu, Tekem), so they all now look like chieftain-lookalikes.
  Flagged, not fixed.
- Re-verified the full art-touching test set after the swap:
  `tests/phase2_smoke`, `tests/water_smoke`, `tests/weaver_smoke`,
  `tests/villager_homes_smoke`, `tests/year1_summer_smoke`,
  `tests/year2_spring_smoke`, `tests/year2_winter_smoke`,
  `tests/title_smoke`, `tests/play_again_smoke` — all PASS.

## 2.0 art direction — second, larger art drop (wildlife + future content)

A second `BronzeAgeFarmer_ArtDrop` landed the same day, this time directly
in the correct project (`assets/BronzeAgeFarmer_ArtDrop`, no second-checkout
confusion this round). Bigger than the first: direct-replacement wildlife
art plus a bunch of genuinely new content (bard performance animations,
village children, sheep/chicken/village-dog) that doesn't have an existing
code path yet.
- Copied the 8 direct-replacement wildlife files (bear/boar/boar_wild/deer/
  duck/goat/hare/pheasant) — dimensions matched exactly, zero code changes,
  `game/wildlife.gd` already pointed at these paths.
- Marked `tools/gen_placeholder_npcs.gd` and `tools/gen_wildlife_art.gd`
  fully superseded; `tools/gen_hunting_art.gd` only partly (`_hare()` is
  superseded, `_arrow()`/`_meat()` are still the live procedural art —
  don't blanket-supersede a file that's still partially in use).
- Verified `tests/phase10_smoke`, `tests/phase11_smoke`,
  `tests/barrier_smoke`, `tests/water_smoke` — all PASS.
- **Deliberately not wired this session** (see STYLE_BIBLE.md "Unused
  ArtDrop assets" for the full list + why): hearth effects, roundhouse
  buildings, terrain tiles, the Bard's extended performance-animation set
  (he's currently a static `Sprite2D`, not `AnimatedSprite2D` — animating
  him is a state-machine addition, not a file swap), village children (no
  child NPC exists in any chapter yet), and three animal species with zero
  existing spawn code (sheep, chicken, village dog). Each is its own
  future-session unit of work.

## Style bible + title screen art pass (2026-08-18)

User supplied a set of "2.0" concept-art mockups (title screen, character
roster, roundhouse asset kit, interior/village mood shots) as pasted images
— no source files on disk, so nothing could be imported directly. Captured
as `STYLE_BIBLE.md`: the authoritative reference for the visual direction,
covering only the title screen so far; character sprites and the roundhouse
kit are noted as future, separately-scoped work (full asset-pipeline
overhaul, not a one-session task).
- The existing `title_screen.tscn` composition (title card, Begin/Continue/
  Quit, Pleiades overlay, footer line) already matched the mockup structure
  almost exactly — this was a refinement of the CPU-generated placeholder
  backdrop, not a rebuild.
- `tools/gen_title_scene_art.gd`: reworked the backdrop toward the mockup —
  wider/warmer horizon afterglow band, roof-thatch rim + rising smoke wisp
  on the roundhouse, added a standing stone + short fence section, removed
  the lone robed figure (not present in the reference composition).
- `tools/gen_title_art.gd`: doubled the Pleiades canvas and spread the
  cluster into a wider, more recognizable loose-dipper shape with a soft
  glow halo on the brighter stars.
- Footer text now ends with a period ("...you plant.") to match the mockup
  copy exactly.
- Confirms **Elder Mara** (previously an unapproved pending name per this
  project's CLAUDE.md) via the user's own character-concepts mockup — treat
  as approved going forward.
- Verified via `tests/title_smoke` and `tests/play_again_smoke` (both share
  the backdrop/button StyleBoxFlats) — PASS. No viewport screenshot tool
  used per the headless-only rule; art checked by reading the generated PNGs
  directly.
