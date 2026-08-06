---
scene:   wall_gate
chapter: year2_winter
reads:   [scouted_beyond]
---

~ start
@if scouted_beyond
    @raw The gate stands open now. The path runs east — woods first, then the river bending toward the fens. Spring will carry the journey onward.
    @endscene
@end
@raw The wall. Waist-high stone, older than the village, older maybe than the fields. Past it: the deep woods, and somewhere beyond, the fens.
@raw Crossing is not a stroll. It is a decision, and decisions eat provisions.
@choices
> Mount a scouting party, two measures of keeping-grain @if have dried_emmer 2
    @take dried_emmer 2
    @set scouted_beyond
    @set bear_territory_known
    @inc village_favor
    @raw Three of you go, with axes and cold bread. The woods are older in there. Something big has been marking the pines — claw-height of a standing man, and then some.
    @raw The hunters name it before anyone sees it. Old Mr. Brown, they say — the way you name a thing to make it smaller. It does not work.
    @raw But past the woods, out over the fens: smoke. Hearth-smoke, strings of it. Houses standing on legs in the water, just as the bard sang.
    @endscene
> Turn back. Winter is no season for thresholds.
    @raw The wall keeps what it keeps. The woods keep theirs.
    @endscene
@end
