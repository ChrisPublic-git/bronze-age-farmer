---
scene:   false_collectors
chapter: year1_spring
speaker: Collector
reads:   [false_tribute_done]
---

~ start
@if false_tribute_done
    Our business is concluded, chieftain. The kingdom thanks you. The kingdom is very... thankful.
    @endscene
@end
Hail, chieftain! Collectors of the king's tribute, come down the river road — regular as the thaw itself!
The assessment for your... charming little valley: four measures of grain. The king's scale never lies.
@choices
> Pay the four measures @if have emmer 4
    @take emmer 4
    @set false_tribute_done
    @set false_tribute_paid
    Weighed and — yes, well. Close enough. A receipt? Ah. The king finds writing... vulgar. Farewell!
    @endscene
> "The count is ready. Show me the king's seal first."
    @set false_tribute_done
    @set false_tribute_refused
    The SEAL. Of course. It is... being polished. A magnificent seal. Blinding, when polished. We shall return when it shines!
    @endscene
> Stall them and send for Elder Mara
    @set false_tribute_done
    @set false_tribute_refused
    No, no — no need to trouble the elders. Old eyes, fine scales, you understand... In fact, we are TERRIBLY behind schedule. Good day!
    @endscene
@end
