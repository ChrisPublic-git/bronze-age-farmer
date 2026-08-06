---
scene:   bard_return
chapter: year2_winter
speaker: Bard
reads:   [fen_contact, scouted_beyond]
---

~ start
@if fen_contact
    The fen-folk expect you when the ice breaks, chieftain. Bring grain — and your best manners. Trade is a song with strict verses.
    @endscene
@end
Back again, with colder feet and warmer news! I wintered three nights in the fen village, chieftain.
@if scouted_beyond
    And they know of YOU. Your scouts were seen from the water. The fen-folk see everything from the water.
@end
Their forge-mistress asks after your village. They are short of grain; you are short of metal. I believe that is what traders call a beginning.
@choices
> Send a gift of keeping-grain with the Bard @if have dried_emmer 1
    @take dried_emmer 1
    @set fen_contact
    @inc affinity_fen
    Generous! I shall compose the gift a verse to travel in. Expect an answer when the river runs free.
    @endscene
> "When the ice breaks, I will go myself."
    @set fen_contact
    Bold! Then I will sing ahead of you. First impressions travel faster on music.
    @endscene
@end
