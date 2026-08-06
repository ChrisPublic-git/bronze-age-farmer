---
scene:   mara_reckoning2
chapter: year2_fall
speaker: Elder Mara
reads:   [festival_done, harvest_blessing]
---

~ start
@if not festival_done
    Second harvest moon. The village watches you differently now, chieftain — bronze at your belt, fen-grain in the racks. Rites kept by a strong hand mean more, not less.
    @choices
    > "Begin the festival at the hearth." @if have emmer 2
        @take emmer 2
        @set festival_started
        Two measures to the fire, then. Show them the year's fear has an ending.
        @endscene
    > "Not yet."
        Frost does not wait on ceremony. You know this verse already.
        @endscene
    @end
@end
Rites kept. Now the count — and the harder question underneath it.
@if harvest_blessing >= 2
    The fire leapt for you again. Folk sleep with both eyes shut. Some winters, that is worth more than the grain.
@else
    The fire sputtered, and folk counted the sparks. A chieftain's luck is village property, fair or not.
@end
Here is the truth. The soil gave less than last year, and last year gave less than the year before. Two harvests more, chieftain. Perhaps three.
@choices
> "Then in spring we scout ground beyond the wall for a new village."
    @set relocation_stance
    @set year2_reckoning
    Said plainly. Your father never could. I will start the elders on it — they will howl, and then they will pack.
    @endscene
> "We stay. This is our fathers' ground, and we will make it feed us."
    @set relocation_stance = 2
    @set year2_reckoning
    Roots are a fine thing to honor and a poor thing to eat. But it is YOUR call — that is what chieftain means. Then we will need the fens, the lake folk, and every rite kept perfectly.
    @endscene
@end
