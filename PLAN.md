# Last Light: game plan

A calm obby in a golden field where **the direction you look decides which stones are real**.
"Last Light" is a working title.

## What Relapse does (observed, not copied)

Sources: its Roblox listing, its badges, its listing images and two gameplay recordings.

| Part | What it does | What we take from it |
|---|---|---|
| Land | Wide soft terrain, low mounds, no walls in sight | Same feeling, our own land |
| Grass | Long golden grass that moves, dirt paths cut through it | Terrain grass at full length, plus wind |
| Light | Sun low and always in view, big lit clouds, thick warm haze | Golden hour, but our sun moves |
| Landmarks | Swing, slide, watchtower, wheel, table, spread out as silhouettes | Few, far apart, visible on the horizon |
| Play | Sit, pose, ragdoll, music, time badges | Not copied. This is where we differ |

## Our mechanics

1. **Look to the light (main mechanic).** Gold stones hold you while you look toward the sun.
   Blue stones hold you while you look away. You sometimes have to turn in mid-air.
2. **The grass catches you.** Falling never kills. You land in the field and can return to your last lantern.
3. **A sun everybody shares.** It sinks for the whole server. Every lantern somebody lights lifts it a little.
4. **Blue hour.** If the sun does go down, there is one minute of fireflies, and every stone holds.
5. **Updrafts.** Columns of wind that carry you up, used in the third course.
6. **The kite.** Light all nine lanterns and you can glide over the field by holding jump.

## Courses

| Course | Teaches | Lanterns |
|---|---|---|
| 1. The Way Out | Walk toward the sun on gold, come back on blue | 3 |
| 2. Half Turn | Gold and blue alternate, across the light | 3 |
| 3. The Lift | Updrafts, narrow beams, both colours | 3 |

## The world

Low hills, a pond that catches the sun, a big tree with a swing, benches, a line of telephone
poles, dirt paths, and a lookout deck at the end of every course.

## Build rules

- The land and the courses come from code, so every change is a readable commit.
- Every jump is checked by a test against the real walk speed, jump height and gravity.
- No free models. The only outside code is WindShake (MIT), kept with its licence.

## Later, not in version 1

Notes players leave for each other (needs Roblox text filtering), photo mode, badges, more courses.
