---
scene:   hunter_lessons
chapter: year3_summer
speaker: Tekem
reads:   [horn_received, war_games_done]
---

~ start
@if war_games_done
    The children know the calls better than the grown ones now. Good. Fear forgets slowest what it learned laughing.
    @endscene
@end
@if not horn_received
    You come to the meadow with empty hands? The horn, chieftain. Mara keeps it. I keep the songs.
    @endscene
@end
So. The horn comes back to the meadow. Three calls kept us alive when I was young — ONE LONG to gather, THREE SHORT to strike, SHORT-SHORT-LONG to scatter home.
Saying is not knowing. The children are set for war games — strawmen for raiders, and those circus folk of yours playing bandit-chief like they were born to it. Suspiciously like it.
@choices
> "Sound the games. I'll call the drills."
    @set war_games_started
    Then breathe deep and mean it. A horn half-blown teaches half a lesson.
    @endscene
> "Later. Let me practice the breathing first."
    The strawmen are patient. The season is not.
    @endscene
@end
