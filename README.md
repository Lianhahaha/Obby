# Last Light

A calm Roblox obby in a golden field. Gold stones hold you while you look at the sun.
Blue stones hold you while you look away. See [PLAN.md](PLAN.md) for the full design.

## Open it

1. Run `dev/build.sh`. It needs [Rojo](https://github.com/rojo-rbx/rojo) and [Lune](https://github.com/lune-org/lune).
2. Open `build/LastLight.rbxlx` in Roblox Studio and press Play.

The land is built by code when the game starts, so the file looks empty in Studio until you press Play.
To see it while editing, copy `build/LastLightDev.rbxm` into Studio's plugins folder.

## Controls

| | Keyboard | Touch |
|---|---|---|
| Run | Left Shift | Run button |
| Back to your last lantern | R | Back button |
| Kite, after all nine lanterns | Hold Space in the air | Hold jump in the air |

## Where things are

| File | What it decides |
|---|---|
| `src/shared/Config.luau` | Every number, sound and line of text |
| `src/shared/Land.luau` | The shape of the hills, pond and paths |
| `src/shared/Courses.luau` | The three courses, one row per stone |
| `src/server/World.luau` | Builds everything you see |
| `src/client/Look.luau` | The looking rule |
| `src/client/Sky.luau` | The colours of golden hour and blue hour |

## Tests

- `lune run tests/courses.luau` checks that every jump can be made.
- `build/LastLightTest.rbxlx` plays all three courses by itself in Studio. It needs the dev plugin.

## Outside code

[WindShake](https://github.com/boatbomber/WindShake) by boatbomber, MIT licence, in `vendor/WindShake`.
