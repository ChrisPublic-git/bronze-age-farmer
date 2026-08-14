# Bronze Age Farmer — Rebuild Art Direction

This branch is the visual rebuild of Bronze Age Farmer.

`main` is the preserved original/reference version. Do not merge visual rebuild changes back into `main` unless explicitly decided later.

## Core rule

Keep the game, rebuild the world.

The existing code, story, `.story` authoring system, gameplay logic, chapter structure, dialogue, flags, inventory, seasonal systems, minigames, and working mechanics are the foundation. The rebuild should avoid rewriting working systems merely to support the new art direction.

## Visual north star

Bronze Age Farmer should feel like a sparse, melancholic, handmade storybook game set in a historically grounded Bronze Age landscape.

Preserve the charm of the current placeholder art:

- tiny, simple, blocky characters
- restrained detail
- flat, iconic shapes
- quiet compositions with open space
- muted olive, brown, grey, straw, ash, and soft gold palette
- slightly naive / folk-art quality
- understated, lonely, seasonal atmosphere

Improve the environment without turning the game into polished high-detail isometric pixel art.

## Architecture

**Round houses only. No square or rectangular domestic houses.**

Primary settlement vocabulary:

- circular roundhouses
- conical thatched roofs
- wattle-and-daub / woven wall construction
- low entrances
- raised floors or posts where appropriate
- marsh and waterside settlement structures
- narrow wooden walkways / boardwalks
- palisades and woven fences
- animal pens
- communal circular hearth / open meeting structure
- reeds, shallow water and muddy edges
- small boats / canoes
- drying racks, storage vessels, grain and working areas

Historical reconstruction imagery should guide the architecture and settlement logic, while the final rendering remains stylized and game-readable.

## Perspective

Keep the current gameplay language: top-down / very shallow overhead perspective.

Do not use strict isometric perspective.

The redesign should add enough dimensional information that the village feels inhabitable:

- round roof forms should read clearly
- hut walls should have visible volume
- entrances should sit convincingly on curved structures
- overlapping objects should create depth
- boardwalks and paths should organize space
- foreground / midground separation may be used sparingly

Characters remain simpler and flatter than the environment.

## Detail level

Avoid over-rendering.

The target is **refined placeholder art**, not elaborate modern pixel illustration.

Prefer:

- strong silhouettes
- limited textures
- restrained shading
- small palettes
- readable gameplay forms
- intentional negative space

Avoid:

- lush painterly surfaces
- dense texture everywhere
- dramatic realistic lighting
- ornate fantasy architecture
- generic medieval cottages
- square houses
- visual clutter

## Existing game references

The current title screen and winter intro are key tone references: dark, quiet, mythic, sparse and slightly lonely.

The current daytime village establishes the scale and simplicity to preserve, but its square placeholder buildings and flat settlement layout are specifically targeted for replacement.

## First rebuild milestone

Create a playable main village using the existing gameplay systems but the new environmental language.

Initial asset priorities:

1. base roundhouse
2. roundhouse variants
3. communal hearth structure
4. boardwalk/path pieces
5. palisade and woven fence pieces
6. reed / marsh-edge tiles
7. animal pen
8. dock and canoe
9. village props
10. seasonal variants

Characters should initially remain unchanged so the environmental redesign can be evaluated independently.

## Working rule

Every visual change on this branch should answer one question:

> Does this still feel like Bronze Age Farmer, only more historically grounded and spatially believable?

If the answer is no, simplify it.
