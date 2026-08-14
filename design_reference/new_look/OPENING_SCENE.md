# Bronze Age Farmer — Opening Scene Treatment

Branch: `rebuild/new-look`

## Scene 1 — The Last Fire

### Core idea

The first playable scene happens in the **middle of winter**, during the same bitter season established by the existing prologue. The player enters the family roundhouse from the storm and crosses the dark, smoky room toward his dying father.

The first word of the existing dialogue — **“Closer.”** — becomes physical: the player actually has to move closer to the fire and to his father before the conversation begins.

The existing story in `story/year1_winter/father_passing.story` remains canonical and unchanged.

---

## Opening flow

Current flow:

`Title -> intro_prologue -> game.tscn -> father_passing auto-dialogue`

New-look flow:

`Title -> winter prologue -> The Last Fire roundhouse -> snowy village / Year 1 Winter`

The roundhouse scene replaces only the presentation of the father’s death. It does not rewrite the Year 1 story logic.

---

## Deep-winter visual rules

This is **not** an autumn or generic prehistoric interior.

- Snow is packed against the outside of the doorway and visible beyond the threshold.
- A little blown snow has collected just inside the entrance.
- Exterior light is cold blue-grey; the interior is almost entirely brown, charcoal and ember orange.
- The doorway is the only obvious daylight source.
- Everyone is dressed for winter: wool, hide, heavy cloaks, wrapped shoulders.
- The house feels sealed against the weather rather than open and airy.
- Stored firewood is important and visibly limited.
- Food appears as stored winter provisions: grain jars, dried plants/meat, baskets — no fresh produce or lush greenery.
- Smoke hangs visibly beneath the roof because ventilation is poor in the cold.
- The fire is deliberately modest. The family is conserving fuel.
- No green grass, fresh reeds, growing crops or other warm-season imagery should be visible from the interior.

The room should make the player understand scarcity before anyone says “the granary is a quarter full.”

---

## Composition

### Camera

- fixed shallow top-down / cutaway view
- entire circular room visible at once
- blackness outside the roundhouse footprint
- no HUD
- no camera scrolling
- simple folk-art shapes rather than detailed isometric rendering

### Roundhouse layout

**South / bottom — entrance**

A narrow dark doorway. Outside: driving snow and cold blue-grey light. The Young Chieftain enters here with snow on his cloak.

**Centre — hearth**

A small stone-ringed fire, not a roaring blaze. Occasional ember flicker. A thin uneven column of smoke rises toward the roof opening, with a wider smoky haze under the thatch.

**North / upper wall — Father**

Father is seated or reclined on a low sleeping platform against the curved wall, wrapped in a heavy hide or wool blanket. He is close enough to the fire to feel its warmth but clearly too weak to sit at the hearth.

**Perimeter props — sparse only**

- 2–3 clay storage jars
- one grain basket
- stacked firewood
- one hanging hide
- a few dried herbs / strips of preserved food
- one stool
- perhaps a simple wooden bowl and cup

Keep large areas empty. The room is poor but lived-in, not cluttered.

### Structure

- unmistakably circular walls
- visible curved wattle-and-daub wall
- 3–4 heavy roof posts
- dark thatch overhead
- central smoke opening
- no square-house visual language

---

## Character treatment

Most people follow the new **cookie-cutter folk-art mold**:

- simple blocky base proportions
- tiny faces
- minimal shading
- identity mainly through hair, clothing colour and one strong prop/accessory

### Young Chieftain

- unruly dark hair covering one eye
- plain brown winter tunic
- muted blue-grey cloak thrown over one shoulder
- prominent round bronze brooch
- simple boots / leggings
- snow-dampened cloak edge on entry

**Continuity:** he does **not** have the meteor sword. The meteor sword is forged in Year 3 and should become a later visible progression marker.

### Father

Built from the same basic human mold, but visibly weakened:

- greying hair
- blanket/hide wrapped around shoulders
- seated or reclined posture
- perhaps one hand near the fire
- no crown, throne or ornate chieftain costume

He should look like a sick farmer who happens to lead the village.

---

## Scene beats

### Beat 1 — Enter from the storm

The winter prologue fades to black, but instead of loading the outdoor village, wind continues faintly for a moment.

The roundhouse fades in.

The door is open. Snow blows across the threshold. The Young Chieftain steps inside. The door closes behind him and the wind drops immediately to a muffled exterior rumble.

For a few seconds there is only:

- fire crackle
- smoke
- Father’s breathing / cough
- perhaps the creak of the roof in the wind

No HUD.

### Beat 2 — Player control

The player gets control for the first time inside the roundhouse.

Only a tiny space is walkable. There is no tutorial pop-up unless absolutely necessary.

Father is clearly the focal point.

When the player approaches him / the hearth, the dialogue begins.

### Beat 3 — Existing father dialogue

Use the existing `.story` dialogue unchanged:

> **Father:** Closer. The fire eats more wood than it gives back... that is the whole trouble with dying.

> **Father:** The granary is a quarter full. The elders will call you too young to lead. They are right.

> **Father:** Be wrong anyway. Feed them through the frost, and by sowing they will forget your age.

> **Father:** The Seven Sisters stand past the smoke-hole... when they go from the sky, you plant. That is all the wisdom I have left, and it was my father's, not mine.

During the Seven Sisters line, the camera does **not** need a cinematic cut. A small patch of night sky may simply be visible through the smoke-hole above the fire, preserving the understated style.

The scene sets the existing `father_died` and `chieftain` flags exactly as it does now.

### Beat 4 — Silence

After the final line:

- Father becomes still.
- Fire continues.
- No dramatic music sting.
- Hold for roughly 2 seconds.
- A subtle sound from the storm or house returns.

Then fade to black.

### Beat 5 — First outdoor reveal

Fade into the **middle-of-winter main village**.

The contrast matters:

- inside: dark brown, smoke, fire, intimacy
- outside: snow, wind, pale sky, the whole village now looking to the player

This is the moment the game truly begins.

---

## Tone rule

Do not stage the opening like a heroic succession ceremony.

It is a cold night in a poor roundhouse. A father dies. An eighteen-year-old now has to keep people alive.

That ordinary scale is the point.
