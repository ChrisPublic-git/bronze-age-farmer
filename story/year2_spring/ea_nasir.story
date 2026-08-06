---
scene:   ea_nasir
chapter: year2_spring
speaker: Ea-Nasir
reads:   [bought_ea_nasir, visited_fen]
---

~ start
@if bought_ea_nasir
    Complaints? No, no, no. All sales are FINAL, as the river is wet. But for YOU, friend-chief — a discount on the NEXT ingot!
    @endscene
@end
Friend! Chieftain! What luck for you! Ea-Nasir, dealer in copper of the FINEST grade. Ask anyone. Ask anyone I have not yet met.
@if visited_fen
    The fen woman warned you about me? Slander. Professional jealousy! Her copper is wet. Mine has CHARACTER.
@end
@choices
> Buy two ingots of "finest" copper for two measures of grain @if have emmer 2
    @take emmer 2
    @give ea_nasir_copper 2
    @set bought_ea_nasir
    A wise investment! Note the weight! The color! Do not note the smell. Farewell, friend — I have MANY appointments.
    @endscene
> "The fens sell honest ore. Why would I buy yours?"
    @set refused_ea_nasir
    Honest! HONEST! Honesty does not build empires of commerce, chief. When you are ready for AMBITIOUS copper, Ea-Nasir will be... around.
    @endscene
@end
