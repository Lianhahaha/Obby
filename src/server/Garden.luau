--!strict
-- What lies under the great tree: drifts of flowers, the big hill with its falls, the pool, the brook and its bridges.
-- Where the ground rises and where water stands is in Land.luau; this file puts things on it.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local TreePlan = require(ReplicatedStorage:WaitForChild("Shared").TreePlan)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)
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
local function strand(holder: BasePart, from: Vector3, to: Vector3, out: Vector3, wide: number, thin: number, speed: number, bow: number, flat: boolean?)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = holder, holder
	a.WorldCFrame = CFrame.lookAlong(from, out) * CFrame.Angles(0, math.rad(90), 0) -- X points outward
	b.WorldCFrame = CFrame.lookAlong(to, -Vector3.yAxis, out) * CFrame.Angles(0, math.rad(90), 0) -- and down
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.CurveSize0, beam.CurveSize1 = bow, (from.Y - to.Y) * 0.45
	beam.Width0, beam.Width1 = wide, wide * 1.35
	beam.Segments, beam.FaceCamera = 18, not flat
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

-- White water that lies on the pool, spreads and is gone.
local function foam(parent: Instance, at: Vector3, size: Vector3, rate: number, big: number)
	local source = small(part(parent, "Foam", size, CFrame.new(at) * CFrame.lookAlong(Vector3.zero, OUT), C(255, 255, 255), Enum.Material.SmoothPlastic))
	source.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Orientation = SPRAY, Enum.ParticleOrientation.VelocityPerpendicular
	e.Rate, e.Lifetime, e.Speed = rate, NumberRange.new(2.4, 4), NumberRange.new(0.03, 0.05)
	e.Acceleration = OUT * 0.01 -- just enough to lie level and still drift
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-10, 10)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, big * 0.4), NumberSequenceKeypoint.new(1, big) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightInfluence, e.EmissionDirection = ColorSequence.new(C(236, 232, 236)), 1, Enum.NormalId.Top
	e.Parent = source
end

local LEDGE = { u = F.cliff + 8, y = 35 } -- the water breaks here on its way down
local function falls(parent: Instance, random: Random)
	local m = group(parent, "Falls")
	local top, low = Land.Spring.level + 0.4, Land.Pool.level
	local holder = small(part(m, "Edge", V(1, 1, 1), CFrame.new(by(F.cliff, 0, top)), C(255, 255, 255), slate))
	holder.Transparency = 1
	-- Over the edge and onto the ledge: narrow and close.
	for i = 0, 7 do
		local v = -3.9 + i * 1.11 + random:NextNumber(-0.2, 0.2)
		strand(holder, by(F.cliff - 1, v, top + random:NextNumber(-0.2, 0.2)), by(LEDGE.u + random:NextNumber(-0.8, 0.8), v * 1.3, LEDGE.y + random:NextNumber(-1, 0.8)), OUT, random:NextNumber(1.5, 2.8), random:NextNumber(0.2, 0.5), random:NextNumber(1.4, 1.9), 7)
	end
	-- From the ledge into the pool: wider, thinner, and no strand like the next.
	for i = 0, 12 do
		local v = -6.2 + i * 1.03 + random:NextNumber(-0.35, 0.35)
		local far = random:NextNumber(-1, 1.6)
		strand(holder, by(LEDGE.u + 0.6 + far * 0.5, v, LEDGE.y + random:NextNumber(-1.8, 1)), by(F.cliff + 11.6 + far, v * 1.24, low - 0.6), OUT, random:NextNumber(0.9, 2.7), random:NextNumber(0.25, 0.66), random:NextNumber(1.5, 2.4), random:NextNumber(2, 5))
	end
	-- Thin streams that find their own way down the rock.
	for _, w in { { 10.6, 50, 0.9 }, { 12.4, 43, 0.7 }, { -11.2, 47, 1.1 }, { -13.6, 38, 0.6 } } do
		strand(holder, by(F.cliff + 6.6, w[1], w[2]), by(F.cliff + 11.4, w[1] * 1.03, low - 0.4), OUT, w[3], 0.4, random:NextNumber(1.6, 2.2), 2)
		mist(by(F.cliff + 11.6, w[1] * 1.03, low + 0.3), V(1.6, 0.2, 1.6), 3, 2.4, 2, m)
	end
	for i, v in { -5.4, -2, 1.8, 5.2 } do
		Forest.rock(m, if i % 2 == 0 then "BoulderMoss" else "BoulderWide", by(LEDGE.u - 2.8, v, LEDGE.y - 4.6), 5 + i % 2, random)
	end
	mist(by(LEDGE.u + 1, 0, LEDGE.y + 0.5), V(11, 0.4, 2), 9, 5, 4, m)
	local spray = mist(by(F.cliff + 12, 0, low + 0.4), V(17, 0.4, 5), 24, 12, 7, m)
	sound(spray, 9118187543, 0.9, 16, 190)
	foam(m, by(F.cliff + 14.5, 0, low + 0.12), V(20, 0.1, 8), 16, 6)
	foam(m, by(F.cliff + 22, 0, low + 0.12), V(20, 0.1, 9), 5, 4)
	return m
end

-- Ferns on every ledge of the cliff, and long blossoms where it hangs over. Called when the rocks stand.
local function cliff(parent: Instance, random: Random)
	local m = group(parent, "Cliff green")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain, parent:FindFirstChild("Stones") :: Instance, parent:FindFirstChild("Falls") :: Instance }
	local count = 0
	for i = 1, 260 do
		local v, y = random:NextNumber(-40, 40), random:NextNumber(13, 60)
		if math.abs(v) < 8.4 or count >= 95 then
			continue
		end
		local from = by(70, v, y)
		local hit = workspace:Raycast(from, -OUT * 90, params)
		if not hit or hit.Position.Y < Land.Pool.level + 3 or (hit.Position - from).Magnitude < 20 then
			continue
		end
		count += 1
		local at, n = hit.Position - hit.Normal * 0.3, hit.Normal
		if n.Y > 0.3 then
			Forest.put(m, ({ "Fern", "FernTall", "Laurel" })[i % 3 + 1], CFrame.new(at - V(0, 0.4, 0)) * CFrame.Angles(0, i, 0), random:NextNumber(2.6, 5))
		elseif i % 3 == 0 then
			Forest.wisteria(m, at + n * 0.7, random:NextNumber(3, 6), random)
		else
			-- Rooted in a crack: it leans out of the wall.
			local side = V(-n.Z, 0, n.X)
			local up = (Vector3.yAxis + n * 1.1).Unit
			Forest.put(m, if i % 2 == 0 then "Fern" else "Laurel", CFrame.fromMatrix(at, side.Unit, up), random:NextNumber(2.4, 4.4))
		end
	end
	m:SetAttribute("Count", count)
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
			if y < 27 and math.abs(v) < 27 then
				v = side * random:NextNumber(28, 36) -- the way behind the water stays open
			end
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
				strand(holder, p - out * 0.6 + V(0, high + 0.35, 0), p + out * (2.2 + (s % 3) * 0.5) + V(0, a.level - 0.3, 0), out, if s % 2 == 0 then 2.3 else 1.5, if s % 2 == 0 then 0.5 else 0.35, 0.8 + (s % 3) * 0.2, 1.4, true)
			end
			mist(V(a.x, a.level + 0.3, a.z) + out * 2.8, V(9, 0.3, 2), 8, 3.4, 3, m)
			foam(m, V(a.x, a.level + 0.1, a.z) + out * 3.6, V(9, 0.1, 4), 7, 3)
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
			Build.lamp(m, CFrame.new(on(t, x, 2.9)) * cf.Rotation, 0.5, Build.Warm, if x > 0 then 20 else 10)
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

-- The pavilion: eight walnut posts on stone, a slate roof with wide eaves, and a fire in the middle to sit round.
-- One side is the door; seven have a seat.
local STONE, ROOF, COPPER, IRON = C(112, 110, 110), C(70, 78, 84), C(168, 104, 66), Build.Iron
local function rotunda(parent: Instance, random: Random)
	local m = group(parent, "Rotunda")
	local at = ground(Land.Rotunda.x, Land.Rotunda.z)
	local high = at.Y
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		high = math.max(high, ground(at.X + math.cos(a) * 9, at.Z + math.sin(a) * 9).Y)
	end
	local cf = CFrame.lookAt(V(at.X, high + 0.5, at.Z), V(-190, high + 0.5, 138))
	local metal = Enum.Material.Metal
	rod(m, "Floor", cf * V(0, -3, 0), cf.Position, 21.4, C(98, 96, 96), slate)
	rod(m, "Floor", cf.Position, cf * V(0, 0.12, 0), 19.6, C(136, 130, 124), slate)
	rod(m, "Floor", cf * V(0, 0.12, 0), cf * V(0, 0.17, 0), 11.4, C(84, 82, 84), slate)
	rod(m, "Floor", cf * V(0, 0.17, 0), cf * V(0, 0.21, 0), 10.6, C(124, 118, 112), slate)
	for i = 0, 1 do
		part(m, "Stair", V(6.4, 1.6, 2), cf * CFrame.new(0, -0.95 - i * 0.55, -10.6 - i * 1.5), C(120, 116, 112), slate)
	end
	local function round(k: number, r: number, y: number): Vector3 -- k = 0.5 is the middle of the door
		local a = (k - 0.5) / 8 * math.pi * 2
		return cf * V(math.sin(a) * r, y, -math.cos(a) * r)
	end
	local EAVE, TIP = 9.7, 16.6
	for k = 0, 7 do
		local foot = round(k, 8.6, 0)
		local face = CFrame.lookAt(foot, V(cf.X, foot.Y, cf.Z))
		part(m, "Plinth", V(1.8, 2.6, 1.8), face * CFrame.new(0, 1.3, 0), STONE, slate)
		small(part(m, "Plinth", V(2.1, 0.3, 2.1), face * CFrame.new(0, 2.7, 0), C(134, 130, 126), slate))
		part(m, "Post", V(0.85, 7.6, 0.85), face * CFrame.new(0, 6.4, 0), WALNUT, wood)
		small(part(m, "Collar", V(1, 0.35, 1), face * CFrame.new(0, 3.05, 0), IRON, metal))
		-- Ring beam, braces and rafters.
		small(rod(m, "Beam", round(k, 8.6, 10), round(k + 1, 8.6, 10), 0.75, WALNUT, wood))
		for _, s in { -1, 1 } do
			small(rod(m, "Brace", round(k, 8.6, 7.6), round(k + s * 0.3, 8.6, 9.8), 0.34, WALNUT, wood))
		end
		small(rod(m, "Rafter", round(k, 11.3, EAVE - 0.15), cf * V(0, TIP - 0.3, 0), 0.42, OAK, wood))
		-- Four courses of slate on each side of the roof, every one a little over the next.
		for i = 0, 3 do
			local function edge(n: number, t: number, up: number): Vector3
				return round(n, 11.6 * (1 - t), EAVE + (TIP - EAVE) * t + up)
			end
			local t0, t1 = i / 4, (i + 1) / 4 + 0.02
			local color = ROOF:Lerp(C(48, 54, 60), ((i + k) % 3) * 0.22)
			Build.triangle(m, edge(k, t0, 0.24), edge(k + 1, t0, 0.24), edge(k, math.min(1, t1), 0.1), 0.22, color, slate)
			if i < 3 then
				Build.triangle(m, edge(k + 1, t0, 0.24), edge(k + 1, t1, 0.1), edge(k, t1, 0.1), 0.22, color, slate)
			end
		end
		small(rod(m, "Hip", round(k, 11.7, EAVE + 0.32), cf * V(0, TIP + 0.3, 0), 0.34, COPPER, metal))
		small(rod(m, "Gutter", round(k, 11.7, EAVE + 0.1), round(k + 1, 11.7, EAVE + 0.1), 0.3, COPPER, metal))
		if k > 0 then
			local mid = round(k + 0.5, 7.1, 1.7)
			local seat = CFrame.lookAt(mid, V(cf.X, mid.Y, cf.Z))
			part(m, "Bench", V(5, 0.35, 1.8), seat, OAK, wood)
			small(part(m, "Cushion", V(4.7, 0.22, 1.6), seat * CFrame.new(0, 0.28, 0), C(62, 76, 84), Enum.Material.Leather))
			for i = 0, 2 do
				small(part(m, "Back", V(5.2, 0.42, 0.18), seat * CFrame.new(0, 0.95 + i * 0.62, 1.05 + i * 0.05), WALNUT, wood))
			end
			for _, x in { -2.1, 2.1 } do
				small(part(m, "Leg", V(0.5, 1.5, 1.5), seat * CFrame.new(x, -0.85, 0), STONE, slate))
				Build.seat(m, "Sit", seat * CFrame.new(x * 0.6, 0.42, 0), V(1.9, 0.2, 1.4))
			end
		end
		if k % 2 == 0 then
			Rooms.hanging(m, round(k + 0.5, 8.6, 9.6), 1.6, 20, 0.16)
		end
		-- Ferns and stones at the foot, nothing that blooms.
		if k > 1 then
			local out = round(k, 11.6, 0)
			Forest.put(m, if k % 2 == 0 then "Fern" else "FernTall", CFrame.new(ground(out.X, out.Z) - V(0, 0.2, 0)) * CFrame.Angles(0, k * 2, 0), 3)
			local by2 = round(k + 0.45, 11.8, 0)
			Forest.rock(m, "StoneFlat", ground(by2.X, by2.Z), 1.3, random)
		end
	end
	small(rod(m, "Tip", cf * V(0, TIP, 0), cf * V(0, TIP + 2.4, 0), 0.3, COPPER, metal))
	small(ball(m, "Tip", cf * V(0, TIP + 0.8, 0), 0.9, COPPER, metal))
	-- The fire bowl.
	rod(m, "Bowl", cf * V(0, 0.1, 0), cf * V(0, 0.9, 0), 2.6, STONE, slate)
	rod(m, "Bowl", cf * V(0, 0.9, 0), cf * V(0, 1.7, 0), 4.2, C(92, 90, 92), slate)
	small(rod(m, "Bowl", cf * V(0, 1.7, 0), cf * V(0, 1.86, 0), 4.5, COPPER, metal))
	small(rod(m, "Coals", cf * V(0, 1.8, 0), cf * V(0, 1.92, 0), 3.7, C(34, 30, 30), slate))
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		small(rod(m, "Log", cf * V(math.cos(a) * 1.3, 1.95, math.sin(a) * 1.3), cf * V(-math.cos(a) * 0.2, 2.6, -math.sin(a) * 0.2), 0.36, Build.Bark, wood))
	end
	local ember = small(part(m, "Ember", V(1.2, 0.3, 1.2), cf * CFrame.new(0, 2, 0), C(255, 110, 44), Enum.Material.Neon))
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat = 5, 9
	fire.Color, fire.SecondaryColor = C(255, 164, 82), C(214, 70, 34)
	fire.Parent = ember
	local light = Build.glow(ember, 26, 0.4, C(255, 158, 84))
	light.Name = "FireLight"
	CollectionService:AddTag(light, "FireLight")
end

local function borders(parent: Instance, random: Random)
	local m = group(parent, "Borders")
	local NAMES = { "Lavender", "Cosmos", "Tulip", "Lavender", "BluePoppy", "Cosmos" }
	local run = 0
	for n, path in Land.Paths do
		for i = 1, #path - 1 do
			local a, b = V(path[i][1], 0, path[i][2]), V(path[i + 1][1], 0, path[i + 1][2])
			local along = b - a
			local side = V(-along.Z, 0, along.X).Unit
			for d = 0, along.Magnitude, 2.5 do
				run += 1
				for _, s in { -1, 1 } do
					local p = a + along.Unit * d + side * s * (5.2 + math.noise(d / 9, n, s) * 0.8)
					local tx, tz = p.X - Land.Tree.x, p.Z - Land.Tree.z
					local far = math.sqrt(tx * tx + tz * tz)
					local _, bank = Land.water(p.X, p.Z)
					-- Not across another path, not in the way to the stairs, only in the garden.
					if far < 60 or far > Land.Garden.far + 6 or Land.pathDistance(p.X, p.Z) < 4.3 or Land.trail(p.X, p.Z) < 4.5 or bank < 2.5 or not Garden.free(p.X, p.Z) then
						continue
					end
					if run % 2 == 0 then
						local q = p + side * s * 1.5
						Forest.put(m, NAMES[(run // 14 + n) % #NAMES + 1], CFrame.new(ground(q.X, q.Z) - V(0, 0.15, 0)) * CFrame.Angles(0, run, 0), random:NextNumber(1.5, 2.1))
					end
				end
			end
		end
	end
	m:SetAttribute("Count", #m:GetChildren())
end

-- ── Flowers ─────────────────────────────────────────────────────────────────
-- Every kind grows in its own drift. Tints are laid over the picture of the flower.
type Kind = { name: string, low: number, high: number, room: number, tints: { Color3 } }
local WHITE = C(255, 255, 255)
local KINDS: { Kind } = {
	{ name = "Tulip", low = 2.5, high = 3.3, room = 2.8, tints = { WHITE, C(255, 206, 164), C(232, 220, 255) } },
	{ name = "Lavender", low = 2.6, high = 3.6, room = 3.2, tints = { WHITE, C(226, 214, 255) } },
	{ name = "BluePoppy", low = 2.3, high = 3.1, room = 2.6, tints = { WHITE, C(226, 220, 255) } },
	{ name = "Iris", low = 2.7, high = 3.7, room = 2.9, tints = { WHITE, C(210, 226, 255) } },
	{ name = "Hydrangea", low = 3, high = 4.2, room = 4.4, tints = { WHITE, C(226, 236, 255) } },
	{ name = "Rose", low = 2.8, high = 4, room = 4.2, tints = { WHITE, C(255, 232, 196), C(255, 214, 196) } },
	{ name = "Cosmos", low = 1.8, high = 2.6, room = 2.5, tints = { WHITE } },
	{ name = "Delphinium", low = 5, high = 7, room = 3.8, tints = { WHITE } },
	{ name = "Bellflower", low = 3.8, high = 5.4, room = 3.2, tints = { WHITE, C(214, 224, 255) } },
	{ name = "Lily", low = 2.8, high = 3.8, room = 3, tints = { WHITE, C(255, 240, 214) } },
	{ name = "FlowerA", low = 1.8, high = 2.6, room = 2.8, tints = { WHITE } },
	{ name = "FlowerB", low = 1.8, high = 2.6, room = 2.6, tints = { WHITE, C(220, 226, 255) } },
	{ name = "FlowerC", low = 2.2, high = 3, room = 1.9, tints = { WHITE, C(255, 200, 150) } },
	{ name = "FlowerD", low = 2.2, high = 3, room = 1.9, tints = { WHITE, C(200, 190, 255) } },
}

-- Whether a flower may stand here.
local lines: { { number } } = {}
for _, l in TreePlan.Lines do
	table.insert(lines, { Land.Tree.x + l.x, Land.Tree.z + l.z, 11 })
end
local FREE = { { Land.Fire.x, Land.Fire.z, 17 }, { -72, -34, 14 }, { Land.Draught.x, Land.Draught.z, 12 }, { Land.Gate.x, Land.Gate.z, 16 }, { -84, 134, 10 }, { 44, 36, 10 }, { -262, -62, 12 }, { -24, -64, 13 }, { Land.Rotunda.x, Land.Rotunda.z, 13 } }
-- Clear of everything that people walk to.
function Garden.free(x: number, z: number): boolean
	if Land.bench(x, z) < 6 then
		return false
	end
	for _, list in { FREE, lines } do
		for _, f in list do
			if (x - f[1]) ^ 2 + (z - f[2]) ^ 2 < f[3] ^ 2 then
				return false
			end
		end
	end
	return true
end
local function open(x: number, z: number): boolean
	if not Garden.free(x, z) then
		return false
	end
	local tx, tz = x - Land.Tree.x, z - Land.Tree.z
	-- The way to the stairs.
	local along = tx * math.cos(TreePlan.Foot) + tz * math.sin(TreePlan.Foot)
	local across = math.abs(tx * math.sin(TreePlan.Foot) - tz * math.cos(TreePlan.Foot))
	if along > 0 and along < 80 and across < 11 then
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
	for _ = 1, 40000 do
		if count >= 3600 then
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
	t:FillBlock(CFrame.lookAlong(by(F.cliff + 8.5, 0, Land.Pool.level + 5), OUT), V(42, 11, 6), air)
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
local function maple(parent: Instance, x: number, z: number, tall: number, random: Random)
	Forest.tree(parent, "Maple", ground(x, z), tall * 1.35, random, 14)
end

local function places(parent: Instance, random: Random)
	local m = group(parent, "Places")
	-- A stone round before the pool, with two benches and lamps, to watch the water.
	local x, z = -25, -63
	local mid = ground(x, z)
	for i = 0, 18 do
		local a, r = i * 2.4, math.sqrt(i / 18) * 3.7
		local p = ground(mid.X + math.cos(a) * r, mid.Z + math.sin(a) * r)
		small(rod(m, "Flag", p - V(0, 0.5, 0), p + V(0, 0.1, 0), random:NextNumber(2.6, 3.4), C(134, 126, 120):Lerp(MOSSY, random:NextNumber(0, 0.6)), slate))
	end
	local pool = V(Land.Pool.x, mid.Y, Land.Pool.z)
	local look = CFrame.lookAt(mid, pool)
	Build.bench(m, look * CFrame.new(-8, 0, 0.6) * CFrame.Angles(0, -0.2, 0))
	Build.bench(m, look * CFrame.new(8, 0, 0.6) * CFrame.Angles(0, 0.2, 0))
	-- On the top: one bench over the valley, under a maple.
	local top = by(-2, 17, 0)
	local seat = ground(top.X, top.Z)
	Build.bench(m, CFrame.lookAlong(seat, OUT))
	Build.lamp(m, CFrame.new(ground(top.X - 5, top.Z)), 6, Build.Warm, 30)
	for _, p in { { -14, 27, 20 }, { -20, -14, 24 }, { 4, -26, 17 } } do
		local at = by(p[1], p[2], 0)
		maple(m, at.X, at.Z, p[3], random)
	end
	for _, p in { { -92, 96, 19 }, { -138, 158, 22 }, { -206, 148, 20 }, { -252, 96, 23 }, { -290, 26, 20 }, { -6, 22, 19 }, { -186, -118, 21 }, { -238, -112, 18 } } do
		maple(m, p[1], p[2], p[3], random)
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
	for _, p in { { -104, 112 }, { -152, 122 }, { -48, 8 } } do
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
	cliff(folder, random)
	trail(folder, random)
	hollow(folder, random)
	places(folder, random)
	rotunda(folder, random)
	borders(folder, random)
	flowers(folder)
	CollectionService:AddTag(folder, "Garden")
end

return Garden
