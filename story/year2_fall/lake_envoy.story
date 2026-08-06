---
scene:   lake_envoy
chapter: year2_fall
speaker: Lake Envoy
reads:   [affinity_lake, lake_contact, tin_rumor]
---

~ start
@if lake_contact
    @if affinity_lake >= 1
        The bronze-chief. The pass-wardens know your name now — serious men cross faster, and pay a lighter toll for it.
    @end
    The terms stand, valley-chief. First thaw. Grain, and proof of bronze-work. The passes open for serious people.
    @endscene
@end
I speak for the lake village above the passes. We heard two things of this valley — that it grows grain, and that it deals with the fen-folk as equals. Both interest us.
Winter closes the passes behind me tonight. Men who cross alone after first snow are found in spring. Still crossing.
@set lake_contact
@if tin_rumor
    Your smith wants tin. Everyone's smith wants tin. Tin is why the passes have tolls — and tolls are why the lake village eats well.
@end
@choices
> Show the bronze ingot @if have bronze_ingot 1
    @inc affinity_lake
    @set tin_promise
    ...Valley-poured. Huh. Then hear the terms, bronze-chief. Come at first thaw with grain and bronze-work, and the lake will talk tin. Cross unserious, and you have wasted a mountain.
    @endscene
> "Tell your village the valley will send word."
    Word is wind. Grain is grain. Send whichever you can spare, valley-chief.
    @endscene
@end
