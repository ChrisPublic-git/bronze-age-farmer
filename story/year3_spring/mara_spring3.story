---
scene:   mara_spring3
chapter: year3_spring
speaker: Elder Mara
reads:   [ally_focus, caravan_load, relocation_stance, spring3_done]
---

~ start
@if spring3_done
    The season is spent, chieftain. Summer will spend us next.
    @endscene
@end
@if relocation_stance
    @set spring3_done
    @set scout_site_found
    The caravan crossed at thaw, and word came back by runner: good ground northeast, past the birch water. Deep soil, a high bank, a spring that does not freeze.
    @if caravan_load
        Your builders have already broken the first field there. Hungry, as promised — and singing anyway.
    @elif caravan_load == 2
        Slow going, but every soul arrived fed. No graves on the road, chieftain. Remember that price when others count faster.
    @else
        The gift-bronze opened every door on the river. Three villages now speak our name kindly. Friendship is a field too.
    @end
    Now the true question ripens. When the harvest ends — who moves, and who stays?
    @endscene
@end
@set spring3_done
@if ally_focus == 2
    @set lake_pact
    @inc affinity_lake
    @give tin_ore 1
    The envoy came back from the pass with sworn terms — and with THIS. Tin, chieftain. The Smith wept, then swore it was the smoke.
@else
    @set fen_pact
    @inc affinity_fen
    The fens swore the grain-for-fish pact at their own hearth. Senna sends word: the river remembers its friends.
@end
Bound tighter, as you chose. The valley holds — this year.
@endscene
