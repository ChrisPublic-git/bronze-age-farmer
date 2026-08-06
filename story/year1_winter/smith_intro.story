---
scene:   smith_intro
chapter: year1_winter
speaker: Smith
reads:   [smith_quest_done, village_favor]
---

~ start
@if smith_quest_done
    The forge breathes again. Bring me ore worth the charcoal — and pray it is not from that Ea-Nasir.
    @endscene
@end
Cold forge, colder winter. No tin left in the whole valley, boy.
@if village_favor > 0
    ...Though folk say you kept the grain store honest through the hunger. Maybe you are not hopeless.
    Bring me a sled of timber — ten good logs — and I will show you what a bellows is for.
    @choices
    > Hand over the timber sled @if have timber 10
        @take timber 10
        @set smith_quest_done
        @inc affinity_smith 2
        ...Dry, straight, and none of it green. Your father's son after all.
        Come at dawn. We relight the forge, and you will work the bellows until your arms learn the song.
        @endscene
    > Ask about the forge
        @inc affinity_smith
        Bellows, charcoal, and two strong arms. We have none of the three.
        @endscene
    > Leave quietly
        @endscene
    @end
@else
    And I do not waste what breath I have on an untested chieftain.
    @choices
    > Ask about the forge
        @inc affinity_smith
        Bellows, charcoal, and two strong arms. We have none of the three.
        @endscene
    > Leave quietly
        @endscene
    @end
@end
