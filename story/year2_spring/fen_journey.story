---
scene:   fen_journey
chapter: year2_spring
speaker: Forge-Mistress Senna
reads:   [affinity_fen, fen_contact, visited_fen]
---

~ start
@if visited_fen
    @if affinity_fen >= 1
        The grain-chief, back again. Sit by the smoke — you have earned a place at it, which is more than most.
    @end
    @raw The road east is a known thing now. The fens smell of smoke and wet reed, and the pile-houses creak like ships at anchor.
    @endscene
@end
@if not fen_contact
    @raw The gate stands open, but the fens expect no one. Send word with the Bard first — arriving unsung is arriving unwelcome.
    @endscene
@end
@raw Two days east, past the pines the scouts marked, the land goes soft and silver. Houses on legs stand over the water, and fish-traps ride the current like penned birds.
So. The grain chieftain. The bard's verse said you were taller.
We smelt copper when we can get ore, and we eat fish until we are tired of being healthy. You have grain. Speak plainly and we will get along.
@choices
> Trade three measures of keeping-grain for copper @if have dried_emmer 3
    @take dried_emmer 3
    @give copper_ore 2
    @set visited_fen
    @inc affinity_fen
    Honest weight. Two lumps, river-washed, no lies in them. Your smith will know the difference — which is more than I can say for what walks the roads these days.
    There is a dealer working the valleys. Ea-Nasir, he calls himself. If he offers you copper — count twice. Buy never.
    @endscene
> "This season I come only to see and be seen."
    @set visited_fen
    A careful answer. Careful men live long and trade small. Come back with grain, grain-chief.
    @endscene
@end
