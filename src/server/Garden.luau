--!strict
-- What lies under the great tree: drifts of flowers, the big hill with its falls, the pool, the brook and its bridges.
-- Where the ground rises and where water stands is in Land.luau; this file puts things on it.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local TreePlan = require(ReplicatedStorage:WaitForChild("Shared").TreePlan)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local part, rod, ball, egg, ground, group = Build.part, Build.rod, Build.ball, Build.egg, Build.ground, Build.group

local Garden = {}
local V, C = Vector3.new, Color3.fromRGB
local wood, slate = Enum.Material.Wood, Enum.Material.Slate
local OAK, WALNUT, MOSSY = C(134, 104, 78), C(82, 60, 46), C(104, 112, 92)
local F = Land.Falls

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

-- A spot by the falls: u out from the middle of the hill the way the cliff looks, v along the cliff.
local function by(u: number, v: number, y: number): Vector3
	return V(F.x + u * F.fx - v * F.fz, y, F.z + u * F.fz + v * F.fx)
end
local OUT = V(F.fx, 0, F.fz)

-- ── Water that falls ────────────────────────────────────────────────────────
local STREAM = "rbxassetid://1190623231"
local SPRAY = "rbxassetid://534953301"

-- One strand: over the edge at "from", down to "to". Many of them side by side make the falls.
local function strand(holder: BasePart, from: Vector3, to: Vector3, out: Vector3, wide: number, thin: number, speed: number, bow: number)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = holder, holder
	a.WorldCFrame = CFrame.lookAlong(from, out) * CFrame.Angles(0, math.rad(90), 0) -- X points outward
	b.WorldCFrame = CFrame.lookAlong(to, -Vector3.yAxis, out) * CFrame.Angles(0, math.rad(90), 0) -- and down
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.CurveSize0, beam.CurveSize1 = bow, (from.Y - to.Y) * 0.45
	beam.Width0, beam.Width1 = wide, wide * 1.35
	beam.Segments, beam.FaceCamera = 18, true
	beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = STREAM, Enum.TextureMode.Static, 17, speed
	beam.Color = ColorSequence.new(C(150, 176, 190), C(196, 210, 218))
	beam.LightInfluence, beam.LightEmission, beam.Brightness = 1, 0, 0.8
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.05, thin), NumberSequenceKeypoint.new(0.9, thin * 0.8), NumberSequenceKeypoint.new(1, 0.7) })
	beam.Parent = holder
end

local function mist(at: Vector3, size: Vector3, rate: number, big: number, rise: number, parent: Instance)
	local source = small(part(parent, "Mist", size, CFrame.new(at) * CFrame.lookAlong(Vector3.zero, OUT), C(255, 255, 255), Enum.Material.SmoothPlastic))
	source.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate, e.Lifetime = rate, NumberRange.new(2, 4.4)
	e.Speed, e.SpreadAngle, e.Acceleration, e.Drag = NumberRange.new(rise * 0.5, rise), Vector2.new(50, 50), OUT * 0.7, 0.6
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-14, 14)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, big * 0.35), NumberSequenceKeypoint.new(1, big) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.18, 0.84), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightInfluence = ColorSequence.new(C(246, 236, 238)), 1
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = source
	local drops = Instance.new("ParticleEmitter")
	drops.Texture = SPRAY
	drops.Rate, drops.Lifetime = rate * 2, NumberRange.new(0.5, 1)
	drops.Speed, drops.SpreadAngle, drops.Acceleration = NumberRange.new(rise, rise * 2.4), Vector2.new(48, 48), V(0, -34, 0)
	drops.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, big * 0.16), NumberSequenceKeypoint.new(1, big * 0.3) })
	drops.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	drops.Rotation, drops.LightInfluence = NumberRange.new(0, 360), 0.9
	drops.EmissionDirection = Enum.NormalId.Top
	drops.Parent = source
	return source
end

local function sound(parent: Instance, id: number, volume: number, near: number, far: number)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.Looped, s.Playing = "rbxassetid://" .. id, volume, true, true
	s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, near, far
	s.Parent = parent
end

local function falls(parent: Instance, random: Random)
	local m = group(parent, "Falls")
	local top, low = Land.Spring.level + 0.4, Land.Pool.level
	local holder = small(part(m, "Edge", V(1, 1, 1), CFrame.new(by(F.cliff, 0, top)), C(255, 255, 255), slate))
	holder.Transparency = 1
	for i = 0, 10 do -- a thick curtain at the back
		local v = -4.6 + i * 0.92
		strand(holder, by(F.cliff - 1, v, top + random:NextNumber(-0.2, 0.2)), by(F.cliff + 10.5 + random:NextNumber(-0.6, 0.6), v * 1.35, low - 0.6), OUT, 2.5, 0.3, random:NextNumber(1.5, 1.9), 11)
	end
	for i = 0, 6 do -- looser threads in front, a little faster
		local v = -5 + i * 1.7
		strand(holder, by(F.cliff, v, top + 0.3), by(F.cliff + 12.5 + random:NextNumber(-0.8, 0.8), v * 1.55, low - 0.6), OUT, random:NextNumber(1, 1.9), 0.5, random:NextNumber(2, 2.6), 13)
	end
	local foam = mist(by(F.cliff + 11.5, 0, low + 0.4), V(15, 0.4, 5), 26, 13, 7, m)
	sound(foam, 9118187543, 0.9, 16, 190)
	mist(by(F.cliff + 6, 0, low + 26), V(9, 18, 1), 5, 9, 1.5, m)
	return m
end

-- ── Stones ──────────────────────────────────────────────────────────────────
local function stones(parent: Instance, random: Random)
	local m = group(parent, "Stones")
	local KINDS = { "BoulderMoss", "BoulderWide", "Boulder", "BoulderMoss" }
	local function put(at: Vector3, size: number)
		Forest.rock(m, KINDS[random:NextInteger(1, #KINDS)], at, size, random)
	end
	-- The cliff is broken rock, both sides of the water.
	for _, side in { -1, 1 } do
		for i = 0, 13 do
			local v = side * random:NextNumber(14, 34)
			local y = 9 + (i % 7) / 7 * 44
			local u = F.cliff + 6.4 - (y - 9) / 50 * 5 + math.noise(v / 8, 3, 7) * 5
			put(by(u, v, y - 3), random:NextNumber(8, 14))
		end
		put(by(F.cliff + 1, side * 7.6, Land.Spring.level - 2.5), 5.5) -- the lips
		put(by(F.cliff - 4, side * 7, Land.Spring.level - 0.6), 3)
	end
	-- Round the pool, open toward the garden.
	for i = 1, 26 do
		local a = i / 26 * math.pi * 2
		local x, z = Land.Pool.x + math.cos(a) * 20.5, Land.Pool.z + math.sin(a) * 20.5
		local front = (x - Land.Pool.x) * F.fx + (z - Land.Pool.z) * F.fz
		local _, bank = Land.water(x, z)
		if bank > -1 and front > -13 then
			put(ground(x, z), if front > 9 then random:NextNumber(1, 2) else random:NextNumber(2.6, 5.4))
		end
	end
	-- Three wet stones in the pool, to hop over.
	for i, p in { { 40, 9 }, { 46, 3 }, { 52, 9 } } do
		Forest.rock(m, "StoneFlat", by(p[1], p[2], Land.Pool.level - 1.6), 2.9 + i * 0.2, random)
	end
	-- Along the brook, and where it steps down.
	for i = 1, #Land.Brook - 1 do
		local a, b = Land.Brook[i], Land.Brook[i + 1]
		local along = V(b.x - a.x, 0, b.z - a.z)
		local side = V(-along.Z, 0, along.X).Unit
		for k = 0, math.floor(along.Magnitude / 6) do
			for _, s in { -1, 1 } do
				if random:NextNumber() < 0.55 then
					local p = V(a.x, 0, a.z) + along.Unit * (k * 6 + random:NextNumber(0, 4)) + side * s * random:NextNumber(5.6, 7.6)
					if Land.pathDistance(p.X, p.Z) > 5 then
						put(ground(p.X, p.Z), random:NextNumber(0.9, 2.6))
					end
				end
			end
		end
		if i > 1 and a.level < Land.Brook[i - 1].level then
			local high = Land.Brook[i - 1].level
			local holder = small(part(m, "Edge", V(1, 1, 1), CFrame.new(a.x, high, a.z), C(255, 255, 255), slate))
			holder.Transparency = 1
			local out = along.Unit
			for s = -3, 3 do
				local p = V(a.x, 0, a.z) + side * s * 1.75
				Forest.rock(m, if s % 2 == 0 then "StoneFlat" else "Stone", p - out * 0.8 + V(0, high - 1.7, 0), 2.2, random)
				strand(holder, p - out * 0.6 + V(0, high + 0.35, 0), p + out * 2.6 + V(0, a.level - 0.3, 0), out, 2.4, 0.25, 0.9, 2)
			end
			mist(V(a.x, a.level + 0.3, a.z) + out * 2.8, V(9, 0.3, 2), 8, 3.4, 3, m)
		end
	end
end

-- ── Ways ────────────────────────────────────────────────────────────────────
-- An arched bridge. The CFrame stands over the middle of the water, looking along the bridge.
local function bridge(parent: Instance, cf: CFrame, long: number, rise: number)
	local m = group(parent, "Arch bridge")
	local count = math.floor(long / 1.1)
	local function on(t: number, x: number, y: number): Vector3
		return cf * V(x, y + rise * (1 - (2 * t - 1) ^ 2), long * (t - 0.5))
	end
	for i = 0, count - 1 do
		local t, u = i / count, (i + 1) / count
		local a, b = on(t, 0, 0), on(u, 0, 0)
		part(m, "Plank", V(6.4, 0.34, (b - a).Magnitude + 0.06), CFrame.lookAt(a:Lerp(b, 0.5), b), OAK:Lerp(WALNUT, (i * 7 % 5) / 7), wood)
	end
	for _, x in { -3.1, 3.1 } do
		local last: Vector3?, was: Vector3? = nil, nil
		for i = 0, 8 do
			local p = on(i / 8, x, 0)
			if last then
				small(rod(m, "Beam", last - V(0, 0.4, 0), p - V(0, 0.4, 0), 0.7, WALNUT, wood))
				small(rod(m, "Hand", (was :: Vector3), p + V(0, 3.1, 0), 0.4, OAK, wood))
			end
			if i % 2 == 0 then
				part(m, "Post", V(0.5, 3.6, 0.5), CFrame.new(p + V(0, 1.5, 0)) * cf.Rotation, WALNUT, wood)
			else
				small(rod(m, "Baluster", p, p + V(0, 3.1, 0), 0.2, WALNUT, wood))
			end
			last, was = p, p + V(0, 3.1, 0)
		end
	end
	for _, t in { 0, 1 } do
		for _, x in { -3.1, 3.1 } do
			local p = on(t, x, 3.5)
			small(egg(m, "Glow", V(0.7, 0.9, 0.7), CFrame.new(p), Build.Flame, Enum.Material.Neon))
			if x > 0 then
				local light = small(ball(m, "Glow", p, 0.3, Build.Flame, Enum.Material.Neon))
				Build.glow(light, 18, 0.5, Build.Warm)
			end
		end
	end
end

-- Flat stones up the trail, a rope on its open side, a lamp now and then.
local function trail(parent: Instance, random: Random)
	local m = group(parent, "Trail")
	local walked, last = 0, V(Land.Trail[1][1], 0, Land.Trail[1][2])
	local rope: Vector3? = nil
	for i = 1, #Land.Trail - 1 do
		local a, b = Land.Trail[i], Land.Trail[i + 1]
		local p, q = V(a[1], 0, a[2]), V(b[1], 0, b[2])
		local long = (q - p).Magnitude
		for d = 0, long - 1, 2.6 do
			local at = p:Lerp(q, d / long)
			local face = CFrame.lookAlong(ground(at.X, at.Z) + V(0, -0.12, 0), q - p)
			part(m, "Step", V(random:NextNumber(4.4, 5.6), 0.7, 2.3), face * CFrame.new(random:NextNumber(-0.3, 0.3), 0, 0) * CFrame.Angles(0, random:NextNumber(-0.09, 0.09), 0), C(126, 120, 114):Lerp(MOSSY, random:NextNumber(0, 0.7)), slate)
		end
		walked += long
		-- The open side is away from the middle of the hill.
		local out = (p - V(F.x, 0, F.z)).Unit * 3.9
		local post = ground(p.X + out.X, p.Z + out.Z)
		post = V(post.X, math.max(post.Y, a[3] - 1.4), post.Z)
		rod(m, "Post", post - V(0, 1.4, 0), post + V(0, 3.2, 0), 0.42, WALNUT, wood)
		if rope then
			local mid = (rope :: Vector3):Lerp(post, 0.5) + V(0, 2.4, 0)
			small(rod(m, "Rope", rope + V(0, 2.9, 0), mid, 0.2, C(158, 130, 92), Enum.Material.Fabric))
			small(rod(m, "Rope", mid, post + V(0, 2.9, 0), 0.2, C(158, 130, 92), Enum.Material.Fabric))
		end
		rope = post
		if i % 4 == 1 then
			Build.lamp(m, CFrame.new(post - OUT * 0), 5, Build.Warm, 26)
		end
	end
	return last
end

-- An arch of wood that roses and wisteria have grown over.
local function arch(parent: Instance, cf: CFrame, random: Random)
	local m = group(parent, "Arch")
	for _, z in { -1.6, 1.6 } do
		local last: Vector3? = nil
		for i = 0, 10 do
			local a = i / 10 * math.pi
			local p = cf * V(math.cos(a) * 5.6, 6 + math.sin(a) * 4.6, z)
			if last then
				small(rod(m, "Bow", last, p, 0.4, WALNUT, wood))
			end
			last = p
		end
		for _, x in { -5.6, 5.6 } do
			rod(m, "Post", cf * V(x, -1.5, z), cf * V(x, 6, z), 0.5, WALNUT, wood)
		end
	end
	for i = 0, 10 do
		local a = i / 10 * math.pi
		small(rod(m, "Lath", cf * V(math.cos(a) * 5.6, 6 + math.sin(a) * 4.6, -1.9), cf * V(math.cos(a) * 5.6, 6 + math.sin(a) * 4.6, 1.9), 0.22, OAK, wood))
	end
	for i = 0, 8 do
		local a = i / 8 * math.pi
		local at = cf * CFrame.new(math.cos(a) * 5.7, 5.6 + math.sin(a) * 4.7, random:NextNumber(-1, 1))
		Forest.put(m, "Laurel", at * CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 6), (a - math.pi / 2)), random:NextNumber(2.2, 3))
	end
	for i = 1, 6 do
		Forest.wisteria(m, cf * V(-4.6 + i * 1.32, 9.6 - math.abs(i - 3.5) * 0.7, random:NextNumber(-1.2, 1.2)), random:NextNumber(1.8, 3), random)
	end
	for _, x in { -5.6, 5.6 } do
		for k = 0, 2 do
			Forest.put(m, "Rose", cf * CFrame.new(x * 1.06, k * 1.9 - 0.3, random:NextNumber(-1.2, 1.2)) * CFrame.Angles(0, k * 2 + x, 0), 2.6)
		end
	end
end

-- ── Flowers ─────────────────────────────────────────────────────────────────
-- Every kind grows in its own drift. Tints are laid over the picture of the flower.
type Kind = { name: string, low: number, high: number, room: number, tints: { Color3 } }
local WHITE = C(255, 255, 255)
local KINDS: { Kind } = {
	{ name = "Tulip", low = 2.5, high = 3.3, room = 2.8, tints = { WHITE, C(255, 214, 232), C(214, 170, 255) } },
	{ name = "Lavender", low = 2.6, high = 3.6, room = 3.2, tints = { WHITE, C(226, 214, 255) } },
	{ name = "Poppy", low = 2.3, high = 3.1, room = 2.6, tints = { WHITE, C(255, 226, 190) } },
	{ name = "Iris", low = 2.7, high = 3.7, room = 2.9, tints = { WHITE, C(210, 226, 255) } },
	{ name = "Hydrangea", low = 3, high = 4.2, room = 4.4, tints = { WHITE, C(255, 206, 236) } },
	{ name = "Rose", low = 2.8, high = 4, room = 4.2, tints = { WHITE, C(255, 180, 190), C(255, 226, 170) } },
	{ name = "Daisy", low = 1.8, high = 2.6, room = 2.5, tints = { WHITE } },
	{ name = "Sunflower", low = 5, high = 7, room = 3.8, tints = { WHITE } },
	{ name = "Foxglove", low = 3.8, high = 5.4, room = 3.2, tints = { WHITE, C(222, 190, 255) } },
	{ name = "Lily", low = 2.8, high = 3.8, room = 3, tints = { WHITE, C(255, 230, 196) } },
	{ name = "FlowerA", low = 1.8, high = 2.6, room = 2.8, tints = { WHITE } },
	{ name = "FlowerB", low = 1.8, high = 2.6, room = 2.6, tints = { WHITE, C(255, 190, 220) } },
	{ name = "FlowerC", low = 2.2, high = 3, room = 1.9, tints = { WHITE, C(255, 200, 150) } },
	{ name = "FlowerD", low = 2.2, high = 3, room = 1.9, tints = { WHITE, C(200, 190, 255) } },
}

-- Whether a flower may stand here.
local lines: { { number } } = {}
for _, l in TreePlan.Lines do
	table.insert(lines, { Land.Tree.x + l.x, Land.Tree.z + l.z, 11 })
end
local FREE = { { Land.Fire.x, Land.Fire.z, 17 }, { -72, -34, 14 }, { Land.Draught.x, Land.Draught.z, 12 }, { Land.Gate.x, Land.Gate.z, 16 }, { -78, 132, 11 }, { -262, -62, 12 }, { -24, -64, 9 } }
local function open(x: number, z: number): boolean
	for _, list in { FREE, lines } do
		for _, f in list do
			if (x - f[1]) ^ 2 + (z - f[2]) ^ 2 < f[3] ^ 2 then
				return false
			end
		end
	end
	local tx, tz = x - Land.Tree.x, z - Land.Tree.z
	-- The way to the stairs.
	local along = tx * math.cos(TreePlan.Foot) + tz * math.sin(TreePlan.Foot)
	local across = math.abs(tx * math.sin(TreePlan.Foot) - tz * math.cos(TreePlan.Foot))
	if along > 0 and along < 76 and across < 8 then
		return false
	end
	if Land.height(x, z) < 1.5 or Land.pathDistance(x, z) < 5.4 or Land.trail(x, z) < 5 or Land.steep(x, z) > 0.95 then
		return false
	end
	local _, bank = Land.water(x, z)
	return bank > 1.8
end

local function flowers(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Flowers"
	folder.Parent = parent
	local random = Random.new(23)
	-- Drifts: every spot belongs to the nearest of these points, and grows what that point grows.
	local seeds: { { number } } = {}
	for i = 1, 120 do
		local a, r = i * 2.39996, 46 + 160 * math.sqrt(i / 120)
		table.insert(seeds, { Land.Tree.x + math.cos(a) * r + random:NextNumber(-7, 7), Land.Tree.z + math.sin(a) * r + random:NextNumber(-7, 7), (i * 5 + i // 14) % #KINDS + 1, random:NextInteger(1, 3) })
	end
	local cells: { [number]: { { number } } } = {}
	local count = 0
	for _ = 1, 26000 do
		if count >= 2300 then
			break
		end
		local a, r = random:NextNumber(0, math.pi * 2), math.sqrt(random:NextNumber(Land.Garden.near ^ 2, 206 ^ 2))
		local x, z = Land.Tree.x + math.cos(a) * r, Land.Tree.z + math.sin(a) * r
		-- Out of the shade they only follow the hill.
		if r > Land.Garden.far and (x - F.x) ^ 2 + (z - F.z) ^ 2 > 84 ^ 2 or not open(x, z) then
			continue
		end
		-- Grass stays free between the drifts.
		if math.noise(x / 27, z / 27, 41) < -0.14 then
			continue
		end
		local best, own = math.huge, seeds[1]
		for _, s in seeds do
			local d = (x + math.noise(x / 9, z / 9, 3) * 9 - s[1]) ^ 2 + (z + math.noise(x / 9, z / 9, 8) * 9 - s[2]) ^ 2
			if d < best then
				best, own = d, s
			end
		end
		local kind = KINDS[own[3]]
		local free = true
		local i, k = x // 5, z // 5
		for di = -1, 1 do
			for dk = -1, 1 do
				for _, o in cells[(i + di) * 4096 + k + dk] or {} do
					if (o[1] - x) ^ 2 + (o[2] - z) ^ 2 < ((o[3] + kind.room) / 2) ^ 2 then
						free = false
					end
				end
			end
		end
		if not free then
			continue
		end
		local key = i * 4096 + k
		cells[key] = cells[key] or {}
		table.insert(cells[key], { x, z, kind.room })
		count += 1
		local tall = random:NextNumber(kind.low, kind.high)
		local deep = if kind.name == "Hydrangea" then tall * 0.24 else 0.15 -- its foot is not worth seeing
		local m = Forest.put(folder, kind.name, CFrame.new(ground(x, z) - V(0, deep, 0)) * CFrame.Angles(random:NextNumber(-0.07, 0.07), random:NextNumber(0, 6.28), random:NextNumber(-0.07, 0.07)), tall)
		local tint = kind.tints[(own[4] - 1) % #kind.tints + 1]
		if tint ~= WHITE then
			Forest.tint(m, tint)
		end
		if count % 250 == 0 then
			task.wait()
		end
	end
	folder:SetAttribute("Count", count)
end

-- ── The hollow behind the falls ─────────────────────────────────────────────
-- Cut out of the finished hill. It is meant to be found.
local CAVE = { u = F.cliff - 1, y = Land.Pool.level + 7.5 }
function Garden.carve()
	local t = workspace.Terrain
	local air = Enum.Material.Air
	t:FillBall(by(CAVE.u, 0, CAVE.y), 10, air)
	t:FillBall(by(CAVE.u - 6, 4, CAVE.y - 1), 8, air)
	t:FillBall(by(CAVE.u + 6, 0, CAVE.y - 1), 7, air)
	-- A level floor of rock, and a ledge that leads out on both sides of the water.
	local floor = CFrame.lookAlong(by(CAVE.u - 1, 0, Land.Pool.level - 3.4), OUT)
	t:FillBlock(floor, V(20, 6, 22), Enum.Material.Rock)
	t:FillBlock(CFrame.lookAlong(by(F.cliff + 8.5, 0, Land.Pool.level - 3.4), OUT), V(40, 6, 4), Enum.Material.Rock)
end

local function hollow(parent: Instance, random: Random)
	local m = group(parent, "Hollow")
	local low = Land.Pool.level + 1.7
	local at = CFrame.lookAlong(by(CAVE.u - 3, 1, low), OUT)
	small(rod(m, "Rug", at.Position, at * V(0, 0.12, 0), 9, C(66, 52, 70), Enum.Material.Carpet))
	small(rod(m, "Rug", at.Position, at * V(0, 0.15, 0), 8.2, C(150, 112, 74), Enum.Material.Carpet))
	small(rod(m, "Rug", at.Position, at * V(0, 0.18, 0), 7.8, C(74, 60, 82), Enum.Material.Carpet))
	for i = 0, 4 do
		local a = math.rad(0 + i * 45)
		local spot = at * CFrame.new(math.cos(a) * 3.1, 0.45, math.sin(a) * 3.1)
		small(egg(m, "Cushion", V(2, 0.7, 2), spot, ({ C(142, 68, 44), C(178, 130, 60), C(66, 96, 104) })[i % 3 + 1], Enum.Material.Fabric))
		Build.seat(m, "Sit", CFrame.lookAt(spot * V(0, 0.4, 0), at * V(0, 0.85, 0)), V(1.8, 0.2, 1.8))
	end
	for i, p in { V(0, 0, 0), V(0.5, 0, 0.3), V(-0.4, 0, 0.4) } do
		local foot = at * (p + V(0, 0.2, 0))
		small(rod(m, "Candle", foot, foot + V(0, 0.5 + i * 0.25, 0), 0.34, C(238, 226, 200), Enum.Material.SmoothPlastic))
		small(egg(m, "Wick", V(0.14, 0.36, 0.14), CFrame.new(foot + V(0, 0.75 + i * 0.25, 0)), Build.Flame, Enum.Material.Neon))
	end
	local warm = small(ball(m, "Glow", at * V(0, 2.2, 0), 0.2, Build.Flame, Enum.Material.Neon))
	warm.Transparency = 1
	Build.glow(warm, 22, 0.8, Build.Warm)
	-- Crystals on the back wall, with a cold light of their own.
	for i = 1, 11 do
		local a = math.rad(200 + i * 13)
		local foot = by(CAVE.u - 4 + math.sin(a) * 8.6, math.cos(a) * 9.5, low - 0.6 + (i % 3) * 0.8)
		local lean = CFrame.new(foot) * CFrame.Angles(random:NextNumber(-0.5, 0.5), random:NextNumber(0, 6), random:NextNumber(-0.5, 0.5))
		local tall = random:NextNumber(1.6, 4.4)
		local gem = small(part(m, "Crystal", V(tall * 0.24, tall, tall * 0.24), lean * CFrame.new(0, tall / 2, 0), C(132, 224, 236):Lerp(C(196, 150, 255), i % 4 / 4), Enum.Material.Glass))
		gem.Transparency, gem.Reflectance = 0.2, 0.1
		if i % 4 == 1 then
			Build.glow(gem, 15, 1.1, C(140, 214, 240))
		end
	end
end

-- ── Things to sit on and look at ────────────────────────────────────────────
local function blossom(parent: Instance, x: number, z: number, tall: number, random: Random)
	local m = Forest.tree(parent, "Dogwood", ground(x, z), tall, random)
	Forest.tint(m, C(255, 176, 206):Lerp(C(255, 226, 236), random:NextNumber()))
	m:SetAttribute("Leaf", C(255, 190, 214))
end

local function places(parent: Instance, random: Random)
	local m = group(parent, "Places")
	-- A stone round before the pool, with two benches and lamps, to watch the water.
	local x, z = -25, -63
	local mid = ground(x, z)
	for i = 0, 18 do
		local a, r = i * 2.4, math.sqrt(i / 18) * 6.4
		local p = ground(mid.X + math.cos(a) * r, mid.Z + math.sin(a) * r)
		small(rod(m, "Flag", p - V(0, 0.5, 0), p + V(0, 0.1, 0), random:NextNumber(2.6, 3.4), C(134, 126, 120):Lerp(MOSSY, random:NextNumber(0, 0.6)), slate))
	end
	local pool = V(Land.Pool.x, mid.Y, Land.Pool.z)
	local look = CFrame.lookAt(mid, pool)
	Build.bench(m, look * CFrame.new(-4.6, 0, 2.4) * CFrame.Angles(0, -0.2, 0))
	Build.bench(m, look * CFrame.new(4.6, 0, 2.4) * CFrame.Angles(0, 0.2, 0))
	-- On the top: one bench over the valley, under a blossom tree.
	local top = by(-2, 17, 0)
	local seat = ground(top.X, top.Z)
	Build.bench(m, CFrame.lookAlong(seat, OUT))
	Build.lamp(m, CFrame.new(ground(top.X - 5, top.Z)), 6, Build.Warm, 30)
	for _, p in { { -14, 27, 20 }, { -20, -14, 24 }, { 4, -26, 17 } } do
		local at = by(p[1], p[2], 0)
		blossom(m, at.X, at.Z, p[3], random)
	end
	for _, p in { { -92, 96, 19 }, { -138, 158, 22 }, { -206, 148, 20 }, { -252, 96, 23 }, { -290, 26, 20 }, { -6, 22, 19 }, { -186, -118, 21 }, { -238, -112, 18 } } do
		blossom(m, p[1], p[2], p[3], random)
	end
	-- Arches over the garden path.
	for _, w in { { -66, 84 }, { -142, 144 }, { -248, 93 }, { -268, 36 } } do
		local ax, az = w[1], w[2]
		local best, dir = math.huge, V(1, 0, 0)
		for _, path in Land.Paths do
			for i = 1, #path - 1 do
				local a, b = V(path[i][1], 0, path[i][2]), V(path[i + 1][1], 0, path[i + 1][2])
				local t = math.clamp((V(ax, 0, az) - a):Dot(b - a) / (b - a):Dot(b - a), 0, 1)
				local near = a:Lerp(b, t)
				if (near - V(ax, 0, az)).Magnitude < best then
					best, dir = (near - V(ax, 0, az)).Magnitude, (b - a).Unit
					w[3], w[4] = near.X, near.Z
				end
			end
		end
		arch(m, CFrame.lookAlong(ground(w[3], w[4]), dir), random)
	end
	-- Bird baths among the flowers.
	for _, p in { { -104, 112 }, { -196, 118 }, { -48, 8 } } do
		local at = ground(p[1], p[2])
		rod(m, "Bath", at - V(0, 0.6, 0), at + V(0, 0.5, 0), 2.4, C(150, 142, 134), slate)
		rod(m, "Bath", at, at + V(0, 3, 0), 0.9, C(150, 142, 134), slate)
		small(egg(m, "Bath", V(4.4, 1.5, 4.4), CFrame.new(at + V(0, 3.3, 0)), C(158, 150, 142), slate))
		local water = small(rod(m, "Bath", at + V(0, 3.95, 0), at + V(0, 4.06, 0), 3.7, C(110, 160, 176), Enum.Material.Glass))
		water.Transparency, water.Reflectance = 0.25, 0.3
	end
	-- Two bridges over the brook.
	for _, b in Land.Bridges do
		local a, c = ground(b[1], b[2]), ground(b[3], b[4])
		local flat = CFrame.lookAt(V(a.X, 0, a.Z), V(c.X, 0, c.Z))
		local mid2 = a:Lerp(c, 0.5)
		local high = math.max(a.Y, c.Y)
		bridge(m, CFrame.new(mid2.X, high + 0.1, mid2.Z) * flat.Rotation, (V(a.X, 0, a.Z) - V(c.X, 0, c.Z)).Magnitude, 2.4)
	end
	-- Lilies on the still water.
	for i = 1, 26 do
		local a, r = random:NextNumber(0, 6.28), random:NextNumber(9, 17)
		local lx, lz = Land.Pool.x + math.cos(a) * r, Land.Pool.z + math.sin(a) * r
		if (lx - F.x) * F.fx + (lz - F.z) * F.fz > F.cliff + 24 then
			local p = V(lx, Land.Pool.level + 0.08, lz)
			small(rod(m, "Pad", p, p + V(0, 0.07, 0), random:NextNumber(1.2, 2.2), C(74, 116, 62):Lerp(C(110, 140, 70), random:NextNumber()), Enum.Material.SmoothPlastic))
			if i % 3 == 0 then
				for k = 0, 5 do
					small(egg(m, "Petal", V(0.26, 0.6, 0.12), CFrame.new(p + V(0, 0.3, 0)) * CFrame.Angles(0, k * 1.05, 0) * CFrame.new(0, 0, 0.22) * CFrame.Angles(0.6, 0, 0), C(255, 206, 224), Enum.Material.SmoothPlastic))
				end
			end
		end
	end
	-- Ferns and reeds where it is wet.
	for i = 1, 150 do
		local fx, fz = random:NextNumber(-262, -30), random:NextNumber(-108, -44)
		local _, bank = Land.water(fx, fz)
		if bank > 0.6 and bank < 5 and Land.pathDistance(fx, fz) > 5 and Land.steep(fx, fz) < 1.4 then
			Forest.put(m, ({ "Fern", "FernTall", "Laurel" })[i % 3 + 1], CFrame.new(ground(fx, fz) - V(0, 0.2, 0)) * CFrame.Angles(0, i, 0), random:NextNumber(2, 4.2))
		end
	end
end

function Garden.build(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Garden"
	folder.Parent = parent
	local random = Random.new(77)
	falls(folder, random)
	stones(folder, random)
	trail(folder, random)
	hollow(folder, random)
	places(folder, random)
	flowers(folder)
	CollectionService:AddTag(folder, "Garden")
end

return Garden
