---
scene:   real_collectors
chapter: year1_spring
speaker: Taxman
reads:   [false_tribute_paid, fraud_revealed]
---

~ start
@if fraud_revealed
    The ledger is amended. Next spring, chieftain, know a king's seal when you see one.
    @endscene
@end
Chieftain. Tribute assessment, by seal of the king. Four measures of grain, as every spring.
@if false_tribute_paid
    @choices
    > "...We already paid. Men came at first thaw. They had a scale."
        @set fraud_revealed
        @dec village_favor
        @take timber 4
        Men. With a scale. And no seal. (He does not laugh. Somehow that is worse.)
        You paid mummers, chieftain. Traveling players. They worked the whole river road this thaw — robes, scale, and all.
        The king's count still stands. We take it in timber this year, since your grain has run off to join the circus.
        @endscene
    @end
@else
    @choices
    > "Show the seal, and the count is yours."
        @set fraud_revealed
        @inc village_favor
        Taxman: (He shows it without a word. It is heavier than it looks.)
        Hm. The last three villages paid a wagon of mummers dressed as us. You counted twice. The king remembers such villages.
        Four measures. And chieftain — the mummers went upriver. If they cross your path again, the king pays well for word of them.
        @endscene
    @end
@end
