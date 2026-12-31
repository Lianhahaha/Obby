# Last Light

A Roblox place to sit around in under a burning orange and coral sky. Talk by the fire, swing under a world tree, ride warm air
up to its crown and glide down. When you want a game, walk to the Christmas lights and hop in Santa's sleigh.

## The sleigh

Six reindeer pull a sleigh and three carts, 14 seats in all. It leaves 20 seconds after the first person
sits down, flies round the tree and stops at three of these places, in a new order every trip:

| Stop | Rule |
|---|---|
| Silent Night | Walk while the bells ring, stand still when they stop |
| Lily Pond | Keep moving, the leaves sink behind you and rise again |
| The Warm House | Six houses, one will light up: find its sign in time |
| The Slope | Climb while giant baubles roll down |

If you lose a stop you are put back in the sleigh and ride on. Each stop you survive is one gift, and each
gift lights another lamp in the tree for everyone. The design is in [PLAN.md](PLAN.md).

## The old gate

A stone arch with runes cut into it stands at the end of a side path. Walk through the violet light to reach
the only obstacle course in the game, "The Way Out". The gate on its last deck brings you home.

## Open it

1. Run `dev/build.sh`. It needs [Rojo](https://github.com/rojo-rbx/rojo) and [Lune](https://github.com/lune-org/lune).
2. Open `build/LastLight.rbxlx` in Roblox Studio and press Play.

The land is built by code when the game starts, so the file looks empty in Studio until you press Play.
To see it while editing, copy `build/LastLightDev.rbxm` into Studio's plugins folder.

## Controls

| | Keyboard | Touch |
|---|---|---|
| Run | Left Shift | Run button |
| Glide | Hold Space in the air | Hold jump in the air |
| Back to the start, or to your last lantern behind the gate | R | Back button |

## Where things are

| File | What it decides |
|---|---|
| `src/shared/Config.luau` | Speeds, waiting times, sounds and lines of text |
| `src/shared/Land.luau` | The flat land, its small hills, the pond, the paths and where the forest stands |
| `src/shared/Flight.luau` | The route the sleigh flies |
| `src/shared/Courses.luau` | The course behind the gate, "The Way Out" |
| `assets/Nature.rbxm` | The scanned plants and rocks, scaled and placed by `Forest.luau` |
| `src/server/World.luau`, `Trees.luau`, `Forest.luau` | The field, the giant trees and the one forest of about 1,400 trees |
| `src/server/Portals.luau`, `src/client/Gate.luau` | The gate: stones, runes, light and travelling |
| `src/server/Christmas.luau` | Santa's clearing: lights, trees, pool, arch, cocoa stall |
| `src/server/SleighModel.luau` | Reindeer, sleigh and carts |
| `src/server/Trip.luau` | Boarding, flying, stopping, coming home |
| `src/server/Stops/` | One file for each mini game |
| `src/client/Nature.luau` | Spring physics: grass bends under feet, trees sway, shake when hit and lose leaves |
| `src/client/Sky.luau` | The burning sky, the colours of the stops and of the place behind the gate |
| `src/client/Hud.luau` | Everything written on the screen |

To add a mini game, copy a file in `Stops/` and add it to the `STOPS` list in `Trip.luau`.

## Tests

- `lune run tests/courses.luau` checks that every jump on the course can be made and that the land is clear.
- `build/LastLightRobot.rbxlx` plays the course and two sleigh trips by itself in Studio. It needs the dev plugin.

## Outside code

Trees, bushes, flowers, rocks and bark: the free [Forest Pack](https://create.roblox.com/store/asset/6432306802) by Roblox, packed in `assets/Nature.rbxm`.
The sky is a free skybox from the Roblox Creator Store (images 2673270998 to 2673271813).
