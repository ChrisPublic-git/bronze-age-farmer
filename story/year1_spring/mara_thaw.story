---
scene:   mara_thaw
chapter: year1_spring
speaker: Elder Mara
reads:   [seeds_given]
---

~ start
@if seeds_given
    The Sisters have set, chieftain. Every seed in the ground before the moon fills.
    @endscene
@end
Thaw. You can smell it — the river talking again under the ice.
Look up tonight. The Seven Sisters are gone from the sky. Your father would tell you what that means.
@choices
> "When they go from the sky, you plant."
    So he did teach you. Here — the seed grain we guarded all winter. Six measures. Spend them like they were blood.
    @give emmer_seed 6
    @set seeds_given
    @inc village_favor
    And chieftain — the river road is open again. If men come asking the king's tribute, count twice and pay once.
    @endscene
> "It means winter is finally over."
    It means SOWING. Here — the seed grain, six measures. In the ground before the moon fills, or we starve twice.
    @give emmer_seed 6
    @set seeds_given
    And mind the river road. Tribute men come with the thaw. Count twice, pay once.
    @endscene
@end
