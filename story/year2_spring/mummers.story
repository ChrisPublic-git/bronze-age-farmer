---
scene:   mummers
chapter: year2_spring
speaker: Healer
reads:   [affinity_troupe, fraud_revealed, mummers_reencountered]
---

~ start
@if mummers_reencountered
    @if affinity_troupe >= 1
        For you, patron — the good wine, the one we do not water. Sit, sit. The show is free to friends of the troupe.
    @end
    The chief who counts twice! Our FAVORITE audience. No, no — today we sell nothing. Today we rehearse.
    @endscene
@end
Approach, approach! Wandering healers, blessed in seven valleys! Today only: the tincture that cures toothache, fear of geese, and disappointing sons!
@choices
> "Nice robes. Better than the tax-collector costumes." @if fraud_revealed
    @set mummers_reencountered
    @inc affinity_troupe
    ...Ah. AH. The vale of the double tribute! Chief, in our defense — you paid BEAUTIFULLY. Not one voice cracked. Art was made that day.
    Peace, then? Peace. No tinctures for you, no soldiers for us. And should you ever need a crowd distracted, a wall climbed, or a very convincing funeral... the troupe remembers its patrons.
    @endscene
> Buy nothing and keep walking
    @set mummers_reencountered
    A tough crowd! We respect that. We PREFER that. See you at the next festival, chief.
    @endscene
@end
