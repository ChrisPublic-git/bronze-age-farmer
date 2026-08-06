---
scene:   ulu_refloat
chapter: year3_summer
speaker: Ulu
reads:   [affinity_ulu, ship_pledged, ship_refloated]
---

~ start
@if ship_refloated
    @if affinity_ulu >= 2
        My captain asked what manner of chieftain hauls a stranger's ship off a bar for nothing. I told her — the manner worth crossing a sea for. She agreed, and she agrees with no one.
    @end
    She swims. My captain has renamed her luck after your valley — sailors are sentimental about rescues and stingy about everything else.
    @endscene
@end
@if not ship_pledged
    The tide-count runs out, chieftain. No pact was made with your valley — but the water does not care about pacts. High tide is TONIGHT.
    @choices
    > "The valley hauls tonight. All of us."
        @set ship_pledged
        Late friends pull hardest, they say. Prove it. Bring rope.
        @endscene
    > "I cannot spare the backs."
        Then wish us a kind current — and forget you ever saw the cargo.
        @endscene
    @end
@end
High tide, as counted. Forty backs on the ropes, and your circus folk bawling a work-song that made the kingdom's tide-watcher laugh until he watched nothing at all.
She came off the bar at the third heave. My captain sends this — and her word with it, which she has never once broken in my hearing.
@give copper_ore 2
@give glass_beads 3
@set ship_refloated
@inc affinity_ulu
@inc affinity_troupe
We stay through the fall — there are charts to redraw, and a debt to sit with. The captain wants to meet the chieftain who answers becalmed strangers. Few do, these years.
@endscene
