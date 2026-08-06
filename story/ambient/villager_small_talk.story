---
scene:   villager_small_talk
chapter: ambient
reads:   [chieftain, fraud_revealed, raid_won]
---

~ start
@if raid_won
    @raw % Villager: Chieftain. I was on the line, you know. Well — near the line. Adjacent to it. My war-song was VERY loud.
    @raw % Villager: We held, chieftain. I personally frightened at least one raider. Possibly with my face.
    @raw % Villager: They ran off in the end. I like to think my shouting helped point them the right way — away.
    @endscene
@end
@if fraud_revealed
    @raw % Villager: Morning, chieftain. No collectors today? A joke. A SMALL joke. Please do not raise the count.
    @raw % Villager: I paid my share, chieftain. Most of it. The honest portion of most of it.
    @raw % Villager: Whatever the tally-men told you, I am certain it was a misunderstanding. On their part.
    @endscene
@end
@if chieftain
    @raw % Villager: Chieftain. The soil is thin, but the pot still boils. That is more than some years gave your father.
    @raw % Villager: We manage, chieftain. Lean, but managing. Ask again tomorrow and I may say otherwise.
    @raw % Villager: Your father walked this same path at your age. Wore the same worried look, too.
    @endscene
@end
@raw % Villager: Cold enough to crack a quern-stone. Keep the fire fed, young master.
@raw % Villager: Wind's got teeth today. Best not linger out here, young master.
@raw % Villager: Frost on the thatch again. Winter's not done teasing us.
@endscene
