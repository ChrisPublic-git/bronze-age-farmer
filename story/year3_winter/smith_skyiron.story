---
scene:   smith_skyiron
chapter: year3_winter
speaker: Smith
reads:   [affinity_smith, meteor_fallen, sky_iron_pledged]
---

~ start
@if not meteor_fallen
    Quiet winter. Good. Quiet winters mean the forge and I grow old politely together.
    @endscene
@end
@if sky_iron_pledged
    When the snow breaks, chieftain. Sky-iron waits better than we do — it has had practice.
    @endscene
@end
@if affinity_smith >= 4
    Sit — no, you never sit, your father never sat either, good. Then hear a smith who has trusted three chieftains and buried two of them.
@end
You saw it. The whole valley saw it. That was no falling star, chieftain — that was METAL. Iron that fell already smelted, straight from the gods' own crucible.
Bronze bends, bronze breaks, and bronze begs for tin we do not have. But sky-iron... a blade of that would name this valley for a thousand years.
@choices
> "When the snow breaks, we go to the deep woods and take it."
    @set sky_iron_pledged
    @inc affinity_smith
    Then I build the sled and say nothing to the hunters. But mind the wood's owner, chieftain. Bears do not sell, and they do not haggle.
    @endscene
> "It fell in Old Mr. Brown's wood. It can stay there."
    Spoken like a man fond of his limbs. But think on it through the frost — the stone will not walk away. The bear might.
    @endscene
@end
