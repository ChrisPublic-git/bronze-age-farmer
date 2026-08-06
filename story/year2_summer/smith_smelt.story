---
scene:   smith_smelt
chapter: year2_summer
speaker: Smith
reads:   [affinity_smith, forge_lit]
---

~ start
@if not forge_lit
    The forge sleeps until you work the bellows, chieftain. Last summer's lesson — have you forgotten it already?
    @endscene
@end
@if affinity_smith >= 3
    You again — and welcome. There are chieftains I'd not let breathe on my crucible. You stopped being one of them a while back.
@end
The fire is hungry and the crucible is clean. Show me what the roads sold you.
@choices
> Smelt the fen copper @if have copper_ore 2
    @take copper_ore 2
    @give bronze_ingot 1
    @set smelted_honest
    @inc affinity_smith
    Listen to it pour. Clean as rain. The fen woman deals true — this is arsenic bronze, and it will make tools your father never held.
    @set tin_rumor
    But hear me. Arsenic bronze is a liar's metal — fine color, brittle heart. TRUE bronze wants tin, and tin walks down the mountain passes through the lake village. Remember that name.
    @endscene
> Smelt Ea-Nasir's ingots @if have ea_nasir_copper 2
    @take ea_nasir_copper 2
    @give slag 1
    @set smelted_bad
    @set forge_scare
    @dec village_favor
    ...Chieftain. That is not copper. That is river mud wearing a copper hat. OUT of my crucible—
    @raw The crucible spits, and the thatch above the forge catches a spark. Two buckets and one very long minute later, the village still stands. Barely.
    I am carving that swindler a complaint tablet so hard it outlives both our houses. "EA-NASIR SELLS BAD COPPER." Let the ages know it.
    @endscene
> "Not today. The fire keeps."
    The fire keeps. The fields do not — go water something.
    @endscene
@end
