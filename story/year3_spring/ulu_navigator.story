---
scene:   ulu_navigator
chapter: year3_spring
speaker: Ulu
reads:   [affinity_ulu, kingdom_rumor, ship_pledged]
---

~ start
@if ship_pledged
    @if affinity_ulu >= 1
        You keep coming down to the water to check on us. I have started to expect it — and I expect no one, as a rule.
    @end
    High tide, midsummer, every strong back the valley can spare. My captain holds the ship until then — and holds her temper, which is harder.
    @endscene
@end
You are the valley chieftain? Ulu. Navigator of the ship aground in your estuary — forty oars, out of the far coast, riding too deep with copper and tin when the wind died on us.
I have the charts, the tide-count, and a captain who trusts me. What I do not have is time. The kingdom's galleys "assist" becalmed traders, and their assistance is measured in confiscation.
@if kingdom_rumor
    You know their counting already, I hear. Then you know why I came upriver — looking for a village they have not yet bought.
@end
@choices
> "At high tide, midsummer, the valley will help refloat her."
    @set ship_pledged
    @inc affinity_ulu
    Plainly said and quickly, like someone who means it. My captain will want to meet you. Bring rope, chieftain. Bring ALL the rope.
    @endscene
> "The valley has fields to plant. I can promise nothing yet."
    Fields feed villages; cargo feeds kingdoms' envy. Plant, then decide. The tide-count gives me twenty days of patience — I will be here.
    @endscene
@end
