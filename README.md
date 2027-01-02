# Last Light

A Roblox place to sit around in at golden hour, with a low glowing sun over rolling hills. Talk by the fire, swing under a world tree, ride warm air
up to its crown and glide down. The sleigh rides and the obstacle course are on hold and say "Coming soon".

## The land

Open grass that rolls like dunes: 72 hills, each with its own length, width, height, turn and bend (`Land.Hills`), and three lines
of ridges far off in the haze. The grass is long and golden (terrain grass: its colour is in `World.luau`, its length in `default.project.json`). Every path is paved with slate between brick edges.

## The playground

Before the front of the great tree stand two towers with a rope bridge between them, two slides, a ladder and steps, swings, two
seesaws, a roundabout, a boulder to climb and posts to hop along. Beside it is a small football pitch with goals that count; the
first side to reach ten wins.

## The sleigh

**On hold** (`SleighOpen = false` in `src/shared/Config.luau`): it stands there to be looked at, nobody can sit in it and no stop is built.
Set to true, it works like this:

Six reindeer in harness pull Santa's sleigh and three farm sledges, 14 seats in all. It leaves 20 seconds after the first person
sits down, flies round the tree and stops at three of these places, in a new order every trip:

| Stop | Rule |
|---|---|
| Silent Night | Walk while the bells ring, stand still when they stop |
| Lily Pond | Keep moving, the leaves sink behind you and rise again |
| The Warm House | Six houses, one will light up: find its sign in time |
| The Slope | Climb while giant baubles roll down |

If you lose a stop you are put back in the sleigh and ride on. Each stop you survive is one gift, and each
gift lights another lamp in the tree for everyone. The design is in [PLAN.md](PLAN.md).

You board from a wooden platform under the string lights. Beside it stand Santa's workshop, which you can walk into, with its
shelves of toys and a stove, a fire with log seats by the pool, and two nutcrackers that guard the arch. About 230 pines, birches
and maples stand round the clearing. Nothing but flowers grows on the way the sleigh flies out.

## The old forest

About 130 short, wide old trees with light between them (`src/server/Elder.luau`): thick stems with flat sides that bend on their way up, boughs that
run out into points, and long feathered leaves. Three kinds are cut once when the world is built and then only copied, so they are quick to draw.
Fog lies in the dips of the land and between the stems (`src/client/Fog.luau`).

Two leaning stems make the gate. The path goes on under a giant that fell long ago, past mushrooms, ferns and foxgloves, to a
glade with a fire, a teller's chair, bulbs on posts and a ring of stones with runes that glow.

Five nooks lie beside the path (`src/server/Nooks.luau`, places in `Land.Nooks`): a picnic with four in a row, hammocks, a camp
with two tents and a fire, swings in a meadow, and a lily pond with a pier and deck chairs.

## The tree village

Stairs wind up between the roots of the great tree to the market square, a round deck 164 studs across: a fire bowl with benches round it, benches at the rail that look out into the evening, trees in tubs, swings under wisteria,
hammocks, a flower cart and a telescope. Four log houses and a fairy court
hang in the branches round it: a hearth, a tea room, a story room and a dream room. Rope bridges join them to the
square and to each other. They dip under your feet, and the wind rolls them. Crowns, lanterns and leaves swing on springs too.

The house without walls is the **fairy court**: eight living stems under a roof of green and gold leaves, a floor laid as a flower, and four
long walnut settles in a square round a moonwell. A vein of light, bronze collars and a shield with a rune wind up every stem. Fairies live behind small doors in the bark and in acorns that hang from the boughs. They fly
about the village, look at whoever stands still, and dance over the well when people sit together: two for every guest.

## The garden, the hill and the falls

More than 3,000 flowers of fourteen kinds grow in drifts under the tree, with rose arches over the paths and maples for
shade. Butterflies go from flower to flower, and a walnut pavilion with a slate roof and a fire bowl seats fourteen. Behind it stands the one big
hill of this land. A path with rope and lamps climbs it to a bench over the valley. Water falls from the top, breaks on a
ledge, lands in a pool and runs away as a brook with steps and two arched bridges. Go through the falling water and see what
is behind it.

## The market square

A bear makes coffee, a fox bakes and an owl sells lights. They turn to look at you and wave when you come near.

- **Golden acorns** lie all over the land and pay for everything. New players start with 10.
- **Cups and cakes** are sipped and bitten in your hand. A honey latte makes you faster, a balloon lets you jump higher, and
  two people who hold cups near each other say cheers and both get acorns.
- **The wishing pool** gives acorns once a day, more for every day in a row.
- **The stamp book** has eleven places. A full book earns the golden trail. Trails and fireflies are kept for good.
- **Four in a row**: sit down alone to play the owl, or across from somebody.
- **Bell tiles** on the stage ring under your feet, and everybody hears them.
- **Two lines** run down to the campfire and to Santa's clearing. Warm air beside the square brings you back up.

Prices and rewards are in `src/shared/Market.luau`.

## The Heartwood Library

A door in the trunk, between the café and the wishing pool, opens to a round library on two floors. On eight stands lie
whole books that are centuries old: the Eddas, the Odyssey, the Tao Te Ching, Aesop's Fables, Meditations, the Enchiridion,
the Analects and The Art of War. Take one, carry it wherever you like under the crown, and read it page by page. It keeps
your place. Carried out of the shade of the tree, a book flies home.

Deep leather chairs stand round the middle, a carpet runs up the stair, and over the candles the planets turn under a window
of coloured glass.

## The old gate

**On hold** (`GateOpen = false` in `src/shared/Config.luau`): a shut stone door with cold runes, and nothing is built behind it. Set to true, and after
building the world again, it works like this:

A stone arch with runes cut into it stands at the end of a side path. Walk through the violet light to reach
the only obstacle course in the game, "The Way Out". The gate on its last deck brings you home.

## On phones

`src/client/Ease.luau` has four levels of detail, from potato to high. Computers start on the full one and phones on the middle one. A device that
stays below 26 frames a second for nine seconds steps down by itself, unless its player chose a level. The lower levels leave out what cannot be seen from
where you stand: small things far away, every second flower and cloud of leaves in the distance, trees deep in the forest,
the shadows of small things. Only the land around a player is sent to their device (streaming, set in `default.project.json`).
What stands behind a hill, the great trunk or the deck of the square is not drawn either (`src/client/Hidden.luau`); on weak phones
every second flower is left out for good, so none springs up before your feet; the middle of the forest is left out while its edge stands before it. The great tree is always
drawn whole. Land further than 448 studs leaves the device again, and a coarse copy of the hills stands in for it.
Solid wood shuts the library in, so from inside the land is not drawn, and from outside the library is not. Bridges nobody
stands on take turns to swing, and trees move less when a device is late.
`src/server/Near.luau` asks for the ground at the other end before anybody is carried there.

On phones, whoever stands on the market square is spared the top of the crown, far flowers and the boughs behind other boughs.

In a crowd, `src/client/Crowd.luau` lists everybody once per frame for all that needs to know where people are. Only the
nearest eight bodies can shake a tree, and people far away lose their shadows, trails and small accessories. Players walk through
each other (`src/server/People.luau`), so nobody is ever stuck in a doorway or on a bridge.

To try a level out while playing, set the attribute `EaseWish` on Workspace to 0, 1, 2 or 3.

The game has no settings of its own. It follows the Roblox menu: **Graphics Quality** 1-2 is potato, 3-4 low, 5-7 medium, 8-10
high, Automatic lets the game decide; **Volume** works as everywhere, and **Reduce motion** keeps trees and flowers still.

## Open it

1. Run `dev/build.sh`. It needs [Rojo](https://github.com/rojo-rbx/rojo) and [Lune](https://github.com/lune-org/lune).
2. Open `build/LastLight.rbxlx` in Roblox Studio and press Play.

The land is built by code when the game starts, so the file looks empty in Studio until you press Play.

To work inside one open Studio window, turn on its MCP server and start `python3 dev/live/bridge.py`. Run `dev/live/live.py library` once for the books. Then
`dev/live/live.py` puts the scripts on disk into the place, plays, stops and takes pictures (its first lines list the commands).
`dev/live/light.py` does the same for the light and the streaming in `default.project.json`.

## Controls

| | Keyboard | Touch |
|---|---|---|
| Run | Hold Left Shift | Run button, once to run and once to walk |
| Glide | Hold Space in the air | Hold jump in the air |
| Back to the start, or to your last lantern behind the gate | R | Back button |

## Where things are

| File | What it decides |
|---|---|
| `src/shared/Config.luau` | Speeds, waiting times, sounds and lines of text |
| `src/shared/Land.luau` | The hills, the pond, the paths, the playground and where the forest stands |
| `src/shared/Flight.luau` | The route the sleigh flies |
| `src/shared/Courses.luau` | The course behind the gate, "The Way Out" |
| `assets/Nature.rbxm` | The scanned plants and rocks, scaled and placed by `Forest.luau` |
| `assets/Sleigh.rbxm` | The reindeer and the body of Santa's sleigh |
| `src/server/World.luau`, `Forest.luau`, `Elder.luau` | The field and the one forest of short, wide old trees |
| `src/client/Sky.luau`, `Fog.luau` | The light, which softens when somebody looks into the sun, and the fog |
| `src/shared/TreePlan.luau`, `src/server/WorldTree.luau` | The great tree: where its limbs grow, the stairs, bridges and houses |
| `src/server/Canopy.luau` | What grows over the houses and round the trunk: boughs, ivy, vines |
| `src/server/Settle.luau` | The long bench of the court and the square |
| `src/server/Court.luau`, `src/server/Fairy.luau` | The fairy court; bellflowers, doors, acorn cottages, and the urns and troughs of flowers |
| `src/client/Fairies.luau` | Those who live there |
| `src/server/Paving.luau` | Slate, brick edges and stone circles on every path |
| `src/server/Playground.luau` | The playground and the football pitch |
| `src/server/Grove.luau` | The trees round Santa's clearing and the flowers on the sleigh's way |
| `src/server/Garden.luau` | Flowers, falls, brook, bridges, the path up the hill and the hollow |
| `src/shared/Market.luau`, `src/shared/FourRules.luau` | Goods, prices, stamps, where acorns lie, and the rules of four in a row |
| `src/server/Square.luau` | Everything that stands on the market square |
| `src/server/Keeping.luau`, `Four.luau` | Buying, acorns, wishes, stamps, and the game tables |
| `src/client/Square.luau`, `Pocket.luau` | Keepers, bells, lanterns and lines that move; the shop and the stamp book on the screen |
| `src/server/Heart.luau` | The library: its wall of living wood, shelves, stair, gallery and stands |
| `src/server/Library.luau`, `src/client/Reader.luau` | Lending, bookmarks, the way back; the book on the screen |
| `src/shared/Books.luau`, `src/library/` | The eight books and their words, made by `dev/books.py` |
| `assets/Keepers.rbxm` | The bear, the fox and the owl |
| `src/server/Cabin.luau`, `Rooms.luau` | Log cabins, and what stands inside them |
| `src/server/Dress.luau` | Wall panels, lamps, pictures and nooks in the tree houses, flower boxes outside |
| `src/client/Ease.luau`, `src/server/Near.luau` | What a phone draws, and what is sent to it |
| `src/server/Portals.luau`, `src/client/Gate.luau` | The gate: stones, runes, light and travelling |
| `src/server/Christmas.luau` | Santa's clearing: lights, trees, pool, arch, cocoa stall |
| `src/server/Workshop.luau` | The boarding platform, Santa's workshop, the nutcrackers and the fire |
| `src/server/Nooks.luau` | The five places to rest beside the forest path |
| `src/server/Woodland.luau` | The forest gate, the fallen giant (a scanned trunk and root plate with ferns and fungus), the wayside and the glade |
| `src/client/Crowd.luau`, `src/server/People.luau` | Many players in one place |
| `src/server/SleighModel.luau` | Harness, sleigh, sledges |
| `src/server/Trip.luau` | Boarding, flying, stopping, coming home |
| `src/server/Stops/` | One file for each mini game |
| `src/client/Nature.luau` | Spring physics: trees and flowers sway in the wind, trees shake when hit and lose leaves |
| `src/client/Wings.luau` | Butterflies |
| `src/client/Bridges.luau` | Rope bridges that sag, roll and carry a wave |
| `src/client/Hidden.luau` | What hills, trunk and deck hide from the eye |
| `src/client/Sky.luau` | The golden hour, dust in the light, the colours of the stops and of the place behind the gate |
| `src/client/Hud.luau` | Everything written on the screen |

To add a mini game, copy a file in `Stops/` and add it to the `STOPS` list in `Trip.luau`.

## Tests

- `lune run tests/courses.luau` checks that every jump on the course can be made and that the land is clear.
- `lune run tests/market.luau` checks the game rules, the wishes, the lines down and the places where acorns lie.
- `lune run tests/books.luau` checks that every book is whole and that its pages lose no word.
- `dev/bot/Library.luau` climbs the library, borrows and reads every book, and carries one too far.
- `dev/bot/Market.luau` uses every stall, line, bell and table on the square in the running game.
- `python3 dev/live/robot.py` plays the course and a sleigh trip with all four stops (both switches in Config must be true) in the open Studio window, then removes the robot again.
- `dev/bot/Garden.luau` walks the path up the hill, the bridges over the brook and the way behind the falls.
- `dev/bot/Village.luau` walks every stair, bridge and house in the great tree and leans on every railing.
- `dev/bot/Woods.luau` walks the forest path, the glade, all nooks (and sits on every seat in them), the clearing and the workshop.
- `dev/bot/Headroom.luau` (on the server) checks that no leaf of any tree hangs at head height and that the sleigh's way is clear.
- `dev/bot/Play.luau` uses everything on the playground and scores a goal.
- `dev/bot/Closed.luau` checks that nobody gets through the shut gate or into the resting sleigh.
- `dev/bot/Court.luau` sits in every place of the fairy court and waits for the fairies.
- `dev/bot/Hidden.luau` looks for anything that `Hidden.luau` hides although it can be seen.
- `dev/bot/Crowd.luau` puts 30 moving avatars in one place to measure how smooth a full server is. It checks nothing by itself.

## Outside code

Trees, bushes, flowers, rocks and bark: the free [Forest Pack](https://create.roblox.com/store/asset/6432306802) by Roblox, packed in `assets/Nature.rbxm`.
The cherry in bloom is a free [Creator Store model](https://create.roblox.com/store/asset/11481663483) (`dev/live/pack_cherries.py`).
Ten garden flowers, the ivory urn and trough, the reindeer, the sleigh body and the three keepers were made with Roblox's own mesh generator in Studio (`dev/live/pack_flowers.py`, `pack_sleigh.py`, `pack_keepers.py`).
The branches grow by the space colonization method of Runions, Lane and Prusinkiewicz (2007).
The old books are public domain translations taken from [Project Gutenberg](https://www.gutenberg.org), without its headers. One lay with
adult verses (Hávamál) and the notes of modern editors are left out.
The sky is a free skybox from the Roblox Creator Store (images 2673270998 to 2673271813).
