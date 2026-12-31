--!strict
-- The forest seen from its path: a gate of two leaning stems, a fallen giant you walk under, mushrooms, ferns and mossy
-- stones beside the way, light that falls through the leaves, and the glade at its heart.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)
local Workshop = require(script.Parent.Workshop)

local Woodland = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, ground, group = Build.part, Build.rod, Build.ball, Build.egg, Build.ground, Build.group
local wood, smooth = Enum.Material.Wood, Enum.Material.SmoothPlastic
local BARK = C(200, 184, 172) -- over the scanned bark
local G = Land.Glade

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

local function bark(m: Instance, a: Vector3, b: Vector3, wide: number, solid: boolean): Part
	local p = rod(m, "Stem", a, b, wide, BARK, wood)
	p.MaterialVariant = "RedBark"
	p.CanCollide = solid
	return p
end

-- A family of mushrooms. Red ones wear white spots, pale ones glow a little.
local function mushrooms(parent: Instance, x: number, z: number, count: number, big: number, glows: boolean, random: Random)
	local m = group(parent, "Mushrooms")
	for i = 1, count do
		local a, r = random:NextNumber(0, 6.28), if i == 1 then 0 else big * random:NextNumber(0.7, 1.7)
		local tall = big * (if i == 1 then 1 else random:NextNumber(0.35, 0.75))
		local foot = ground(x + math.cos(a) * r, z + math.sin(a) * r)
		local lean = CFrame.new(foot) * CFrame.Angles(random:NextNumber(-0.16, 0.16), a, random:NextNumber(-0.16, 0.16))
		small(rod(m, "Stalk", lean * V(0, -0.2, 0), lean * V(0, tall, 0), tall * 0.24, C(206, 194, 170), smooth))
		local wide = tall * random:NextNumber(0.9, 1.2)
		local cap = small(egg(m, "Cap", V(wide, tall * 0.5, wide), lean * CFrame.new(0, tall * 0.98, 0), if glows then C(44, 84, 78) else C(104, 26, 22), if glows then Enum.Material.Neon else smooth))
		if glows then
			cap.Transparency = 0.15
		else
			small(rod(m, "Gills", lean * V(0, tall * 0.9, 0), lean * V(0, tall * 0.96, 0), wide * 0.92, C(198, 182, 152), smooth))
			for k = 1, if tall > 1 then 5 else 0 do
				local turn = k * 1.9
				small(ball(m, "Spot", lean * V(math.cos(turn) * wide * 0.3, tall * 1.17, math.sin(turn) * wide * 0.3), wide * 0.13, C(214, 204, 186), smooth))
			end
		end
	end
	if glows then
		local at = small(part(m, "Light", V(0.2, 0.2, 0.2), CFrame.new(ground(x, z) + V(0, big, 0)), C(120, 210, 190), smooth))
		at.Transparency = 1
		Build.glow(at, 12, 0.5, C(120, 220, 196))
	end
end

-- Light that comes down through a gap in the leaves.
local function shaft(parent: Instance, at: Vector3, wide: number, bright: number)
	local p = small(part(parent, "Sunbeam", V(0.2, 0.2, 0.2), CFrame.new(at), C(255, 210, 150), smooth))
	p.Transparency = 1
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	low.Position, high.Position = V(0, -1, 0), V(17, 34, -9)
	low.Parent, high.Parent = p, p
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = high, low
	beam.Width0, beam.Width1, beam.FaceCamera, beam.Segments = wide * 0.55, wide, true, 1
	beam.Color = ColorSequence.new(C(255, 196, 128))
	beam.LightEmission, beam.LightInfluence = 0.7, 0
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 1 - bright), NumberSequenceKeypoint.new(0.75, 1 - bright * 0.6), NumberSequenceKeypoint.new(1, 1) })
	beam.Parent = p
end

local function fireflies(parent: Instance, at: Vector3, size: Vector3, rate: number)
	local p = small(part(parent, "Fireflies", size, CFrame.new(at), C(255, 230, 150), smooth))
	p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = rate, NumberRange.new(4, 8), NumberRange.new(0.3, 1.1), Vector2.new(180, 180)
	e.Size, e.LightEmission, e.LightInfluence, e.Brightness = NumberSequence.new(0.17), 1, 0, 2.5
	e.Color = ColorSequence.new(C(214, 236, 120))
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.45, 0.9), NumberSequenceKeypoint.new(0.65, 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = p
end

-- Everything along the way in. The strip beside the path is free of trees (Land.clear).
local function wayside(parent: Instance, random: Random)
	local m = group(parent, "Wayside")
	local path = Land.Paths[#Land.Paths]
	local side, turn = 1, 0
	for i = 3, #path - 1 do
		local a, b = V(path[i][1], 0, path[i][2]), V(path[i + 1][1], 0, path[i + 1][2])
		local along = (b - a).Unit
		local across = V(-along.Z, 0, along.X)
		local count = math.floor((b - a).Magnitude / 7)
		for k = 1, count do
			side, turn = -side, turn + 1
			local p = a:Lerp(b, (k - 0.5) / count) + across * side * random:NextNumber(9, 12)
			if Land.wood(p.X, p.Z) < 0 or (p - V(G.x, 0, G.z)).Magnitude < 27 or Land.pathDistance(p.X, p.Z) < 6.5 then
				continue
			end
			local at = ground(p.X, p.Z)
			local kind = turn % 6
			if kind == 0 then
				mushrooms(m, p.X, p.Z, 5, random:NextNumber(1.3, 2), false, random)
			elseif kind == 1 or kind == 4 then
				for _ = 1, 3 do
					local q = ground(p.X + random:NextNumber(-2.6, 2.6), p.Z + random:NextNumber(-2.6, 2.6))
					Forest.put(m, "Fern", CFrame.new(q - V(0, 0.2, 0)) * CFrame.Angles(0, random:NextNumber(0, 6), 0), random:NextNumber(2.4, 4))
				end
			elseif kind == 2 then
				Forest.rock(m, "BoulderMoss", at, random:NextNumber(2.4, 3.8), random)
				Forest.put(m, "Clover", CFrame.new(ground(p.X + 2.4, p.Z + 1)), 1.1)
				Forest.put(m, "FernTall", CFrame.new(ground(p.X - 1.8, p.Z - 1.4) - V(0, 0.3, 0)) * CFrame.Angles(0, turn, 0), 4.6)
			elseif kind == 3 then
				Forest.rock(m, if turn % 4 == 1 then "LogMossy" else "Stump", at, random:NextNumber(2.6, 3.4), random)
				mushrooms(m, p.X + across.X * -side * 2.6, p.Z + across.Z * -side * 2.6, 4, 0.9, true, random)
			else
				for _ = 1, 4 do
					local q = ground(p.X + random:NextNumber(-2, 2), p.Z + random:NextNumber(-2, 2))
					Forest.put(m, "Bellflower", CFrame.new(q) * CFrame.Angles(0, random:NextNumber(0, 6), 0), random:NextNumber(2.4, 3.8))
				end
			end
			if turn % 4 == 0 then
				shaft(m, a:Lerp(b, (k - 0.5) / count) + across * -side * 6 + V(0, at.Y, 0), random:NextNumber(5, 9), 0.2)
			end
		end
		local mid = a:Lerp(b, 0.5)
		fireflies(m, ground(mid.X, mid.Z) + V(0, 5, 0), V(46, 8, 46), 5)
	end
end

-- The way in: two old stems lean together over the path. A lantern hangs where they meet.
local function doorway(parent: Instance, random: Random)
	local m = group(parent, "ForestGate")
	local at = ground(44, -190)
	local cf = CFrame.lookAt(at, at + V(-40, 0, -68))
	for _, s in { -1, 1 } do
		local last = cf * V(s * 9.4, -1.5, 0)
		for i = 1, 6 do
			local t = i / 6
			local p = cf * V(s * (9.4 - 9.8 * t ^ 1.7), -1.5 + 18 * t ^ 0.86, s * t * 1.1)
			bark(m, last, p, 2.6 - 1.5 * t, i < 4)
			small(ball(m, "Knot", p, 2.55 - 1.5 * t, BARK, wood)).MaterialVariant = "RedBark"
			last = p
		end
		for i = 1, 4 do -- roots
			local a = i / 4 * math.pi * 2 + 0.4
			bark(m, cf * V(s * 9.4, 1.4, 0), cf * V(s * 9.4 + math.cos(a) * 3.4, -0.7, math.sin(a) * 3.4), 0.9, false)
		end
		Forest.put(m, "Fern", cf * CFrame.new(s * 11.6, -0.2, 1.4), 3.6)
		Forest.put(m, "FernTall", cf * CFrame.new(s * 12.8, -0.3, -1.4), 5.4)
		mushrooms(m, (cf * V(s * 7.4, 0, 2.2)).X, (cf * V(s * 7.4, 0, 2.2)).Z, 4, 1.4, false, random)
	end
	Rooms.hanging(m, cf * V(0, 15.6, 0), 3, 30, 0.3)
	Build.sign(m, cf * CFrame.new(0, 10.4, 0) , V(8, 2.4, 0.4), "The old forest", "A fire burns in its glade")
	for _, x in { -3.2, 3.2 } do
		small(rod(m, "Rope", cf * V(x, 11.4, 0), cf * V(x * 0.7, 15.4, 0), 0.12, C(120, 96, 66), Enum.Material.Fabric))
	end
end

-- One of the old giants fell long ago and leans on its neighbour. The path goes on under it. Trunk and torn roots are
-- scans; on its back grows what grows on a real one: moss, ferns, saplings and shelves of fungus.
local function fallen(parent: Instance, random: Random)
	local m = group(parent, "Fallen")
	local Models = game:GetService("ServerStorage"):WaitForChild("Nature")
	local x, z = 1, -270
	local at = ground(x, z)
	local cf = CFrame.lookAt(at, at + V(-36, 0, -72)) * CFrame.Angles(0, 0.24, 0) -- along the path; the trunk lies across it
	local low, high = cf * V(-28, 3.2, 0), cf * V(33, 29, 0)
	local dir = (high - low).Unit
	local function scan(name: string, size: Vector3, frame: CFrame): MeshPart
		local p = ((Models:FindFirstChild(name) :: Model):FindFirstChild("Rock") :: MeshPart):Clone()
		p.Name, p.Size, p.CFrame = name, size, frame
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, true
		p.Parent = m
		return p
	end
	local up = V(0, 1, 0)
	local side = dir:Cross(up).Unit
	local lying = CFrame.fromMatrix(low:Lerp(high, 0.5), dir, side:Cross(dir))
	scan("LogMossy", V(66, 8.8, 9.2), lying)
	local function weathered(p: MeshPart) -- grey like the trunk, not freshly cut red
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		if skin then
			skin.Color = C(176, 190, 184)
		end
		p.Color = C(176, 190, 184)
	end
	-- The root plate stands up out of the ground it tore open.
	local plate = CFrame.fromMatrix(low - dir * 0.6, side:Cross(dir), dir)
	weathered(scan("Stump", V(19, 11, 18.5), plate * CFrame.Angles(0, 0.7, 0)))
	weathered(scan("Stump", V(16, 9, 15), plate * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 2.6, 0)))
	for i = 1, 5 do -- ferns root in the seam
		local p = low + dir * (2.6 + i * 0.7) + side * (i - 3) * 1.1 + up * (3.4 - math.abs(i - 3) * 0.5)
		Forest.put(m, "Fern", CFrame.new(p) * CFrame.Angles(0, i * 1.9, 0), 2 + (i % 2) * 0.7)
	end
	-- What people bump into and walk on.
	for i = 0, 5 do
		rod(m, "Body", low:Lerp(high, i / 6), low:Lerp(high, (i + 1) / 6), 7.4, BARK, wood).Transparency = 1
	end
	ball(m, "Body", low - dir * 3, 10, BARK, wood).Transparency = 1
	-- The hollow it left, with stones that came up with the roots.
	local pit = low - V(dir.X, 0, dir.Z).Unit * 7
	small(egg(m, "Earth", V(17, 1.6, 15), CFrame.new(ground(pit.X, pit.Z)), C(74, 56, 44), Enum.Material.Ground))
	for i = 1, 8 do
		local a = i * 2.4
		local p = ground(pit.X + math.cos(a) * (3 + i * 0.7), pit.Z + math.sin(a) * (3 + i * 0.7))
		Forest.rock(m, if i % 3 == 0 then "BoulderMoss" else "Stone", p + V(0, 0.5, 0), if i % 3 == 0 then 2.6 else random:NextNumber(0.8, 1.5), random)
		if i % 2 == 0 then
			Forest.put(m, if i % 4 == 0 then "FernTall" else "Fern", CFrame.new(ground(p.X + 2, p.Z + 1)) * CFrame.Angles(0, i, 0), if i % 4 == 0 then 4.4 else 3)
		end
	end
	local function on(t: number, turn: number, out: number): CFrame -- a spot on the bark, turned round the trunk; 0 is its back
		local normal = side:Cross(dir) * math.cos(turn) + side * math.sin(turn)
		return CFrame.fromMatrix(low:Lerp(high, t) + normal * out, dir, normal)
	end
	for i = 1, 15 do
		local spot = on(i / 16 + random:NextNumber(-0.02, 0.02), random:NextNumber(-0.6, 0.6), 3.5)
		local name = ({ "Fern", "Clover", "Fern", "FlowerA", "Clover" })[i % 5 + 1]
		Forest.put(m, name, CFrame.new(spot.Position) * CFrame.Angles(random:NextNumber(-0.2, 0.2), i * 2, random:NextNumber(-0.2, 0.2)), if name == "Fern" then random:NextNumber(1.8, 3.2) else 1.4)
	end
	for _, s in { { 0.3, 9 }, { 0.62, 7 }, { 0.8, 11 } } do -- young trees that found light up here
		Forest.put(m, "BeechSlim", CFrame.new(on(s[1], 0.1, 3.4).Position) * CFrame.Angles(0, s[2], 0), s[2])
	end
	for i = 1, 7 do -- shelves of fungus, in families on both flanks
		local t, s = 0.1 + i * 0.105, if i % 2 == 0 then 1 else -1
		for k = 0, 3 do
			local big = random:NextNumber(0.9, 1.9)
			local spot = on(t + k * 0.011, s * (1.05 + k * 0.17), 3)
			small(egg(m, "Shelf", V(big, big * 0.24, big * 0.9), CFrame.new(spot.Position), C(150, 104, 66):Lerp(C(206, 176, 132), k / 3), wood))
			small(egg(m, "Shelf", V(big * 1.05, big * 0.1, big * 0.95), CFrame.new(spot.Position - V(0, big * 0.07, 0)), C(224, 208, 176), smooth))
		end
	end
	-- The neighbour that caught it.
	local foot = high + side * 5.6
	Forest.tree(m, "Redwood", ground(foot.X, foot.Z), 104, random, Forest.Clear)
	Rooms.hanging(m, low:Lerp(high, 0.64) - V(0, 3.8, 0), 2.4, 26, 0.08)
end

-- The glade: a fire, eight carved posts with lights between them, a ring of standing stones, a teller's chair.
local function glade(parent: Instance, random: Random)
	local m = group(parent, "Glade")
	Workshop.fire(m, G.x, G.z, 6, 8.2)
	local tops: { Vector3 } = {}
	for i = 0, 7 do
		local a = math.rad(112 + i / 7 * 316) -- open to the path, which comes from +Z
		local foot = ground(G.x + math.cos(a) * 19, G.z + math.sin(a) * 19)
		bark(m, foot - V(0, 1.4, 0), foot + V(math.cos(a) * -0.8, 9.4, math.sin(a) * -0.8), 0.95, true)
		local top = foot + V(math.cos(a) * -0.8, 9.2, math.sin(a) * -0.8)
		small(ball(m, "Knob", top + V(0, 0.4, 0), 1.2, C(96, 72, 60), wood))
		table.insert(tops, top)
		if i % 2 == 0 then
			Rooms.hanging(m, top + V(math.cos(a) * -1.1, -0.1, math.sin(a) * -1.1), 1.6, 24, 0.045)
			small(rod(m, "Arm", top, top + V(math.cos(a) * -1.4, 0, math.sin(a) * -1.4), 0.26, C(96, 72, 60), wood))
		end
	end
	for i = 1, 7 do
		Rooms.bulbs(m, tops[i], tops[i + 1], 1.5, 11)
	end
	for i = 1, 4 do
		Rooms.bulbs(m, tops[i], tops[i + 4], 1.9, 20)
	end
	-- Standing stones behind the posts, with old signs that still glow a little.
	for i = 0, 8 do
		local a = math.rad(118 + i / 8 * 304)
		local x, z = G.x + math.cos(a) * 25, G.z + math.sin(a) * 25
		local tall = random:NextNumber(5, 8.6)
		local foot = ground(x, z)
		local cf = CFrame.lookAt(foot, V(G.x, foot.Y, G.z)) * CFrame.Angles(random:NextNumber(-0.07, 0.07), 0, random:NextNumber(-0.09, 0.09))
		part(m, "Menhir", V(2.6, tall + 2, 1.5), cf * CFrame.new(0, tall / 2 - 1, 0), C(104, 104, 104), Enum.Material.Slate)
		small(egg(m, "Menhir", V(2.6, 1.7, 1.5), cf * CFrame.new(0, tall, 0), C(104, 104, 104), Enum.Material.Slate)).CastShadow = true
		small(egg(m, "Moss", V(2.4, 0.9, 1.5), cf * CFrame.new(0.2, tall + 0.6, 0), C(74, 98, 48), Enum.Material.Grass))
		local rune = C(34, 66, 60)
		for k = 0, 2 do
			small(part(m, "Rune", V(0.14, 0.9, 0.06), cf * CFrame.new(0, tall * 0.62 - k * 1.2, -0.76) * CFrame.Angles(0, 0, (i + k) % 3 * 0.5 - 0.5), rune, Enum.Material.Neon))
			small(part(m, "Rune", V(0.12, 0.6, 0.06), cf * CFrame.new(0.22, tall * 0.62 - k * 1.2 + 0.2, -0.76) * CFrame.Angles(0, 0, 0.9 - (i * k) % 3 * 0.8), rune, Enum.Material.Neon))
		end
		Forest.put(m, if i % 2 == 0 then "Fern" else "Bellflower", CFrame.new(ground(x + math.cos(a + 1.5) * 2.6, z + math.sin(a + 1.5) * 2.6)), random:NextNumber(2.6, 3.8))
	end
	-- A chair cut out of a stump, for whoever has a story.
	local at = ground(G.x, G.z - 14.4)
	local chair = CFrame.lookAt(at, V(G.x, at.Y, G.z))
	bark(m, chair * V(0, -1, 0), chair * V(0, 1.7, 0), 4.6, true)
	small(rod(m, "Seat", chair * V(0, 1.7, 0), chair * V(0, 1.78, 0), 4.1, C(168, 128, 92), wood))
	for i = -3, 3 do
		local a = i * 0.36
		bark(m, chair * V(math.sin(a) * 2, 1, math.cos(a) * 2), chair * V(math.sin(a) * 2.3, 6.4 - math.abs(i) * 0.8, math.cos(a) * 2.5), 0.86, false)
	end
	Rooms.cushion(m, chair * CFrame.new(0, 1.98, -0.1), V(2.2, 0.5, 2.2), C(152, 74, 48))
	Build.seat(m, "Sit", chair * CFrame.new(0, 2.2, -0.2), V(2, 0.2, 2))
	-- A fairy ring on the open side.
	for i = 0, 10 do
		local a = i / 11 * math.pi * 2
		mushrooms(m, G.x + 14.5 + math.cos(a) * 2.8, G.z + 9.5 + math.sin(a) * 2.8, 1, random:NextNumber(0.7, 1.2), i % 3 == 0, random)
	end
	for i = 1, 5 do
		local a = i / 5 * 6.28
		shaft(m, ground(G.x + math.cos(a) * 13, G.z + math.sin(a) * 13), 9, 0.17)
	end
	fireflies(m, ground(G.x, G.z) + V(0, 6, 0), V(48, 10, 48), 9)
end

function Woodland.build(parent: Instance)
	local m = group(parent, "Woodland")
	local random = Random.new(815)
	doorway(m, random)
	fallen(m, random)
	wayside(m, random)
	glade(m, random)
end

-- Also for the nooks.
Woodland.fireflies, Woodland.shaft = fireflies, shaft

return Woodland
