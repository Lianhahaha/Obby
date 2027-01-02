--!strict
-- Santa's clearing: grass, string lights, a tall tree and a still pool that shows it upside down.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local Workshop = require(script.Parent.Workshop)
local Nature = game:GetService("ServerStorage"):WaitForChild("Nature")

local Christmas = {}
local V = Vector3.new
local part, rod, ball, egg, ground, group = Build.part, Build.rod, Build.ball, Build.egg, Build.ground, Build.group

local RED, GREEN, CREAM = Color3.fromRGB(150, 24, 30), Color3.fromRGB(28, 82, 54), Color3.fromRGB(186, 176, 158)
local GOLD = Color3.fromRGB(214, 168, 84)
local WIRE = Color3.fromRGB(22, 34, 28)
-- Glowing colours start deep, because neon washes out.
local WARM = { Build.Flame }
local MANY = { Color3.fromRGB(255, 34, 30), Build.Flame, Color3.fromRGB(30, 200, 74), Color3.fromRGB(40, 96, 255), Color3.fromRGB(255, 52, 128) }
local BAUBLES = { Color3.fromRGB(176, 22, 30), GOLD, Color3.fromRGB(112, 120, 136), Color3.fromRGB(24, 92, 150), Color3.fromRGB(20, 110, 66) }

local bulbs = 0
local function bulb(parent: Instance, at: Vector3, width: number, colors: { Color3 }): Part
	bulbs += 1
	local b = ball(parent, "Bulb", at, width, colors[bulbs % #colors + 1], Enum.Material.Neon)
	b.CanCollide, b.CanTouch, b.CanQuery, b.CastShadow = false, false, false, false
	b:SetAttribute("Beat", bulbs % 7)
	CollectionService:AddTag(b, "Twinkle")
	return b
end

-- A polished ball with a cap. Its shine is the sky and the lamps round it.
local function bauble(parent: Instance, at: Vector3, width: number, color: Color3)
	local b = ball(parent, "Bauble", at, width, color, Enum.Material.SmoothPlastic)
	b.Reflectance = 0.32
	b.CanCollide, b.CanTouch = false, false
	local cap = rod(parent, "Cap", at + V(0, width * 0.46, 0), at + V(0, width * 0.62, 0), width * 0.26, GOLD, Enum.Material.Metal)
	cap.CanCollide = false
end

-- A wire that hangs between two points, with a bulb every so often.
local function hang(parent: Instance, a: Vector3, b: Vector3, sag: number, gap: number, width: number, colors: { Color3 })
	local function at(t: number): Vector3
		return a:Lerp(b, t) - V(0, 4 * sag * t * (1 - t), 0)
	end
	local pieces = math.max(4, math.ceil((b - a).Magnitude / 4))
	for i = 1, pieces do
		local w = rod(parent, "Wire", at((i - 1) / pieces), at(i / pieces), 0.07, WIRE, Enum.Material.SmoothPlastic)
		w.CanCollide, w.CastShadow = false, false
	end
	local count = math.floor((b - a).Magnitude / gap)
	for i = 1, count do
		local p = at((i - 0.5) / count)
		local cap = rod(parent, "Socket", p, p - V(0, 0.24, 0), 0.16, WIRE, Enum.Material.SmoothPlastic)
		cap.CanCollide, cap.CastShadow = false, false
		bulb(parent, p - V(0, 0.24 + width / 2, 0), width, colors)
	end
end

local function gift(parent: Instance, cf: CFrame, size: Vector3, paper: Color3, ribbon: Color3)
	local box = part(parent, "Gift", size, cf * CFrame.new(0, size.Y / 2, 0), paper, Enum.Material.SmoothPlastic)
	box.Reflectance = 0.06
	part(parent, "Lid", V(size.X * 1.06, size.Y * 0.16, size.Z * 1.06), cf * CFrame.new(0, size.Y * 0.93, 0), paper, Enum.Material.SmoothPlastic)
	for _, across in { V(size.X * 0.15, size.Y * 1.03, size.Z * 1.08), V(size.X * 1.08, size.Y * 1.03, size.Z * 0.15) } do
		part(parent, "Ribbon", across, cf * CFrame.new(0, size.Y * 0.515, 0), ribbon, Enum.Material.Fabric)
	end
	for _, side in { -1, 1 } do
		egg(parent, "Bow", V(size.X * 0.42, size.X * 0.2, size.X * 0.24), cf * CFrame.new(side * size.X * 0.2, size.Y * 1.1, 0) * CFrame.Angles(0, 0, math.rad(side * 24)), ribbon, Enum.Material.Fabric)
	end
end

-- Green twigs along a line, with bulbs and berries in them.
local function garland(parent: Instance, a: Vector3, b: Vector3, thick: number, random: Random, colors: { Color3 })
	local count = math.ceil((b - a).Magnitude / (thick * 0.42))
	for i = 0, count do
		local p = a:Lerp(b, i / count)
		local shade = Color3.fromRGB(22, 58, 38):Lerp(Color3.fromRGB(48, 96, 60), random:NextNumber())
		egg(parent, "Garland", V(thick * 0.5, thick * 0.34, thick * 1.5), CFrame.new(p) * CFrame.Angles(random:NextNumber(0, 6.3), random:NextNumber(0, 6.3), 0), shade, Enum.Material.Grass).CastShadow = false
		if i % 3 == 1 then
			bulb(parent, p + random:NextUnitVector() * thick * 0.55, 0.28, colors)
		elseif i % 5 == 0 then
			local berry = ball(parent, "Berry", p + random:NextUnitVector() * thick * 0.5, 0.3, RED, Enum.Material.SmoothPlastic)
			berry.Reflectance, berry.CanCollide = 0.15, false
		end
	end
end

-- cf looks along the wreath's face.
local function wreath(parent: Instance, cf: CFrame, radius: number, random: Random)
	for i = 1, 18 do
		local a = i / 18 * math.pi * 2
		local shade = Color3.fromRGB(22, 58, 38):Lerp(Color3.fromRGB(48, 96, 60), random:NextNumber())
		egg(parent, "Wreath", V(radius * 0.62, radius * 0.4, radius * 0.4), cf * CFrame.Angles(0, 0, a) * CFrame.new(0, radius, 0) * CFrame.Angles(random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.5)), shade, Enum.Material.Grass)
		if i % 3 == 0 then
			bulb(parent, (cf * CFrame.Angles(0, 0, a) * CFrame.new(0, radius, -radius * 0.24)).Position, 0.26, WARM)
		end
	end
	for _, side in { -1, 1 } do
		egg(parent, "Bow", V(radius * 0.75, radius * 0.42, radius * 0.22), cf * CFrame.new(side * radius * 0.36, -radius, -radius * 0.3) * CFrame.Angles(0, 0, math.rad(side * 18)), RED, Enum.Material.Fabric)
		part(parent, "Tail", V(radius * 0.2, radius * 0.85, 0.08), cf * CFrame.new(side * radius * 0.2, -radius * 1.45, -radius * 0.28) * CFrame.Angles(0, 0, math.rad(side * 14)), RED, Enum.Material.Fabric).CanCollide = false
	end
end

type Fir = { tall: number, reach: number, lights: number, turns: number, bulb: number, baubles: number }

local function fir(parent: Instance, base: Vector3, shape: Fir, random: Random): Model
	local m = group(parent, "Fir")
	local tall, reach = shape.tall, shape.reach
	rod(m, "Trunk", base - V(0, 1, 0), base + V(0, tall * 0.5, 0), reach * 0.13, Build.Bark, Enum.Material.Wood)
	rod(m, "Tip", base + V(0, tall * 0.5, 0), base + V(0, tall * 0.97, 0), reach * 0.035, Build.Bark, Enum.Material.Wood)
	local function size(s: number): (number, number)
		return tall * (0.1 + 0.84 * s), reach * (1 - s * 0.68 - s ^ 6 * 0.24) * math.min(1, 0.8 + s * 2) -- the outline of the boughs
	end
	-- Four tiers of boughs from a scanned conifer, each narrower and higher than the last and turned
	-- its own way, so the bare lower trunk of the scan never shows.
	local boughs = (Nature:FindFirstChild("RedwoodFull") :: Model):FindFirstChild("Leaves") :: MeshPart
	for _, tier in { { 0.05, 0.56, 1 }, { 0.2, 0.54, 0.84 }, { 0.38, 0.48, 0.63 }, { 0.57, 0.45, 0.42 } } do
		local wide = reach * 2.2 * tier[3]
		local leaves = boughs:Clone()
		leaves.Name = "Needles"
		leaves.Size = V(wide, tall * tier[2], wide * 0.97)
		leaves.CFrame = CFrame.new(base + V(0, tall * (tier[1] + tier[2] / 2), 0)) * CFrame.Angles(0, random:NextNumber(0, 6.3), 0)
		leaves.Anchored, leaves.CanCollide, leaves.CanTouch, leaves.CanQuery = true, false, false, false
		leaves.Parent = m
	end
	local function onCone(s: number, angle: number, push: number): Vector3
		local up, out = size(s)
		return base + V(math.cos(angle) * out * push, up - out * 0.3, math.sin(angle) * out * push)
	end
	local before: Vector3? = nil
	for i = 0, shape.lights do
		-- More of the string goes round the wide bottom.
		local s = 1 - math.sqrt(1 - i / shape.lights * 0.98)
		local p = onCone(s, s * shape.turns * math.pi * 2, 1)
		bulb(m, p + V(0, 0.15, 0), shape.bulb, MANY)
		if before and (p - before).Magnitude < reach then
			local w = rod(m, "Wire", before, p, 0.06, WIRE, Enum.Material.SmoothPlastic)
			w.CanCollide, w.CastShadow = false, false
		end
		before = p
	end
	for i = 1, shape.baubles do
		local s = 1 - math.sqrt(random:NextNumber(0.03, 0.96))
		bauble(m, onCone(s, i * 2.4, 0.97) - V(0, shape.bulb * 1.6, 0), shape.bulb * random:NextNumber(2, 3), BAUBLES[i % #BAUBLES + 1])
	end
	return m
end

local function star(parent: Instance, at: Vector3, size: number)
	local middle = ball(parent, "Star", at, size * 0.42, Build.Flame, Enum.Material.Neon)
	middle.CanCollide = false
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		local long = if i % 2 == 0 then size else size * 0.45
		local cf = CFrame.new(at) * CFrame.Angles(0, 0, a)
		local ray = egg(parent, "Ray", V(size * 0.3, long, size * 0.2), cf * CFrame.new(0, long * 0.42, 0), Color3.fromRGB(255, 170, 70), Enum.Material.Neon)
		ray.CastShadow = false
	end
	Build.glow(middle, 40, 0.6, Build.Warm)
end

-- The same thing upside down. Seen through dark glass it is a true reflection, which Roblox
-- cannot draw by itself (its shiny surfaces only show the sky).
local function reflect(from: Instance, into: Instance, level: number)
	local function flip(v: Vector3): Vector3
		return V(v.X, -v.Y, v.Z)
	end
	for _, item in from:GetDescendants() do
		-- Wires, caps and bows are too thin to see through dark water.
		if item:IsA("BasePart") and math.max(item.Size.X, item.Size.Y, item.Size.Z) > 0.4 and item.Name ~= "Wire" and item.Name ~= "Cap" and item.Name ~= "Bow" then
			local copy = item:Clone()
			copy:RemoveTag("Twinkle")
			local p = item.Position
			copy.CFrame = CFrame.fromMatrix(V(p.X, 2 * level - p.Y, p.Z), flip(item.CFrame.RightVector), flip(item.CFrame.UpVector))
			copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CastShadow = false, false, false, false
			copy.Parent = into
		end
	end
end

-- The tree stands in the pool, so its reflection hangs straight below it in a deep dark well.
local function pool(parent: Instance, tree: Instance)
	local at = ground(Land.Mirror.x, Land.Mirror.z)
	local r = Land.Mirror.r
	local m = group(parent, "Pool")
	local level = at.Y - 0.35
	workspace.Terrain:FillCylinder(CFrame.new(at.X, at.Y - 18, at.Z), 44, r + 1.6, Enum.Material.Air)
	local water = part(m, "Surface", V(0.2, r * 2 + 5, r * 2 + 5), CFrame.new(at.X, level - 0.1, at.Z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(26, 44, 78), Enum.Material.Glass)
	water.Shape = Enum.PartType.Cylinder
	water.Transparency, water.Reflectance = 0.58, 0.05
	water.CastShadow = false
	-- The well is lined with the colour of the evening sky.
	local night = Color3.fromRGB(14, 28, 60)
	for i = 1, 30 do
		local a = i / 30 * math.pi * 2
		local side = part(m, "Well", V(r * 0.23, 58, 0.4), CFrame.new(at.X, level - 29.6, at.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, r - 0.7), night, Enum.Material.Neon)
		side.CastShadow = false
	end
	part(m, "Well", V(r * 2 + 3, 0.4, r * 2 + 3), CFrame.new(at.X, level - 58.4, at.Z), night, Enum.Material.Neon).CastShadow = false
	reflect(tree, group(m, "Reflection"), level)

	local random = Random.new(31)
	local around = math.floor(r * 2.6)
	for i = 1, around do
		local a = i / around * math.pi * 2
		local far = r + random:NextNumber(0.3, 1.1)
		local x, z = at.X + math.cos(a) * far, at.Z + math.sin(a) * far
		Forest.rock(m, if i % 3 == 0 then "Stone" else "StoneFlat", V(x, at.Y + 0.1, z), random:NextNumber(1.1, 1.9), random)
		if i % 4 == 0 then
			Forest.put(m, if i % 8 == 0 then "Fern" else "Iris", CFrame.new(at.X + math.cos(a) * (far + 1.8), at.Y, at.Z + math.sin(a) * (far + 1.8)) * CFrame.Angles(0, i, 0), random:NextNumber(1.8, 2.6))
		end
	end
end

local function candle(parent: Instance, at: Vector3)
	local m = group(parent, "Lantern")
	part(m, "Base", V(1.1, 0.18, 1.1), CFrame.new(at + V(0, 0.12, 0)), Build.Iron, Enum.Material.Metal)
	part(m, "Top", V(1.2, 0.2, 1.2), CFrame.new(at + V(0, 1.95, 0)), Build.Iron, Enum.Material.Metal)
	ball(m, "Ring", at + V(0, 2.2, 0), 0.4, Build.Iron, Enum.Material.Metal)
	for _, x in { -0.46, 0.46 } do
		for _, z in { -0.46, 0.46 } do
			part(m, "Rib", V(0.1, 1.8, 0.1), CFrame.new(at + V(x, 1.05, z)), Build.Iron, Enum.Material.Metal)
		end
	end
	rod(m, "Candle", at + V(0, 0.2, 0), at + V(0, 1, 0), 0.42, CREAM, Enum.Material.SmoothPlastic)
	local flame = egg(m, "Wick", V(0.2, 0.46, 0.2), CFrame.new(at + V(0, 1.24, 0)), Build.Flame, Enum.Material.Neon)
	flame.CastShadow = false
	Build.glow(flame, 10, 0.4, Build.Warm)
end

-- The hook of a cane bends toward cf's look direction.
local function cane(parent: Instance, cf: CFrame, tall: number)
	local m = group(parent, "Cane")
	local points = {}
	local r = tall * 0.17
	for i = 0, 9 do
		table.insert(points, V(0, -0.8 + (tall - r + 0.8) * i / 9, 0))
	end
	for i = 1, 6 do
		local a = i / 6 * math.pi * 1.08
		table.insert(points, V(0, tall - r + math.sin(a) * r, -r + math.cos(a) * r))
	end
	for i = 1, #points - 1 do
		local color = if i % 2 == 0 then RED else CREAM
		local p = rod(m, "Stripe", cf * points[i], cf * points[i + 1], tall * 0.085, color, Enum.Material.SmoothPlastic)
		p.Reflectance = 0.07
		local joint = ball(m, "Stripe", cf * points[i + 1], tall * 0.085, color, Enum.Material.SmoothPlastic)
		joint.CanCollide = false
	end
	local bow = cf * CFrame.new(0, tall * 0.55, -tall * 0.05)
	for _, side in { -1, 1 } do
		egg(m, "Bow", V(tall * 0.14, tall * 0.08, tall * 0.06), bow * CFrame.new(side * tall * 0.07, 0, 0) * CFrame.Angles(0, 0, math.rad(side * 20)), GREEN, Enum.Material.Fabric)
	end
end

local function arch(parent: Instance, cf: CFrame, words: string, small: string)
	local m = group(parent, "Arch")
	local random = Random.new(14)
	for _, side in { -1, 1 } do
		rod(m, "Post", cf * V(side * 7, -1.5, 0), cf * V(side * 7, 12, 0), 0.9, Build.Bark, Enum.Material.Wood)
		-- A garland winds up each post.
		local last = cf * V(side * 7 + 0.7, 0.4, 0)
		for i = 1, 16 do
			local a = i / 16 * math.pi * 6
			local here = cf * V(side * 7 + math.cos(a) * 0.7, 0.4 + i * 0.72, math.sin(a) * 0.7)
			garland(m, last, here, 0.8, random, WARM)
			last = here
		end
		candle(m, cf * V(side * 9, 0, -1.4))
	end
	rod(m, "Beam", cf * V(-8.2, 12, 0), cf * V(8.2, 12, 0), 0.9, Build.Bark, Enum.Material.Wood)
	garland(m, cf * V(-8, 12.5, 0), cf * V(8, 12.5, 0), 1.5, random, MANY)
	hang(m, cf * V(-6.6, 11.4, -0.5), cf * V(6.6, 11.4, -0.5), 1.1, 1, 0.3, WARM)
	for _, face in { 0, 180 } do
		wreath(m, cf * CFrame.new(0, 13.2, 0) * CFrame.Angles(0, math.rad(face), 0) * CFrame.new(0, 0, -0.9), 1.5, random)
	end
	Build.sign(m, cf * CFrame.new(0, 9.3, 0), V(8.6, 2.5, 0.36), words, small)
	for _, side in { -3.6, 3.6 } do
		rod(m, "Chain", cf * V(side, 10.4, 0), cf * V(side, 11.8, 0), 0.12, Build.Iron, Enum.Material.Metal).CanCollide = false
	end
	local over = part(m, "Light", V(0.2, 0.2, 0.2), cf * CFrame.new(0, 11, -2), Build.Warm, Enum.Material.SmoothPlastic)
	over.Transparency, over.CanCollide = 1, false
	Build.glow(over, 20, 0.35, Build.Warm)
end

-- Four tall posts on each side of the sleigh, with lights zigzagging over it.
local function canopy(parent: Instance)
	local m = group(parent, "Canopy")
	local random = Random.new(77)
	local z = Land.Station.z
	local tops: { { Vector3 } } = { {}, {} }
	for row, side in { -15, 14 } do
		for i, x in { 104, 126, 148, 170 } do
			local at = ground(x, z + side)
			rod(m, "Post", at - V(0, 1.5, 0), at + V(0, 20.4, 0), 0.62, Build.Bark, Enum.Material.Wood)
			ball(m, "Knob", at + V(0, 20.6, 0), 1, GOLD, Enum.Material.Metal).Reflectance = 0.25
			for k = 1, 26 do
				local a = k * 0.8
				bulb(m, at + V(math.cos(a) * 0.4, 0.6 + k * 0.74, math.sin(a) * 0.4), 0.2, WARM)
			end
			local inward = CFrame.lookAt(at, at - V(0, 0, side))
			wreath(m, inward * CFrame.new(0, 12, -0.5), 1.25, random)
			-- A lantern on an arm, over people's heads.
			rod(m, "Arm", inward * V(0, 9.4, 0), inward * V(0, 9.4, -2), 0.2, Build.Iron, Enum.Material.Metal)
			local lamp = Build.lamp(m, inward * CFrame.new(0, 6.9, -2), 0.1, Build.Warm, 24, true)
			local shine = (lamp:FindFirstChild("Flame") :: Instance):FindFirstChildOfClass("PointLight") :: PointLight
			if i % 2 == (if row == 1 then 0 else 1) then
				shine.Brightness = 0.3
			else
				shine:Destroy() -- every second lantern only glows
			end
			tops[row][i] = at + V(0, 20, 0)
		end
	end
	for i = 1, 4 do
		hang(m, tops[1][i], tops[2][i], 1.9, 1.7, 0.42, WARM)
		if i < 4 then
			hang(m, tops[1][i], tops[2][i + 1], 2.1, 1.7, 0.42, WARM)
			hang(m, tops[1][i + 1], tops[2][i], 2.4, 1.7, 0.42, WARM)
			hang(m, tops[1][i], tops[1][i + 1], 2.6, 1.6, 0.4, MANY)
			hang(m, tops[2][i], tops[2][i + 1], 2.6, 1.6, 0.4, MANY)
			-- What so many bulbs would throw on the grass and on the sleigh.
			local spread = part(m, "Light", V(0.2, 0.2, 0.2), CFrame.new((tops[1][i] + tops[2][i + 1]) / 2 - V(0, 3, 0)), Build.Warm, Enum.Material.SmoothPlastic)
			spread.Transparency, spread.CanCollide = 1, false
			Build.glow(spread, 32, 0.2, Build.Warm) -- soft, or light clothes burn out to white
		end
	end
end

local function stall(parent: Instance, cf: CFrame)
	local m = group(parent, "Cocoa")
	local planks = Enum.Material.WoodPlanks
	local random = Random.new(8)
	for _, x in { -5.4, 5.4 } do
		rod(m, "Post", cf * V(x, -1, -2.4), cf * V(x, 9, -2.4), 0.5, Build.Bark, Enum.Material.Wood)
		rod(m, "Post", cf * V(x, -1, 3), cf * V(x, 10.6, 3), 0.5, Build.Bark, Enum.Material.Wood)
		part(m, "Side", V(0.3, 3.4, 5), cf * CFrame.new(x, 1.7, 0.3), Build.Wood, planks)
	end
	part(m, "Front", V(10.8, 3.4, 0.35), cf * CFrame.new(0, 1.7, -2.4), Build.Wood, planks)
	part(m, "Counter", V(11.8, 0.35, 2), cf * CFrame.new(0, 3.55, -2.7), Color3.fromRGB(126, 88, 58), planks).Reflectance = 0.05
	part(m, "Back", V(10.8, 10, 0.3), cf * CFrame.new(0, 5, 3), Build.Wood, planks)
	for shelf = 0, 1 do
		part(m, "Shelf", V(10, 0.25, 1.2), cf * CFrame.new(0, 5 + shelf * 2.1, 2.3), Build.Bark, planks)
		for i = -4, 4 do
			bauble(m, cf * V(i * 1.05, 5.55 + shelf * 2.1, 2.2), random:NextNumber(0.6, 0.85), BAUBLES[(i + shelf + 5) % #BAUBLES + 1])
		end
	end
	for i = 0, 9 do
		local x = -5.4 + i * 1.2
		local color = if i % 2 == 0 then RED else CREAM
		part(m, "Awning", V(1.2, 0.16, 7.6), cf * CFrame.new(x, 9.75, -0.5) * CFrame.Angles(math.rad(-13), 0, 0), color, Enum.Material.Fabric)
		local flap = egg(m, "Flap", V(1.2, 1.5, 0.14), cf * CFrame.new(x, 8.85, -4.2), color, Enum.Material.Fabric)
		flap.CastShadow = false
	end
	hang(m, cf * V(-5.8, 8.7, -4.4), cf * V(5.8, 8.7, -4.4), 0.5, 0.95, 0.3, MANY)
	garland(m, cf * V(-5.4, 3, -2.75), cf * V(5.4, 3, -2.75), 0.9, random, WARM)
	-- Mugs, still hot.
	for _, x in { -3.6, -2.3, 2.6, 3.8 } do
		local mug = rod(m, "Mug", cf * V(x, 3.7, -2.9), cf * V(x, 4.4, -2.9), 0.58, if x < 0 then RED else CREAM, Enum.Material.SmoothPlastic)
		mug.Reflectance = 0.1
		rod(m, "Cocoa", cf * V(x, 4.38, -2.9), cf * V(x, 4.42, -2.9), 0.48, Color3.fromRGB(70, 40, 26), Enum.Material.SmoothPlastic)
		local spot = Instance.new("Attachment")
		spot.Position = V(0.4, 0, 0)
		spot.Parent = mug
		local steam = Instance.new("ParticleEmitter")
		steam.Rate, steam.Lifetime = 5, NumberRange.new(1.2, 2)
		steam.Speed, steam.SpreadAngle = NumberRange.new(0.5, 0.9), Vector2.new(8, 8)
		steam.EmissionDirection = Enum.NormalId.Right
		steam.Size = NumberSequence.new(0.2, 0.9)
		steam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.82), NumberSequenceKeypoint.new(1, 1) })
		steam.Color = ColorSequence.new(Color3.fromRGB(255, 232, 206))
		steam.Parent = spot
	end
	-- A copper kettle: body, neck, lid, spout and handle.
	local copper = Color3.fromRGB(128, 72, 44)
	for _, piece in {
		rod(m, "Kettle", cf * V(0.3, 3.75, -2.4), cf * V(0.3, 5, -2.4), 1.5, copper, Enum.Material.Metal),
		rod(m, "Kettle", cf * V(0.3, 5, -2.4), cf * V(0.3, 5.35, -2.4), 1.1, copper, Enum.Material.Metal),
		rod(m, "Kettle", cf * V(0.9, 4.3, -2.4), cf * V(1.7, 5.1, -2.4), 0.26, copper, Enum.Material.Metal),
		ball(m, "Kettle", cf * V(0.3, 5.5, -2.4), 0.34, GOLD, Enum.Material.Metal),
	} do
		piece.Reflectance = 0.25
	end
	for i = 1, 6 do
		local a, b = (i - 1) / 6 * math.pi, i / 6 * math.pi
		rod(m, "Handle", cf * V(0.3 + math.cos(a) * 0.72, 5 + math.sin(a) * 1.25, -2.4), cf * V(0.3 + math.cos(b) * 0.72, 5 + math.sin(b) * 1.25, -2.4), 0.13, Build.Iron, Enum.Material.Metal)
	end
	Build.lamp(m, cf * CFrame.new(0, 6.6, -0.6), 0.1, Build.Warm, 30, true)
	Build.sign(m, cf * CFrame.new(0, 11.6, -3) * CFrame.Angles(math.rad(-6), 0, 0), V(6.4, 2, 0.3), "Hot cocoa", "Sit down, warm up")
	for _, x in { -4.2, 0, 4.2 } do
		rod(m, "Stool", cf * V(x, -0.4, -6.4), cf * V(x, 1.7, -6.4), 1.9, Build.Wood, Enum.Material.Wood)
		Build.seat(m, "Sit", cf * CFrame.new(x, 1.85, -6.4) * CFrame.Angles(0, math.pi, 0), V(1.8, 0.2, 1.8))
	end
end

function Christmas.build(parent: Instance)
	local m = group(parent, "Station")
	local random = Random.new(9)
	canopy(m)

	-- The big tree, its presents, and what the pool shows of them.
	local tree = group(m, "GrandTree")
	local base = ground(Land.GrandTree.x, Land.GrandTree.z)
	local shape: Fir = { tall = 46, reach = 13, lights = 250, turns = 12, bulb = 0.52, baubles = 80 }
	rod(tree, "Trunk", base - V(0, 1, 0), base + V(0, 5, 0), 1.9, Build.Bark, Enum.Material.Wood)
	fir(tree, base + V(0, 3.6, 0), shape, random)
	-- A round island of turf under it.
	local island = part(tree, "Island", V(1, 21, 21), CFrame.new(base - V(0, 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(52, 74, 52), Enum.Material.LeafyGrass)
	island.Shape = Enum.PartType.Cylinder
	star(tree, base + V(0, 49, 0), 4.4)
	for i = 1, 5 do
		-- Light from inside the boughs, the way real strings light a tree.
		local a = i / 5 * math.pi * 2
		local glowAt = part(tree, "Light", V(0.2, 0.2, 0.2), CFrame.new(base + V(math.cos(a) * (13 - i * 1.5), 8 + i * 5.2, math.sin(a) * (13 - i * 1.5))), Build.Warm, Enum.Material.SmoothPlastic)
		glowAt.Transparency, glowAt.CanCollide = 1, false
		Build.glow(glowAt, 26, 0.45, Build.Warm)
	end
	local papers = { { RED, GOLD }, { GREEN, CREAM }, { Color3.fromRGB(132, 122, 106), RED }, { Color3.fromRGB(30, 62, 112), GOLD }, { GOLD, GREEN } }
	for i = 1, 20 do
		local a = i / 20 * math.pi * 2 + random:NextNumber(-0.1, 0.1)
		local far = random:NextNumber(4.5, 9)
		local pair = papers[i % #papers + 1]
		local x, z = base.X + math.cos(a) * far, base.Z + math.sin(a) * far
		gift(tree, CFrame.new(x, base.Y + 0.05, z) * CFrame.Angles(0, random:NextNumber(0, 6), 0), V(random:NextNumber(1.6, 2.6), random:NextNumber(1.3, 2.4), random:NextNumber(1.6, 2.6)), pair[1], pair[2])
	end
	pool(m, tree)
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2 + 0.2
		candle(m, ground(Land.Mirror.x + math.cos(a) * (Land.Mirror.r + 3.6), Land.Mirror.z + math.sin(a) * (Land.Mirror.r + 3.6)))
	end

	for i, spot in Land.Firs do
		local tall = random:NextNumber(18, 27)
		local at = ground(spot[1], spot[2])
		local small = fir(m, at, { tall = tall, reach = tall * 0.29, lights = 46, turns = 6, bulb = 0.42, baubles = 9 }, random)
		if i % 2 == 0 then
			Build.glow(small:FindFirstChild("Trunk") :: Instance, 30, 0.5, Build.Warm)
		end
	end

	-- The way in from the field.
	local from, to = Land.Paths[2][2], Land.Paths[2][3]
	local a, b = V(from[1], 0, from[2]), V(to[1], 0, to[2])
	local along = (b - a).Unit
	local across = V(-along.Z, 0, along.X)
	local gate = b - along * 7
	local at = ground(gate.X, gate.Z)
	arch(m, CFrame.lookAt(at, at - along), "Santa's sleigh", if Config.SleighOpen then "Hop in. It stops where it wants to." else "Rides coming soon")
	for i = 1, 4 do
		for _, side in { -1, 1 } do
			local p = b - along * (8 + i * 8) + across * side * 5.4
			local foot = ground(p.X, p.Z)
			cane(m, CFrame.lookAt(foot, foot - across * side), 6.2)
		end
	end
	for i, spot in { { 131, 103 }, { 133.5, 101.5 }, { 108, 106 } } do
		gift(m, CFrame.new(ground(spot[1], spot[2])) * CFrame.Angles(0, i, 0), V(2.6, 2.2, 2.4), papers[i][1], papers[i][2])
	end
	local place = ground(160, 99)
	stall(m, CFrame.lookAt(place, place + V(-3, 0, 12)))
	Workshop.build(m, { hang = hang, garland = garland, gift = gift, wreath = wreath, warm = WARM, many = MANY })
end

return Christmas
