---
scene:   mara_reckoning
chapter: year1_fall
speaker: Elder Mara
reads:   [festival_done, harvest_blessing]
---

~ start
@if not festival_done
    Harvest moon, chieftain. Cut what stands, dry what you cut — and when the granary knows its count, we hold the festival. The valley needs the old rites more than it will admit.
    @choices
    > "Begin the festival at the hearth." @if have emmer 2
        @take emmer 2
        @set festival_started
        Two measures for the fire. Throw true, chieftain — the whole village is watching. And so is the valley.
        @endscene
    > "Not yet. The fields are still standing."
        Then cut them. Frost does not wait on ceremony.
        @endscene
    @end
@end
The rites are kept. Now hear the year's truth, and hear it plain.
@if harvest_blessing >= 2
    The fire took the offerings well. Folk will sleep easier — and seed sown with hope grows deeper roots. Even I believe that, some years.
@else
    The fire sputtered, and folk saw it sputter. Rites half-kept are doors half-closed, chieftain.
@end
Elder Mara: But no rite changes this: the land is thin. Three harvests more, maybe four, and this soil gives nothing. Your father knew it. Now you do.
@set year1_reckoning
Winter first. Then we speak of what lies past the river and the wall.
@endscene
