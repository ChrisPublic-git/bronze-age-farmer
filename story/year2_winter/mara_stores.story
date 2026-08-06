---
scene:   mara_stores
chapter: year2_winter
speaker: Elder Mara
reads:   [year2_stores_counted]
---

~ start
@if year2_stores_counted
    The count is the count, chieftain. Spring will tell the rest.
    @endscene
@end
Second winter. Let us see what your first year actually fed.
@set year2_stores_counted
@if have dried_emmer 3
    @inc village_favor
    Dried grain in the racks, sealed and counted. The village eats thin, but it eats. Even the old ones have stopped muttering. Mostly.
    You did what the rites and the sickle allowed. The rest is the soil's fault, and the soil has no shame.
@else
    @dec village_favor
    @set lean_winter
    Racks half-empty. We will be eating seed-hope and boiled bark by thaw, and folk will remember whose year it was.
@end
And chieftain — the wall. The hunters say you have been looking at it. Your father looked at it the same way, his last winter.
@endscene
