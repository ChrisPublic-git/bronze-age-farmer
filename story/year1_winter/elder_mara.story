---
scene:   elder_mara
chapter: year1_winter
speaker: Elder Mara
reads:   [elder_blessing, father_died]
---

~ start
@if not father_died
    The chieftain is asking for you. Go to him. Nothing else matters tonight.
    @endscene
@end
So. Chieftain at eighteen. Your father led forty winters, and still the hunger found us twice.
@if elder_blessing
    The count, chieftain. Keep the count. Thaw is coming, and the river road with it.
    @endscene
@end
@choices
> "I know the granary count. A quarter full, twelve hearths, ninety days of frost left."
    @inc village_favor
    @set elder_blessing
    ...He taught you the numbers, at least. Very well. The elders will not stand against you. Yet.
    One more thing, and hear it well. At first thaw the tribute men come down the river road. Have the count ready — they weigh honesty like tin.
    @endscene
> "Perhaps the elders should manage the stores until spring."
    @set elder_blessing
    Careful. Hand us the storehouse keys now, and you will knock at your own door forever after.
    @endscene
@end
