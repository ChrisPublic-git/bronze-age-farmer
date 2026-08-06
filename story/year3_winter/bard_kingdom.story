---
scene:   bard_kingdom
chapter: year3_winter
speaker: Bard
reads:   [fen_contact, lake_contact]
---

~ start
No song today, chieftain. Or... a colder one than usual.
I sang in a market town downriver, and a man in clean boots bought me wine to talk. He asked after three villages. By NAME, chieftain. The vale, the fens, the lake.
@set kingdom_rumor
@if fen_contact
    Senna's folk have heard the same. Clean boots on the fen paths, counting pile-houses.
@end
@if lake_contact
    And the lake watchers say the passes had visitors who paid the toll without haggling. Men who do not haggle are on someone's wages.
@end
The kingdom of the shining city is doing its counting, chieftain. Kingdoms count twice — once for wonder, and once for tribute.
@endscene
