---
scene:   herald_ultimatum
chapter: year3_fall
speaker: Herald
reads:   [fen_pact, lake_pact, scout_site_found, valley_answered]
---

~ start
@if valley_answered
    The terms are sealed and ride south tonight. The king's court will speak of this valley — and court gossip is its own kind of wall. Enjoy it.
    @endscene
@end
Chieftain. I bring the word of the shining city — carried politely, as word between powers ought to be.
Herald: The king's assessment: this valley, the fens, and the lake pass under the crown's protection. Tribute assessed yearly. Garrisons welcomed warmly. And gratitude, always, for the crown's peace.
I watched your harvest of raiders from the far bank. It changes the arithmetic — I admit it plainly. So the king permits a question he permits rarely: what does the valley say?
@choices
> "The three villages answer as one: no." @if expr: GameState.get_var("fen_pact") == 1 or GameState.get_var("lake_pact") == 1
    @set ending_choice
    @set valley_answered
    ...As one. The fens' oath, the lake's toll-men, and a blade with stars on the hilt. (He writes it down.) The king does not tax what defends itself, chieftain. He negotiates with it.
    Expect merchants, not garrisons. Congratulations — you have become inconvenient to conquer and profitable to befriend. Few valleys thread that needle.
    @endscene
> "The valley pays, and endures. As it always has."
    @set ending_choice = 2
    @set valley_answered
    A sensible answer, plainly given. The count will be fair — I will see to the first one myself, and honest counting is a habit that spreads slowly but does spread. Endure well, chieftain.
    @endscene
> "Tax a village you can find, herald." @if scout_site_found
    @set ending_choice = 3
    @set valley_answered
    (He looks at the packed sledges, the counted baskets, the swept hearths — and laughs, once.) The crown taxes PLACES, chieftain. You have decided to be a PEOPLE instead. Vexing. Genuinely vexing.
    @endscene
@end
