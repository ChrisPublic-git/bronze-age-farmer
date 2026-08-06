---
scene:   mara_sowing2
chapter: year2_spring
speaker: Elder Mara
reads:   [seeds_given_y2, visited_fen]
---

~ start
@if seeds_given_y2
    Seed is in the ground or it is wasted daylight, chieftain.
    @endscene
@end
Second sowing. You know the rule by now — Sisters gone, seed in.
@give emmer_seed 4
@set seeds_given_y2
@if visited_fen
    The village talks of nothing but the fens. Houses on water! Copper for grain! Careful, chieftain — hope is a crop that wants watering too.
@end
@endscene
