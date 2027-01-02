--!strict
-- The shape of the land as a function, so the terrain, the courses and the tests all agree.
local Config = require("./Config")

local Land = {}

type Bump = { x: number, z: number, r: number, h: number }

Land.Spawn = { x = 70, z = 0 }
Land.Tree = { x = -150, z = 20 }
Land.Station = { x = 137, z = 130, flat = 78, blend = 122, y = 9 } -- the sleigh stands here
Land.Gate = { x = 26, z = -76 } -- the old portal in the field
Land.Realm = { x = -12000, z = -130, y = 300, r = 175 } -- where it leads, too far off to be seen from the field
Land.Fire = { x = -28, z = 66 }
Land.Draught = { x = 26, z = -128 } -- warm air that rises to the crown, outside its leaves
Land.Pond = { x = -330, z = -70, r = 62 }

-- The one big hill, under the edge of the crown. Its side toward the tree has broken away in a horseshoe, and a spring on
-- its top falls over that cliff into a pool. From there a brook runs through the garden, over two steps, to the pond.
-- (fx, fz) is the way the cliff looks; "cliff" is how far it stands from the middle of the hill, that way.
Land.Falls = { x = -73, z = -115, r = 88, top = 62, fx = 0.45, fz = 0.893, cliff = 19 }
local F = Land.Falls
Land.Spring = { x = F.x - 5 * F.fx, z = F.z - 5 * F.fz, r = 9, level = 59 }
Land.Pool = { x = F.x + 46 * F.fx, z = F.z + 46 * F.fz, r = 19, level = 8 }
export type Bend = { x: number, z: number, level: number } -- the level holds from this bend to the next
Land.Brook = {
	{ x = -56, z = -72, level = 8 }, { x = -86, z = -63, level = 8 }, { x = -118, z = -74, level = 5 }, { x = -152, z = -81, level = 5 },
	{ x = -190, z = -85, level = 1.5 }, { x = -228, z = -89, level = 1.5 }, { x = -262, z = -86, level = -2 }, { x = -300, z = -78, level = -2 },
} :: { Bend }
Land.BrookWide = 5.5 -- half of it
Land.Garden = { near = 47, far = 176 } -- flowers grow round the great tree, from its roots to the edge of its shade

Land.Rotunda = { x = -180, z = 112, r = 11 } -- the pavilion among the flowers

Land.Play = { x = -128, z = 274, r = 40, y = 9 } -- the playground, before the front of the tree
Land.Pitch = { x = -222, z = 268, wide = 27, deep = 17 } -- and a small football pitch beside it, on the same level

-- Open land that rolls like dunes. No two hills are alike: each has its own length, width, height, turn and bend.
Land.Level = 7
Land.HillMost = 54
local BUMPS: { Bump } = {
	{ x = 70, z = 0, r = 60, h = 5 },
	{ x = -150, z = 20, r = 200, h = 7 },
}
type Hill = { x: number, z: number, cos: number, sin: number, long: number, wide: number, h: number, bend: number, far: number }
Land.Hills = {} :: { Hill }
do
	local seed = 20261
	local function dice(): number
		seed = (seed * 16807) % 2147483647
		return seed / 2147483647
	end
	for _ = 1, 900 do
		if #Land.Hills >= 72 then
			break
		end
		local a, d = dice() * math.pi * 2, math.sqrt(dice()) * 790
		local x, z = math.cos(a) * d, math.sin(a) * d
		local wide = 48 + dice() ^ 1.6 * 82
		local long = wide * (1 + dice() ^ 1.4 * 1.5)
		local h = math.min(wide * (0.26 + dice() * 0.15), 16 + dice() * 36)
		local turn = dice() * math.pi
		local apart = true
		for _, o in Land.Hills do
			if (o.x - x) ^ 2 + (o.z - z) ^ 2 < ((o.wide + wide) * 0.55) ^ 2 then
				apart = false
				break
			end
		end
		local bend = (dice() - 0.5) * 0.7
		if apart then
			table.insert(Land.Hills, { x = x, z = z, cos = math.cos(turn), sin = math.sin(turn), long = long, wide = wide, h = h, bend = bend, far = (long * 1.35) ^ 2 })
		end
	end
end

-- All the woods stand in one place, north of the wires. Everything else is open grass.
Land.Wood = { x = -20, z = -392, rx = 340, rz = 184 }
Land.Glade = { x = -30, z = -385, r = 30 }
Land.Fallen = { -27, -247, 27, -292 } -- a giant that lies over the path (Woodland.luau)
-- Small places to rest beside the forest path (Nooks.luau). "from" is where one comes from.
Land.Nooks = {
	{ name = "picnic", x = -9, z = -222, r = 16, bare = 12.5, from = { 19, -235 } },
	{ name = "hammocks", x = 47, z = -253, r = 16, bare = 12, from = { 15, -242 } },
	{ name = "camp", x = -52, z = -309, r = 18, bare = 14.5, from = { -18, -320 } },
	{ name = "swings", x = 19, z = -331, r = 17, bare = 7, from = { -20, -329 } },
	{ name = "pond", x = 18, z = -396, r = 18, bare = 13, from = { -6, -368 } },
}
Land.Giants = {
	{ -120, -262, 82 }, { 96, -272, 88 }, { -30, -440, 104 }, { -200, -350, 92 }, { 150, -390, 94 }, { 230, -330, 80 },
	{ -270, -430, 84 }, { 70, -500, 90 }, { -120, -510, 96 }, { 60, -340, 78 }, { -115, -400, 88 },
}

-- Firs round the clearing. The row of cars and the way it flies out (z = 130) stays open.
Land.Firs = {
	{ 64, 164 }, { 74, 196 }, { 98, 214 }, { 126, 222 }, { 154, 218 }, { 214, 160 }, { 210, 98 }, { 196, 76 }, { 172, 60 }, { 146, 54 }, { 78, 98 },
	{ 218, 184 }, { 56, 188 }, { 92, 232 }, { 226, 80 },
}
Land.Workshop = { x = 186, z = 186 } -- Santa's, beside the pool
Land.SantaFire = { x = 96, z = 180 }

Land.GrandTree = { x = 137, z = 182 }
Land.Mirror = { x = 137, z = 182, r = 23 } -- the still pool it stands in

Land.Paths = {
	{ { 70, 0 }, { 45, -35 }, { 32, -60 } },
	{ { 70, 0 }, { 98, 48 }, { 122, 96 } },
	{ { 70, 0 }, { 20, 36 }, { -16, 59 } },
	{ { -40, 68 }, { -66, 60 }, { -90, 48.5 } },
	{ { -62, 62 }, { -70, 104 }, { -112, 141 }, { -172, 147 }, { -230, 119 }, { -266, 66 }, { -270, 8 }, { -262, -40 } }, -- through the garden
	{ { -190, 138 }, { -185, 125 } }, -- and to the rotunda in it
	{ { 6, 42 }, { -8, 4 }, { -19, -37 } },
	{ { -19, -37 }, { 0, -78 }, { 2, -104 } }, { { -9.6, -57.5 }, { -20.5, -61.2 } }, -- to the foot of the hill, and to the pool under the falls
	{ { -262, -40 }, { -230, -62 }, { -211, -76 } }, { { -209, -100 }, { -172, -110 }, { -142, -92 } }, -- over the brook and back
	{ { -134, -66 }, { -98, -47 }, { -60, -34 }, { -19, -37 } },
	{ { -236, -34 }, { -252, -42 }, { -268, -50 } },
	{ { -70, 104 }, { -72, 166 }, { -98, 216 }, { -128, 245 } }, -- to the playground
	{ { -146, 146 }, { -152, 200 }, { -128, 245 } }, { { -166, 270 }, { -184, 269 } }, -- and from the garden, and on to the pitch
	{ { 19, -235 }, { 2, -227 } }, { { 15, -242 }, { 35, -249 } }, { { -18, -320 }, { -38, -314 } }, { { -20, -329 }, { 6, -331 } }, { { -26, -357 }, { -6, -368 }, { 8, -384 } }, -- to the nooks
	{ { 45, -35 }, { 74, -92 }, { 62, -160 }, { 22, -228 }, { -14, -300 }, { -30, -376 } }, -- into the woods
}

-- A trail winds up behind the hill. Every point has its own height, and the slope is cut away beside it.
Land.Trail = {} :: { { number } }
for i = 0, 18 do
	local t = i / 18
	local a = math.atan2(F.fz, F.fx) - math.rad(84 + 176 * t)
	local far = 80 - 57 * t ^ 1.25
	Land.Trail[i + 1] = { F.x + math.cos(a) * far, F.z + math.sin(a) * far, 11 + (F.top - 11) * t ^ 0.92 }
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- The same paths as they are walked and paved: every corner is a curve.
type Curve = { points: { { number } }, low: { number }, high: { number } }
Land.Curves = {} :: { Curve }
for _, path in Land.Paths do
	local points: { { number } } = { path[1] }
	for i = 2, #path - 1 do
		local a, b, c = path[i - 1], path[i], path[i + 1]
		local la, lc = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2), math.sqrt((c[1] - b[1]) ^ 2 + (c[2] - b[2]) ^ 2)
		local cut = math.min(15, la * 0.45, lc * 0.45)
		local px, pz, qx, qz = b[1] + (a[1] - b[1]) * cut / la, b[2] + (a[2] - b[2]) * cut / la, b[1] + (c[1] - b[1]) * cut / lc, b[2] + (c[2] - b[2]) * cut / lc
		for k = 0, 5 do
			local t = k / 5
			local u = 1 - t
			table.insert(points, { u * u * px + 2 * u * t * b[1] + t * t * qx, u * u * pz + 2 * u * t * b[2] + t * t * qz })
		end
	end
	table.insert(points, path[#path])
	local low, high = { math.huge, math.huge }, { -math.huge, -math.huge }
	for _, p in points do
		for k = 1, 2 do
			low[k], high[k] = math.min(low[k], p[k]), math.max(high[k], p[k])
		end
	end
	table.insert(Land.Curves, { points = points, low = low, high = high })
end

local function toLine(x: number, z: number, ax: number, az: number, bx: number, bz: number): (number, number)
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2), t
end

-- How far a spot is from the middle line of the trail, and how high the trail is there.
function Land.trail(x: number, z: number): (number, number)
	local best, high = math.huge, 0
	if (x - F.x) ^ 2 + (z - F.z) ^ 2 < 100 ^ 2 then
		for i = 1, #Land.Trail - 1 do
			local a, b = Land.Trail[i], Land.Trail[i + 1]
			local d, t = toLine(x, z, a[1], a[2], b[1], b[2])
			if d < best then
				best, high = d, a[3] + (b[3] - a[3]) * t
			end
		end
	end
	return best, high
end

-- Water that stands above the pond: its level here, how far outside its bank this spot is (less than 0: in it), how deep it gets.
function Land.water(x: number, z: number): (number, number, number)
	local level, best, deep = -2, math.huge, 4
	local wave = math.noise(x / 7, z / 7, 21) * 1.6
	local u = (x - F.x) * F.fx + (z - F.z) * F.fz
	local v = math.abs((x - F.x) * F.fz - (z - F.z) * F.fx)
	if x > 20 or x < -330 or z > -30 or z < -150 or v > 40 and x > F.x then
		return level, best, deep
	end
	if u > F.cliff + 7 or v > 40 then
		best, level, deep = math.sqrt((x - Land.Pool.x) ^ 2 + (z - Land.Pool.z) ^ 2) - Land.Pool.r + wave, Land.Pool.level, 7
		for i = 1, #Land.Brook - 1 do
			local a, b = Land.Brook[i], Land.Brook[i + 1]
			local d, t = toLine(x, z, a.x, a.z, b.x, b.z)
			d += wave * 0.7 - Land.BrookWide
			if d < best and (i == 1 or t > 0 or a.level == Land.Brook[i - 1].level) then
				best, level, deep = d, a.level, 4
			end
		end
	elseif u < F.cliff + 3 then
		-- The spring, and the short way from it to the edge.
		best = math.min(math.sqrt((x - Land.Spring.x) ^ 2 + (z - Land.Spring.z) ^ 2) - Land.Spring.r + wave * 0.6, math.max(v - 4.6, -5 - u))
		level = Land.Spring.level
	end
	return level, best, deep
end

local function hill(x: number, z: number, h: number): number
	local dx, dz = x - F.x, z - F.z
	local far = math.sqrt(dx * dx + dz * dz) / F.r
	if far >= 1.2 then
		return h
	end
	far += math.noise(x / 26, z / 26, 31) * 0.13
	local dome = smooth((1 - far) / 0.7)
	local u, v = dx * F.fx + dz * F.fz, math.abs(dx * F.fz - dz * F.fx)
	-- The broken side: a wall, with two arms that sink as they reach forward.
	local wall = smooth((u - F.cliff - math.noise(v / 8, 3, 7) * 5) / 7)
	dome *= (1 - wall * (1 - smooth((v - 23) / 20))) * (1 - smooth((u - 24) / 20))
	h += (F.top + math.noise(x / 17, z / 17, 8) * 2.4 - h) * dome
	local d, high = Land.trail(x, z)
	return h + (high - h) * (1 - smooth((d - 3.4) / 6))
end

-- How far a spot is from the playground and its pitch; less than 0 is on them.
function Land.play(x: number, z: number): number
	local P, Q = Land.Play, Land.Pitch
	local dx, dz = math.max(math.abs(x - Q.x) - Q.wide - 4, 0), math.max(math.abs(z - Q.z) - Q.deep - 4, 0)
	return math.min(math.sqrt((x - P.x) ^ 2 + (z - P.z) ^ 2) - P.r, if dx + dz > 0 then math.sqrt(dx * dx + dz * dz) else -1)
end

-- How much the land may roll here: 0 where people meet, build and land, 1 out in the open.
local function open(x: number, z: number): number
	local function from(px: number, pz: number, r: number, soft: number): number
		return smooth((math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) - r) / soft)
	end
	local calm = from(Land.Tree.x, Land.Tree.z, 178, 80)
	calm = math.min(calm, from(Land.Spawn.x, Land.Spawn.z, 34, 56), from(Land.Station.x, Land.Station.z, 80, 70), from(F.x, F.z, 92, 50))
	calm = math.min(calm, from(Land.Pond.x, Land.Pond.z, 70, 60), from(Land.Gate.x, Land.Gate.z, 26, 50), from(Land.Draught.x, Land.Draught.z, 14, 40))
	if x > 0 then -- the sleigh comes in low over this side
		calm = math.min(calm, smooth((math.abs(z - Land.Station.z) - 22) / 60 + math.max(0, x - 250) / 130))
	end
	return calm * (1 - 0.72 * smooth(Land.wood(x, z) * 1.8 + 0.8)) -- in the woods the ground only breathes
end

function Land.roll(x: number, z: number): number
	local free = open(x, z)
	if free <= 0 then
		return 0
	end
	-- Bending the grid a little takes the last regular outline away.
	local wx, wz = x + math.noise(x / 85, z / 85, 51) * 26, z + math.noise(x / 85, z / 85, 77) * 26
	local h = 0
	for _, o in Land.Hills do
		local dx, dz = wx - o.x, wz - o.z
		if dx * dx + dz * dz < o.far then
			local u = (dx * o.cos + dz * o.sin) / o.long
			local v = (dz * o.cos - dx * o.sin) / o.wide + o.bend * u * u
			local d = math.sqrt(u * u + v * v)
			if d < 1 then
				h += o.h * (0.5 + 0.5 * math.cos(d * math.pi))
			end
		end
	end
	h += (math.noise(x / 130, z / 130, 15) + 0.4) * 9
	return math.max(-2, h) * free
end

function Land.height(x: number, z: number): number
	if x < -2000 then
		local dx, dz = x - Land.Realm.x, z - Land.Realm.z
		local rim = math.clamp((math.sqrt(dx * dx + dz * dz) - Land.Realm.r) / 60, 0, 1)
		return Land.Realm.y + math.noise(x / 60, z / 60, 5.5) * 5 + rim * rim * (46 + 20 * math.noise(x / 40, z / 40, 2.2))
	end
	local h = Land.Level + math.noise(x / 210, z / 210, 3.7) * 1.8 + math.noise(x / 70, z / 70, 9.1) * 0.7
	for _, b in BUMPS do
		local dx, dz = (x - b.x) / b.r, (z - b.z) / b.r
		h += b.h * math.exp(-(dx * dx + dz * dz) * 1.6)
	end
	h += Land.roll(x, z)
	h = math.max(h, 1.5)

	local sx, sz = x - Land.Station.x, z - Land.Station.z
	local t = math.clamp((Land.Station.blend - math.sqrt(sx * sx + sz * sz)) / (Land.Station.blend - Land.Station.flat), 0, 1)
	h += (Land.Station.y - h) * t * t * (3 - 2 * t)

	local play = Land.play(x, z)
	if play < 46 then
		h += (Land.Play.y - h) * (1 - smooth(play / 46))
	end

	h = hill(x, z, h)
	local level, bank, deep = Land.water(x, z)
	if bank < 9 then
		h += (level + 1.3 - h) * (1 - smooth(bank / 9))
		h -= (deep + 1.3) * smooth(-bank / 4)
	end

	local px, pz = (x - Land.Pond.x) / Land.Pond.r, (z - Land.Pond.z) / Land.Pond.r
	h -= 24 * math.exp(-(px * px + pz * pz) * 1.8)

	-- The hills go on behind the wall. Then the land runs out level, so it meets the far plain (World.luau) without a step.
	local out = math.clamp((math.max(math.abs(x), math.abs(z)) - Config.HalfSize + 100) / 90, 0, 1)
	h += (Land.Level - h) * out * out * (3 - 2 * out)
	return math.max(h, -13)
end

-- How steep the big hill is here: 1 is one stud up for every stud forward. Bare rock shows where it is steep.
function Land.steep(x: number, z: number): number
	if (x - F.x) ^ 2 + (z - F.z) ^ 2 > 100 ^ 2 then
		return 0
	end
	local dx, dz = Land.height(x + 1.5, z) - Land.height(x - 1.5, z), Land.height(x, z + 1.5) - Land.height(x, z - 1.5)
	return math.sqrt(dx * dx + dz * dz) / 3
end

-- Arched bridges over the brook, from bank to bank. Paths end at both.
Land.Bridges = { { -211, -77, -209, -98 }, { -141, -90, -135, -67 } }

function Land.near(curve: Curve, x: number, z: number): number
	local best = math.huge
	for i = 1, #curve.points - 1 do
		local a, b = curve.points[i], curve.points[i + 1]
		local d = toLine(x, z, a[1], a[2], b[1], b[2])
		best = math.min(best, d)
	end
	return best
end

-- Stone circles lie wherever paths meet or cross (Paving.luau): the middle, and how many rings of stone. A few are set by hand.
export type Round = { x: number, z: number, rings: number, r: number }
Land.Rounds = {} :: { Round }
do
	local function add(x: number, z: number, rings: number)
		for _, o in Land.Rounds do
			if (o.x - x) ^ 2 + (o.z - z) ^ 2 < 9 ^ 2 then
				return
			end
		end
		local _, bank = Land.water(x, z)
		if bank > 7 then
			table.insert(Land.Rounds, { x = x, z = z, rings = rings, r = rings * 2.2 + 1.95 })
		end
	end
	add(Land.Spawn.x, Land.Spawn.z, 4)
	for _, p in { { -19, -37, 3 }, { -128, 245, 2 }, { -67, 104, 2 }, { -146, 146, 2 }, { 45, -35, 2 } } do
		add(p[1], p[2], p[3])
	end
	for n, curve in Land.Curves do
		for other = 1, n - 1 do
			-- Walk along the later path, and note where it comes nearest to the earlier one.
			local spots: { { number } } = {}
			for i = 1, #curve.points - 1 do
				local a, b = curve.points[i], curve.points[i + 1]
				local count = math.max(1, math.round(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)))
				for k = if i == 1 then 0 else 1, count do
					local x, z = a[1] + (b[1] - a[1]) * k / count, a[2] + (b[2] - a[2]) * k / count
					table.insert(spots, { x, z, Land.near(Land.Curves[other], x, z) })
				end
			end
			for i, s in spots do
				local at_end = i == 1 or i == #spots
				if s[3] < (if at_end then 4.5 else 2.5) and (i == 1 or spots[i - 1][3] >= s[3]) and (i == #spots or spots[i + 1][3] >= s[3]) then
					-- The circle sits on the middle of the earlier path.
					local c = Land.Curves[other].points
					local best, x, z = math.huge, s[1], s[2]
					for j = 1, #c - 1 do
						local d, t = toLine(s[1], s[2], c[j][1], c[j][2], c[j + 1][1], c[j + 1][2])
						if d < best then
							best, x, z = d, c[j][1] + (c[j + 1][1] - c[j][1]) * t, c[j][2] + (c[j + 1][2] - c[j][2]) * t
						end
					end
					add(x, z, 2)
				end
			end
		end
	end
end

-- From the middle of the nearest path, or as far from a stone circle as if its edge were the edge of a path. "but" leaves one path out, and the circles.
function Land.pathDistance(x: number, z: number, but: number?): number
	local best = math.huge
	for n, curve in Land.Curves do
		local bx, bz = math.max(curve.low[1] - x, 0, x - curve.high[1]), math.max(curve.low[2] - z, 0, z - curve.high[2])
		if n ~= but and bx * bx + bz * bz < best * best then
			best = math.min(best, Land.near(curve, x, z))
		end
	end
	if not but then
		for _, o in Land.Rounds do
			best = math.min(best, math.max(0, math.sqrt((x - o.x) ^ 2 + (z - o.z) ^ 2) - o.r + 4.1))
		end
	end
	return best
end

-- Above zero inside the woods, one in the middle. The border wanders, so it does not look drawn.
function Land.wood(x: number, z: number): number
	local dx, dz = (x - Land.Wood.x) / Land.Wood.rx, (z - Land.Wood.z) / Land.Wood.rz
	return 1 - (dx * dx + dz * dz) + math.noise(x / 60, z / 60, 12.4) * 0.3
end

-- Above zero where firs stand round Santa's clearing: a ring of forest with a wandering border.
function Land.grove(x: number, z: number): number
	local d = math.sqrt((x - Land.Station.x) ^ 2 + (z - Land.Station.z - 8) ^ 2)
	local edge = 205 + math.noise(x / 55, z / 55, 33) * 60
	return math.min((d - 86) / 40, (edge - d) / 40)
end

-- How far a spot is from everything that needs open ground. Trees only grow where this is positive.
function Land.clear(x: number, z: number): number
	local function from(px: number, pz: number, r: number): number
		return math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) - r
	end
	local best = math.min(
		Land.pathDistance(x, z) - 14, from(Land.Spawn.x, Land.Spawn.z, 34), from(Land.Fire.x, Land.Fire.z, 30),
		from(Land.Tree.x, Land.Tree.z, Land.Garden.far + 8), from(F.x, F.z, 100), from(Land.Pond.x, Land.Pond.z, 74), from(Land.Station.x, Land.Station.z, 74),
		from(Land.GrandTree.x, Land.GrandTree.z, 42), from(Land.Gate.x, Land.Gate.z, 26), from(-72, -34, 20), from(Land.Draught.x, Land.Draught.z, 16)
	)
	best = math.min(best, Land.play(x, z) - 6)
	best = math.min(best, from(Land.Glade.x, Land.Glade.z, Land.Glade.r))
	for _, n in Land.Nooks do
		best = math.min(best, from(n.x, n.z, n.r))
	end
	local lying = toLine(x, z, Land.Fallen[1], Land.Fallen[2], Land.Fallen[3], Land.Fallen[4])
	best = math.min(best, lying - 6)
	for _, giant in Land.Giants do
		best = math.min(best, from(giant[1], giant[2], giant[3] * 0.17))
	end
	-- The lane the sleigh lands and leaves in, and the wires.
	if x > -80 and x < 360 then
		best = math.min(best, math.abs(z - Land.Station.z) - 24)
	end
	return math.min(best, math.abs(z + 150) - 14)
end

return Land
