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
Land.Draught = { x = -23, z = -107 } -- warm air that rises to the crown, outside its leaves
Land.Pond = { x = -330, z = -70, r = 62 }

-- Flat land, with a few hills as high as three or four people standing on each other (a body is about 5 studs).
Land.Level = 7
Land.HillMost = 17
local BUMPS: { Bump } = {
	{ x = 70, z = 0, r = 60, h = 5 },
	{ x = -150, z = 20, r = 165, h = 7 },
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
Land.Giants = {
	{ -120, -262, 82 }, { 96, -272, 88 }, { -30, -440, 104 }, { -200, -350, 92 }, { 150, -390, 94 }, { 230, -330, 80 },
	{ -270, -430, 84 }, { 70, -500, 90 }, { -120, -510, 96 }, { 60, -340, 78 }, { -115, -400, 88 },
}

-- Firs round the clearing. The row of cars and the way it flies out (z = 130) stays open.
Land.Firs = { { 74, 158 }, { 196, 100 }, { 204, 160 }, { 172, 180 }, { 104, 180 }, { 178, 82 }, { 88, 84 } }

Land.GrandTree = { x = 137, z = 182 }
Land.Mirror = { x = 137, z = 182, r = 23 } -- the still pool it stands in

Land.Paths = {
	{ { 70, 0 }, { 45, -35 }, { 32, -60 } },
	{ { 70, 0 }, { 98, 48 }, { 122, 96 } },
	{ { 70, 0 }, { 20, 36 }, { -16, 59 } },
	{ { -40, 68 }, { -66, 60 }, { -93, 47 } },
	{ { -236, -34 }, { -252, -42 }, { -268, -50 } },
	{ { 45, -35 }, { 74, -92 }, { 62, -160 }, { 22, -228 }, { -14, -300 }, { -30, -376 } }, -- into the woods
}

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

	local px, pz = (x - Land.Pond.x) / Land.Pond.r, (z - Land.Pond.z) / Land.Pond.r
	h -= 24 * math.exp(-(px * px + pz * pz) * 1.8)

	-- Past the wall the land runs out level, so it meets the far plain (World.luau) without a step.
	local out = math.clamp((math.sqrt(x * x + z * z) - Config.PlayRadius) / 120, 0, 1)
	h += (Land.Level - h) * out * out * (3 - 2 * out)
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
		from(Land.Tree.x, Land.Tree.z, 104), from(Land.Pond.x, Land.Pond.z, 74), from(Land.Station.x, Land.Station.z, 74),
		from(Land.GrandTree.x, Land.GrandTree.z, 42), from(Land.Gate.x, Land.Gate.z, 26), from(-72, -34, 20), from(Land.Draught.x, Land.Draught.z, 16)
	)
	best = math.min(best, from(Land.Glade.x, Land.Glade.z, Land.Glade.r))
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
