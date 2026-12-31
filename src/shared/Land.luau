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

-- Flat land, with a few hills as high as three or four people standing on each other (a body is about 5 studs).
Land.Level = 7
Land.HillMost = 17
local BUMPS: { Bump } = {
	{ x = 70, z = 0, r = 60, h = 5 },
	{ x = -150, z = 20, r = 200, h = 7 },
	{ x = 262, z = 20, r = 62, h = 14 },
	{ x = 330, z = 250, r = 74, h = 16 },
	{ x = 60, z = 330, r = 66, h = 15 },
	{ x = -190, z = 270, r = 70, h = 16 },
	{ x = -420, z = 150, r = 72, h = 15 },
	{ x = -20, z = 190, r = 46, h = 9 },
	{ x = 470, z = -60, r = 66, h = 14 },
	{ x = -520, z = -90, r = 60, h = 12 },
	{ x = 180, z = 500, r = 70, h = 15 },
	{ x = -380, z = 420, r = 72, h = 14 },
}

-- All the woods stand in one place, north of the wires. Everything else is open grass.
Land.Wood = { x = -20, z = -392, rx = 340, rz = 184 }
Land.Glade = { x = -30, z = -385, r = 30 }
Land.Fallen = { -18, -254, 22, -287.5 } -- a giant that lies over the path (Woodland.luau)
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
	{ { -40, 68 }, { -66, 60 }, { -93, 47 } },
	{ { -62, 62 }, { -70, 104 }, { -112, 141 }, { -172, 147 }, { -230, 119 }, { -266, 66 }, { -270, 8 }, { -262, -40 } }, -- through the garden
	{ { -190, 138 }, { -185, 125 } }, -- and to the rotunda in it
	{ { 6, 42 }, { -8, 4 }, { -18, -34 }, { -28, -56 } }, -- to the pool under the falls
	{ { -20, -40 }, { 0, -78 }, { 2, -104 } }, -- and to the foot of the hill
	{ { -262, -40 }, { -230, -62 }, { -211, -76 } }, { { -209, -100 }, { -172, -110 }, { -142, -92 } }, -- over the brook and back
	{ { -134, -66 }, { -98, -47 }, { -60, -34 }, { -18, -34 } },
	{ { -236, -34 }, { -252, -42 }, { -268, -50 } },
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
	h = math.max(h, 1.5)

	local sx, sz = x - Land.Station.x, z - Land.Station.z
	local t = math.clamp((Land.Station.blend - math.sqrt(sx * sx + sz * sz)) / (Land.Station.blend - Land.Station.flat), 0, 1)
	h += (Land.Station.y - h) * t * t * (3 - 2 * t)

	h = hill(x, z, h)
	local level, bank, deep = Land.water(x, z)
	if bank < 9 then
		h += (level + 1.3 - h) * (1 - smooth(bank / 9))
		h -= (deep + 1.3) * smooth(-bank / 4)
	end

	local px, pz = (x - Land.Pond.x) / Land.Pond.r, (z - Land.Pond.z) / Land.Pond.r
	h -= 24 * math.exp(-(px * px + pz * pz) * 1.8)

	-- Past the wall the land runs out level, so it meets the far plain (World.luau) without a step.
	local out = math.clamp((math.sqrt(x * x + z * z) - Config.PlayRadius) / 120, 0, 1)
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

function Land.pathDistance(x: number, z: number): number
	local best = math.huge
	for _, path in Land.Paths do
		for i = 1, #path - 1 do
			local ax, az, bx, bz = path[i][1], path[i][2], path[i + 1][1], path[i + 1][2]
			local dx, dz = bx - ax, bz - az
			local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
			local ex, ez = x - (ax + dx * t), z - (az + dz * t)
			best = math.min(best, math.sqrt(ex * ex + ez * ez))
		end
	end
	return best
end

-- Above zero inside the woods, one in the middle. The border wanders, so it does not look drawn.
function Land.wood(x: number, z: number): number
	local dx, dz = (x - Land.Wood.x) / Land.Wood.rx, (z - Land.Wood.z) / Land.Wood.rz
	return 1 - (dx * dx + dz * dz) + math.noise(x / 60, z / 60, 12.4) * 0.3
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
