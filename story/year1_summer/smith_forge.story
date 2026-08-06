---
scene:   smith_forge
chapter: year1_summer
speaker: Smith
reads:   [forge_lit, smith_quest_done]
---

~ start
@if forge_lit
    Hear it roar? First fire in this pit in three years. Now bring me ore when you find a seller — an honest one, if the gods still make them.
    @endscene
@end
@if not smith_quest_done
    Still no timber sled, chieftain. The forge stays cold until then.
    @endscene
@end
The charcoal is stacked and the pit is dry. All it wants now is wind — and wind is young man's work.
@choices
> "Show me the bellows."
    @set bellows_started
    Two hands on the arms. When the fire dims, you pump. Simple as breathing — until your arms disagree.
    @endscene
> "Later. The fields need me."
    The fire has waited three years. It can outlast your barley too.
    @endscene
@end
