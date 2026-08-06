---
scene:   skystone
chapter: year3_spring
reads:   [bear_driven, sky_iron_taken]
---

~ start
@if sky_iron_taken
    @raw The crater is empty now, already filling with pine needles. In a hundred years, no one will know the sky touched here.
    @endscene
@end
@raw The sky-stone. Black skin, green-glinting fractures, heavier-looking than any stone has a right to be. The Sisters' corner of the sky, delivered.
@if not bear_driven
    @raw Somewhere close, a weight moves between the pines. The wood's owner has not yielded the clearing, and the stone cannot be worked loose while he circles.
    @endscene
@end
@choices
> Work the stone onto the sled @if bear_driven
    @give sky_iron 1
    @set sky_iron_taken
    @dec nature_favor
    @raw It takes four men, two levers, and every word your father taught you not to say. But it comes. The wood watches you take it, and keeps its opinion.
    @endscene
> Leave it for now
    @endscene
@end
