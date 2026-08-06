---
scene:   smith_sword
chapter: year3_fall
speaker: Smith
reads:   [affinity_smith, sword_forged]
---

~ start
@if sword_forged
    Sky-iron edge, valley-bronze spine, and the Seven Sisters cut into the hilt. When folk see it, they see every hand that made it. That is the whole trick of banners, chieftain.
    @endscene
@end
@if expr: InventoryManager.count("sky_iron") == 0
    The sky-stone still sleeps out in the deep woods, chieftain. Fetch it home, and then we will talk about legends.
    @endscene
@end
@if affinity_smith >= 5
    When you were a green boy with a timber sled, I thought this valley was finished. I have never been so glad to be a fool. Reckon this blade the apology I owe you.
@elif affinity_smith >= 3
    We have kept a forge lit together three years, chieftain — longer than most marriages in this valley. Let us make a thing that outlasts us both.
@end
The sky-iron is stubborn. It does not melt — it ARGUES. But hammered hot against a bronze spine... this could be a blade no valley on this river has seen.
Give me the word and three days of charcoal. And I want the Sisters on the hilt. Your father would ask it.
@choices
> "Forge it. The Sisters on the hilt."
    @take sky_iron 1
    @give meteor_sword 1
    @set sword_forged
    @inc affinity_smith
    Three days, then. When I hand it back it will not be mine, and not quite yours either. It will be the VALLEY'S. That is what makes it worth carrying.
    @endscene
> "After the harvest. The fields come first."
    Spoken like a farmer. Fine. The sky has waited this long — it can wait for barley.
    @endscene
@end
