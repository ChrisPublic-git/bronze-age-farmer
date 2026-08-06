---
scene:   deep_woods
chapter: year3_spring
reads:   [expedition_started, sky_iron_pledged, sky_iron_taken]
---

~ start
@if sky_iron_taken
    @raw The woods are quieter now. Not empty — quieter. The sled tracks will show until the next snow.
    @endscene
@end
@if expedition_started
    @raw The trail is broken eastward. The stone waits in the clearing — and so, perhaps, does the wood's owner.
    @endscene
@end
@if not sky_iron_pledged
    @raw The deep woods keep their own counsel. Without the Smith's sled and a sworn purpose, crossing here is only trespass.
    @endscene
@end
@raw The snow has broken. The Smith's sled is waxed, the axes are honed, and the trail east goes dark under old pines.
@choices
> Lead the expedition to the fallen star
    @set expedition_started
    @raw You go quiet and single-file. Claw-marks stripe the pines at shoulder height. In the clearing ahead, something glitters black and green in a crater of steam-melted snow.
    @raw The wood smells of wet fur. He knows you are here.
    @endscene
> Not yet
    @raw The stone has waited since the sky. It can wait for you.
    @endscene
@end
