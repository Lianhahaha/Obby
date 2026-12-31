--!strict
-- The shape of the land as a function, so the terrain, the courses and the tests all agree.
local Config = require("./Config")

local Land = {}

type Bump = { x: number, z: number, r: number, h: number }

Land.Spawn = { x = 70, z = 0 }
Land.Tree = { x = -150, z = 20 }
Land.Station = { x = 137, z = 130, flat = 78, blend = 122, y = 9 } -- the sleigh stands here
Land.Gate = { x = 26, z = -76 } -- the old portal in the field
Land.Realm = { x = -3600, z = -130, y = 300, r = 175 } -- where it leads
Land.Fire = { x = -62, z = 58 }
Land.Pond = { x = -330, z = -70, r = 62 }

local BUMPS: { Bump } = {
	{ x = 70, z = 0, r = 70, h = 9 },
	{ x = -150, z = 20, r = 120, h = 16 },
	{ x = 240, z = 60, r = 90, h = 13 },
	{ x = 180, z = -260, r = 100, h = 18 },
	{ x = -80, z = -330, r = 110, h = 15 },
	{ x = -300, z = 210, r = 120, h = 19 },
	{ x = 40, z = 380, r = 110, h = 14 },
	{ x = 360, z = 300, r = 120, h = 20 },
	{ x = 430, z = -120, r = 110, h = 17 },
	{ x = -470, z = -260, r = 120, h = 18 },
	{ x = -500, z = 60, r = 90, h = 9 },
}

-- Firs round the clearing. The row of cars and the way it flies out (z = 130) stays open.
Land.Firs = { { 74, 158 }, { 196, 100 }, { 204, 160 }, { 172, 180 }, { 104, 180 }, { 178, 82 }, { 88, 84 } }

Land.GrandTree = { x = 137, z = 182 }
Land.Mirror = { x = 137, z = 182, r = 23 } -- the still pool it stands in

Land.Paths = {
	{ { 70, 0 }, { 45, -35 }, { 32, -60 } },
	{ { 70, 0 }, { 98, 48 }, { 122, 96 } },
	{ { 70, 0 }, { 10, 30 }, { -50, 52 } },
	{ { -74, 56 }, { -100, 44 }, { -112, 36 } },
	{ { -186, -4 }, { -225, -30 }, { -268, -50 } },
}

function Land.height(x: number, z: number): number
	if x < -2000 then
		local dx, dz = x - Land.Realm.x, z - Land.Realm.z
		local rim = math.clamp((math.sqrt(dx * dx + dz * dz) - Land.Realm.r) / 60, 0, 1)
		return Land.Realm.y + math.noise(x / 60, z / 60, 5.5) * 5 + rim * rim * (46 + 20 * math.noise(x / 40, z / 40, 2.2))
	end
	local h = 7 + math.noise(x / 260, z / 260, 3.7) * 8 + math.noise(x / 85, z / 85, 9.1) * 2.4
	for _, b in BUMPS do
		local dx, dz = (x - b.x) / b.r, (z - b.z) / b.r
		h += b.h * math.exp(-(dx * dx + dz * dz) * 1.6)
	end
	h = math.max(h, 1.5)

	local sx, sz = x - Land.Station.x, z - Land.Station.z
	local t = math.clamp((Land.Station.blend - math.sqrt(sx * sx + sz * sz)) / (Land.Station.blend - Land.Station.flat), 0, 1)
	h += (Land.Station.y - h) * t * t * (3 - 2 * t)

	local px, pz = (x - Land.Pond.x) / Land.Pond.r, (z - Land.Pond.z) / Land.Pond.r
	h -= 24 * math.exp(-(px * px + pz * pz) * 1.8)

	-- Low hills all the way round hide the edge of the world.
	local d = math.sqrt(x * x + z * z)
	local rim = math.clamp((d - Config.PlayRadius) / 170, 0, 1)
	h += rim * rim * (30 + 18 * math.noise(x / 120, z / 120, 21.3))
	return math.max(h, -13)
end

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

-- How far a spot is from everything that needs open ground. Trees only grow where this is positive.
function Land.clear(x: number, z: number): number
	local function from(px: number, pz: number, r: number): number
		return math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) - r
	end
	local best = math.min(
		Land.pathDistance(x, z) - 13, from(Land.Spawn.x, Land.Spawn.z, 34), from(Land.Fire.x, Land.Fire.z, 30),
		from(Land.Tree.x, Land.Tree.z, 78), from(Land.Pond.x, Land.Pond.z, 74), from(Land.Station.x, Land.Station.z, 74),
		from(Land.GrandTree.x, Land.GrandTree.z, 42), from(Land.Gate.x, Land.Gate.z, 26), from(-72, -34, 20), from(-92, -14, 16)
	)
	-- The lane the sleigh lands and leaves in, and the wires.
	if x > -80 and x < 360 then
		best = math.min(best, math.abs(z - Land.Station.z) - 24)
	end
	return math.min(best, math.abs(z + 150) - 14)
end

return Land
