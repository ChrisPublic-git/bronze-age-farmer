---
scene:   mara_council
chapter: year3_winter
speaker: Elder Mara
reads:   [relocation_stance, year3_council_done]
---

~ start
@if year3_council_done
    The council has spoken and the winter is for preparing. Spring decides the rest.
    @endscene
@end
@if relocation_stance
    The elders howled, as promised. And then they packed, as promised. Come thaw, the scouting caravan crosses the wall for good ground.
    One cart. Six baskets' weight and no more — the fords allow nothing else. So choose what the caravan is FOR, chieftain.
    @choices
    > Load seed-grain and tools. We go to build.
        @set caravan_load
        @set year3_council_done
        Builders, then. Hungry builders, if the hunting runs thin — but fields where we land. Your father's son.
        @endscene
    > Load food and fodder. We go to survive the going.
        @set caravan_load = 2
        @set year3_council_done
        Fed, slow, and safe. No one buried on the road. There are worse doctrines, chieftain.
        @endscene
    > Load bronze and gift-goods. We go to be welcomed.
        @set caravan_load = 3
        @set year3_council_done
        Politics on a cart. If the fens and the lake speak for us, every door on the river opens. If they do not — we arrive rich and friendless.
        @endscene
    @end
@else
    You chose the fathers' ground, so the ground must be made to hold us. That means the fens' fish, the lake's tin, and every neighbor's goodwill — bound tight.
    Winter is for choosing where the first envoy goes when the ice breaks. Choose, chieftain.
    @choices
    > Bind the fens first. Grain for fish, sworn yearly.
        @set ally_focus
        @set year3_council_done
        Senna deals true and remembers kindness. A good first knot.
        @endscene
    > Bind the lake first. Tin terms, sworn at the pass.
        @set ally_focus = 2
        @set year3_council_done
        Hard bargainers respect early arrivals. Bring the ingot and your best face.
        @endscene
    @end
@end
