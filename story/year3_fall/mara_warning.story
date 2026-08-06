---
scene:   mara_warning
chapter: year3_fall
speaker: Elder Mara
reads:   [raid_started, raid_won]
---

~ start
@if raid_won
    They broke on us like river ice, chieftain. The valley will tell this harvest for fifty years.
    @endscene
@end
@if raid_started
    They are on the river road! The horn, chieftain — the village listens for YOU!
    @endscene
@end
It has come, as the bard sang it. Raiders on the river road — displaced men, burnt-land men, driven ahead of the kingdom's spears and hunting a soft harvest.
The children know their call and are already behind the hearth-walls. The grown ones know theirs. The village waits on one thing only — its chieftain's breath.
@choices
> "Sound the muster."
    @set raid_started
    HORNS AND HANDS! Little ones to the hearths — the rest of you, to your chieftain!
    @endscene
> "Not yet. Let me walk the line first."
    Walk fast, chieftain. Fear walks faster.
    @endscene
@end
