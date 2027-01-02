--!strict
-- Builds the whole place from Land and Courses. Runs once, when the server starts or from the dev plugin.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Courses = require(Shared.Courses)
local Land = require(Shared.Land)
local TreePlan = require(Shared.TreePlan)

local Build = require(script.Parent.Build)
local Trees = require(script.Parent.Trees)
local WorldTree = require(script.Parent.WorldTree)
local Christmas = require(script.Parent.Christmas)
local Elder = require(script.Parent.Elder)
local Forest = require(script.Parent.Forest)
local Woodland = require(script.Parent.Woodland)
local Nooks = require(script.Parent.Nooks)
local Portals = require(script.Parent.Portals)
local Garden = require(script.Parent.Garden)
local Near = require(script.Parent.Near)
local Paving = require(script.Parent.Paving)
local Playground = require(script.Parent.Playground)
local Grove = require(script.Parent.Grove)
local part, rod, ground, group = Build.part, Build.rod, Build.ground, Build.group

local World = {}

local GOLD, BLUE = Build.Gold, Build.Blue
local WOOD, BARK, IRON, STONE = Build.Wood, Build.Bark, Build.Iron, Build.Stone

local function nook(x: number, z: number): boolean
	for _, n in Land.Nooks do
		if (x - n.x) ^ 2 + (z - n.z) ^ 2 < n.bare ^ 2 then
			return true
		end
	end
	return false
end

local function terrain()
	local t = workspace.Terrain
	t:Clear()
	t:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(106, 131, 48)) -- a soft meadow green that the low sun warms (GrassLength is in default.project.json)
	t:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(92, 112, 46))
	t:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(84, 72, 62))
	t:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(104, 82, 64))
	t:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(62, 56, 48))
	t:SetMaterialColor(Enum.Material.Rock, Color3.fromRGB(104, 95, 86))

	local cells = 40 -- a chunk is 160 studs across
	local bottom = -20
	local RISE = 2 -- Roblox draws the surface half a cell above the filled part (measured)
	for cx = -Config.HalfSize, Config.HalfSize - 1, cells * 4 do
		for cz = -Config.HalfSize, Config.HalfSize - 1, cells * 4 do
			local heights: { number } = {}
			local top = Config.WaterLevel
			for i = 1, cells do
				for k = 1, cells do
					local h = Land.height(cx + i * 4 - 2, cz + k * 4 - 2)
					heights[(i - 1) * cells + k] = h
					top = math.max(top, h)
				end
			end
			local layers = math.ceil((top + 4 - bottom) / 4)
			local materials: { { { Enum.Material } } } = {}
			local fill: { { { number } } } = {}
			for i = 1, cells do
				materials[i], fill[i] = {}, {}
				for j = 1, layers do
					materials[i][j], fill[i][j] = {}, {}
				end
				for k = 1, cells do
					local x, z = cx + i * 4 - 2, cz + k * 4 - 2
					local h = heights[(i - 1) * cells + k]
					local skin = Enum.Material.Grass
					-- Room under the still pool for the upside-down tree (Christmas.luau).
					local well = math.sqrt((x - Land.Mirror.x) ^ 2 + (z - Land.Mirror.z) ^ 2) < Land.Mirror.r + 12
					if h < Config.WaterLevel + 3.4 then
						skin = Enum.Material.Mud
					elseif math.sqrt((x - Land.Fire.x) ^ 2 + (z - Land.Fire.z) ^ 2) < 15 + math.noise(x / 9, z / 9, 2) * 4 then
						skin = Enum.Material.Ground -- people sit here, so the grass is worn away
					elseif (x - Land.Glade.x) ^ 2 + (z - Land.Glade.z) ^ 2 < (10.5 + math.noise(x / 7, z / 7, 6) * 3) ^ 2 or (x - Land.SantaFire.x) ^ 2 + (z - Land.SantaFire.z) ^ 2 < (9.5 + math.noise(x / 7, z / 7, 6) * 3) ^ 2 then
						skin = Enum.Material.Ground
					elseif (x - Land.Play.x) ^ 2 + (z - Land.Play.z) ^ 2 < 36.5 ^ 2 then
						skin = Enum.Material.Sand -- bark chips: soft to fall on
					elseif nook(x, z) or Land.play(x, z) < 1 then
						skin = Enum.Material.LeafyGrass -- short, so blankets and tents lie on top of it
					elseif (x - Land.Rotunda.x) ^ 2 + (z - Land.Rotunda.z) ^ 2 < 12.5 ^ 2 then
						skin = Enum.Material.Ground
					elseif Land.pathDistance(x, z) < 5.4 or (x - Land.Spawn.x) ^ 2 + (z - Land.Spawn.z) ^ 2 < 12 ^ 2 or Land.trail(x, z) < 3.4 then
						skin = Enum.Material.Ground
					elseif (x - Land.Station.x) ^ 2 + (z - Land.Station.z) ^ 2 < (68 + math.noise(x / 11, z / 11, 4) * 8) ^ 2 or (x - Land.Workshop.x) ^ 2 + (z - Land.Workshop.z) ^ 2 < 24 ^ 2 then
						skin = Enum.Material.LeafyGrass -- short grass: the long kind would grow through the platform and the floors
					end
					local level, bank = Land.water(x, z)
					if bank < 1.5 then
						skin = Enum.Material.Mud
					elseif Land.steep(x, z) > 1.25 then
						skin = Enum.Material.Rock
					end
					if bank > 2 then
						level = Config.WaterLevel
					end
					for j = 1, layers do
						local y = bottom + (j - 1) * 4
						local solid = math.clamp((h - RISE - y) / 4, 0, 1)
						local wet = math.clamp((level - RISE - y) / 4, 0, 1)
						if solid <= 0 and wet > 0 then
							materials[i][j][k], fill[i][j][k] = Enum.Material.Water, wet
						elseif solid > 0 then
							-- Grass is only a skin: where a cliff cuts into the hill, the inside is stone.
							local inside = (skin == Enum.Material.Grass or skin == Enum.Material.LeafyGrass) and h - RISE - y > 7 and (x - Land.Falls.x) ^ 2 + (z - Land.Falls.z) ^ 2 < 105 ^ 2
							materials[i][j][k], fill[i][j][k] = if inside then Enum.Material.Rock else skin, solid
						else
							materials[i][j][k], fill[i][j][k] = Enum.Material.Air, 0
						end
						if well and y < h - 9 then
							materials[i][j][k], fill[i][j][k] = Enum.Material.Air, 0
						end
					end
				end
			end
			local region = Region3.new(Vector3.new(cx, bottom, cz), Vector3.new(cx + cells * 4, bottom + layers * 4, cz + cells * 4))
			t:WriteVoxels(region, 4, materials, fill)
		end
		task.wait()
	end
end

local function swing(parent: Instance, cf: CFrame)
	local m = group(parent, "Swing")
	local function at(x: number, y: number, z: number): Vector3
		return (cf * CFrame.new(x, y, z)).Position
	end
	for _, side in { -8, 8 } do
		rod(m, "Frame", at(side, -1.5, -3.4), at(side, 13, 0), 0.6, IRON, Enum.Material.Metal)
		rod(m, "Frame", at(side, -1.5, 3.4), at(side, 13, 0), 0.6, IRON, Enum.Material.Metal)
	end
	local beam = rod(m, "Bar", at(-8.4, 13, 0), at(8.4, 13, 0), 0.6, IRON, Enum.Material.Metal)
	for _, x in { -3.6, 3.6 } do
		local s = Instance.new("Seat")
		s.Name = "SwingSeat"
		s.Size = Vector3.new(2.6, 0.3, 1.5)
		s.Color = WOOD
		s.Material = Enum.Material.Wood
		s.CFrame = cf * CFrame.new(x, 2.6, 0)
		s.Parent = m
		CollectionService:AddTag(s, "Swing")
		for _, side in { -1.1, 1.1 } do
			local low, high = Instance.new("Attachment"), Instance.new("Attachment")
			low.Position = Vector3.new(side, 0.15, 0)
			low.Parent = s
			high.Parent = beam
			high.WorldPosition = at(x + side, 12.8, 0)
			local rope = Instance.new("RodConstraint")
			rope.Attachment0, rope.Attachment1 = high, low
			rope.Length = (high.WorldPosition - low.WorldPosition).Magnitude
			rope.Visible = true
			rope.Thickness = 0.12
			rope.Color = BrickColor.new("Black")
			rope.Parent = s
		end
	end
end

local function poles(parent: Instance)
	local m = group(parent, "Poles")
	local last: { Attachment }? = nil
	for i = 0, 4 do -- they end before the big hill
		local base = ground(420 - i * 82, -150 + math.sin(i * 0.7) * 10)
		local top = base + Vector3.new(0, 27, 0)
		rod(m, "Pole", base - Vector3.new(0, 2, 0), top, 1, Color3.fromRGB(150, 138, 130), Enum.Material.Wood).MaterialVariant = "RedBark"
		local arm = part(m, "Arm", Vector3.new(0.5, 0.5, 8), CFrame.new(top - Vector3.new(0, 2, 0)), BARK, Enum.Material.Wood)
		local here = {}
		for _, side in { -3.6, 0, 3.6 } do
			local a = Instance.new("Attachment")
			a.Position = Vector3.new(0, 0.5, side)
			a.Orientation = Vector3.new(0, 0, -90) -- X points down, so the wire sags
			a.Parent = arm
			table.insert(here, a)
		end
		if last then
			for j, a in here do
				local wire = Instance.new("Beam")
				wire.Attachment0, wire.Attachment1 = last[j], a
				wire.CurveSize0, wire.CurveSize1 = 6, -6
				wire.Width0, wire.Width1 = 0.14, 0.14
				wire.FaceCamera = true
				wire.Segments = 14
				wire.Color = ColorSequence.new(Color3.fromRGB(30, 26, 24))
				wire.Transparency = NumberSequence.new(0)
				wire.LightInfluence = 1
				wire.Parent = arm
			end
		end
		last = here
	end
end

local function lantern(parent: Instance, cf: CFrame, id: number)
	local m = group(parent, "Lantern")
	m:SetAttribute("Id", id)
	part(m, "Post", Vector3.new(0.35, 5, 0.35), cf * CFrame.new(0, 2.5, 0), IRON, Enum.Material.Metal)
	part(m, "Base", Vector3.new(1.3, 0.2, 1.3), cf * CFrame.new(0, 5.1, 0), IRON, Enum.Material.Metal)
	part(m, "Cap", Vector3.new(1.5, 0.25, 1.5), cf * CFrame.new(0, 6.8, 0), IRON, Enum.Material.Metal)
	for _, x in { -0.5, 0.5 } do
		for _, z in { -0.5, 0.5 } do
			part(m, "Rib", Vector3.new(0.1, 1.6, 0.1), cf * CFrame.new(x, 5.95, z), IRON, Enum.Material.Metal)
		end
	end
	local flame = part(m, "Flame", Vector3.new(0.75, 1.1, 0.75), cf * CFrame.new(0, 5.8, 0), Color3.fromRGB(90, 74, 60), Enum.Material.Glass)
	flame.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Range = 26
	light.Brightness = 2.4
	light.Enabled = false
	light.Parent = flame
	m.PrimaryPart = flame
	CollectionService:AddTag(m, "Lantern")
end

local function course(parent: Instance, data: Courses.Course, courseIndex: number)
	local folder = Instance.new("Folder")
	folder.Name = data.name
	folder.Parent = parent
	for i, s in data.steps do
		local cf = CFrame.new(s.x, s.y, s.z) * CFrame.Angles(0, -math.rad(s.heading), 0)
		local floor = Land.height(s.x, s.z)
		local m = group(folder, string.format("%02d %s", i, s.kind))
		m:SetAttribute("Course", courseIndex)
		m:SetAttribute("Step", i)

		if s.kind == "stone" then
			part(m, "Top", Vector3.new(s.sx, 1.2, s.sz), cf * CFrame.new(0, -0.6, 0), STONE, Enum.Material.Slate)
			local tall = s.y - 1.2 - floor + 3
			part(m, "Pillar", Vector3.new(s.sx * 0.72, tall, s.sz * 0.72), cf * CFrame.new(0, -1.2 - tall / 2, 0), STONE:Lerp(Color3.new(), 0.15), Enum.Material.Rock)
		elseif s.kind == "beam" then
			part(m, "Plank", Vector3.new(s.sx, 0.6, s.sz), cf * CFrame.new(0, -0.3, 0), WOOD, Enum.Material.WoodPlanks)
			for _, along in { -s.sx * 0.38, s.sx * 0.38 } do
				local top = cf * CFrame.new(along, -0.6, 0)
				rod(m, "Post", ground(top.X, top.Z) - Vector3.new(0, 2, 0), top.Position, 0.9, BARK, Enum.Material.Wood)
			end
		elseif s.kind == "sun" or s.kind == "dusk" then
			local color = if s.kind == "sun" then GOLD else BLUE
			local slab = part(m, "Slab", Vector3.new(s.sx, 0.9, s.sz), cf * CFrame.new(0, -0.45, 0), STONE:Lerp(color, 0.4), Enum.Material.Slate)
			local glow = part(m, "Glow", Vector3.new(s.sx + 0.3, 0.22, s.sz + 0.3), cf * CFrame.new(0, -0.5, 0), color, Enum.Material.Neon)
			glow.CanCollide = false
			glow.CastShadow = false
			m.PrimaryPart = slab
			m:SetAttribute("Kind", s.kind)
			CollectionService:AddTag(m, "LightStone")
		else
			part(m, "Deck", Vector3.new(s.sx, 0.8, s.sz), cf * CFrame.new(0, -0.4, 0), WOOD, Enum.Material.WoodPlanks)
			for _, a in { -1, 1 } do
				for _, b in { -1, 1 } do
					local top = cf * CFrame.new(a * (s.sx / 2 - 0.8), -0.6, b * (s.sz / 2 - 0.8))
					rod(m, "Post", ground(top.X, top.Z) - Vector3.new(0, 2, 0), top.Position, 1.1, BARK, Enum.Material.Wood)
				end
			end
			lantern(m, cf * CFrame.new(-4.5, 0, s.sz / 2 - 1.6), s.lantern :: number)
		end
	end
end

-- Logs round a fire, close enough to hear each other.
local function campfire(parent: Instance)
	local m = group(parent, "Campfire")
	local middle = ground(Land.Fire.x, Land.Fire.z)
	local random = Random.new(6)
	for i = 1, 13 do
		local a = i / 13 * math.pi * 2
		Forest.rock(m, if i % 2 == 0 then "StoneFlat" else "Stone", ground(middle.X + math.cos(a) * 3, middle.Z + math.sin(a) * 3), random:NextNumber(1, 1.4), random)
	end
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		rod(m, "Wood", middle + out * 1.7 + Vector3.new(0, 0.2, 0), middle + out * 0.2 + Vector3.new(0, 2.3, 0), 0.5, BARK, Enum.Material.Wood)
	end
	local ember = part(m, "Ember", Vector3.new(1.6, 0.5, 1.6), CFrame.new(middle + Vector3.new(0, 0.4, 0)), Color3.fromRGB(255, 120, 50), Enum.Material.Neon)
	ember.CanCollide = false
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat = 11, 14
	fire.Color, fire.SecondaryColor = Color3.fromRGB(255, 164, 82), Color3.fromRGB(214, 70, 34)
	fire.Parent = ember
	-- Sparks go up with the heat and drift off with the wind.
	local sparks = Instance.new("ParticleEmitter")
	sparks.Rate, sparks.Lifetime = 16, NumberRange.new(1.4, 3.4)
	sparks.Speed, sparks.SpreadAngle = NumberRange.new(5, 11), Vector2.new(16, 16)
	sparks.Acceleration, sparks.Drag = Vector3.new(-2.4, 1.5, 1.3), 0.7
	sparks.Size = NumberSequence.new(0.13, 0.03)
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 190, 96), Color3.fromRGB(255, 84, 30))
	sparks.LightEmission, sparks.LightInfluence, sparks.Brightness = 1, 0, 3
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Parent = ember
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Rate, smoke.Lifetime = 5, NumberRange.new(4, 7)
	smoke.Speed, smoke.SpreadAngle = NumberRange.new(4, 6), Vector2.new(8, 8)
	smoke.Acceleration = Vector3.new(-1.2, 0.3, 0.7)
	smoke.RotSpeed, smoke.Rotation = NumberRange.new(-20, 20), NumberRange.new(0, 360)
	smoke.Size = NumberSequence.new(1.4, 7)
	smoke.Color = ColorSequence.new(Color3.fromRGB(150, 128, 122))
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.82), NumberSequenceKeypoint.new(1, 1) })
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = ember
	local light = Build.glow(ember, 44, 1.6, Color3.fromRGB(255, 158, 84))
	light.Shadows = true
	light.Name = "FireLight"
	CollectionService:AddTag(light, "FireLight")
	for i = 1, 6 do
		local a = (i - 0.5) / 6 * math.pi * 2
		local at = ground(middle.X + math.cos(a) * 9, middle.Z + math.sin(a) * 9)
		local cf = CFrame.lookAt(at, Vector3.new(middle.X, at.Y, middle.Z))
		local log = rod(m, "Log", cf * Vector3.new(-2.9, 0.9, 0), cf * Vector3.new(2.9, 0.9, 0), 1.7, Color3.fromRGB(200, 184, 172), Enum.Material.Wood)
		log.MaterialVariant = "RedBark"
		for _, x in { -1.4, 1.4 } do
			Build.seat(m, "Sit", cf * CFrame.new(x, 1.85, 0), Vector3.new(2, 0.2, 1.6))
		end
	end
end

-- Lamps along the paths, so warm light always leads to people.
local function pathLamps(parent: Instance)
	for _, path in Land.Paths do
		local side = 1
		for i = 1, #path - 1 do
			local a, b = Vector3.new(path[i][1], 0, path[i][2]), Vector3.new(path[i + 1][1], 0, path[i + 1][2])
			local along = (b - a).Unit
			local across = Vector3.new(-along.Z, 0, along.X)
			local steps = math.max(1, math.floor((b - a).Magnitude / 32))
			for j = 1, steps do
				local p = a:Lerp(b, (j - 0.4) / steps) + across * side * 7
				side = -side
				local _, bank = Land.water(p.X, p.Z)
				if bank < 2 or Land.play(p.X, p.Z) < 14 then -- the playground has its own
					continue
				end
				local dim = Land.wood(p.X, p.Z) > 0
				if dim and path ~= Land.Paths[#Land.Paths] then
					continue -- the nooks have their own lanterns
				end
				local lamp = Build.lamp(parent, CFrame.new(ground(p.X, p.Z)), 7.5, Build.Warm, if dim then 58 else 34)
				if dim then
					((lamp:FindFirstChild("Flame") :: Instance):FindFirstChildOfClass("PointLight") :: PointLight).Brightness = 0.09
				end
			end
		end
	end
end

local function sign(parent: Instance, at: Vector3, toward: Vector3, words: string, small: string)
	local cf = CFrame.lookAt(at, Vector3.new(toward.X, at.Y, toward.Z))
	local m = group(parent, "Sign")
	for _, x in { -2.9, 2.9 } do
		rod(m, "Post", cf * Vector3.new(x, -1.5, 0), cf * Vector3.new(x, 6.4, 0), 0.5, BARK, Enum.Material.Wood)
	end
	Build.sign(m, cf * CFrame.new(0, 4.8, 0), Vector3.new(7.4, 3, 0.4), words, small)
end

-- Warm air carries you up: one column to the top of the crown, one to the market square.
local function draught(parent: Instance, x: number, z: number, rise: number)
	local low = Land.height(x, z)
	local top = low + rise
	local column = part(parent, "Updraft", Vector3.new(top + 6 - low, Config.LiftRadius * 2, Config.LiftRadius * 2),
		CFrame.new(x, (low + top + 6) / 2, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	column.Shape = Enum.PartType.Cylinder
	column.Transparency = 1
	column.CanCollide, column.CanQuery, column.CastShadow = false, false, false
	column:SetAttribute("Top", top)
	column:SetAttribute("Bottom", low + 3.4)
	CollectionService:AddTag(column, "Updraft")
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		local at = ground(x + math.cos(a) * 7.5, z + math.sin(a) * 7.5)
		Build.egg(parent, "Stone", Vector3.new(2, 1.2, 1.6), CFrame.new(at + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, a * 2, 0), Color3.fromRGB(150, 196, 206), Enum.Material.Slate)
	end
	local mouth = part(parent, "Mouth", Vector3.new(9, 0.2, 9), CFrame.new(x, low + 0.6, z), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	mouth.Transparency = 1
	mouth.CanCollide, mouth.CanQuery = false, false
	local dust = Instance.new("ParticleEmitter")
	dust.Rate = 40
	dust.Speed = NumberRange.new(22, 30)
	dust.Lifetime = NumberRange.new(rise / 26)
	dust.SpreadAngle = Vector2.new(3, 3)
	dust.Size = NumberSequence.new(0.4, 0.1)
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.2), NumberSequenceKeypoint.new(1, 1) })
	dust.Color = ColorSequence.new(Color3.fromRGB(150, 232, 240))
	dust.LightEmission = 0.8
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Parent = mouth
end

-- One forest, airy enough that the sky comes in between the crowns. The rest of the land has no trees.
local function woods(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Woods"
	folder.Parent = parent
	local random = Random.new(64)
	-- Every kind keeps its own distance, so slim trees slip in between the wide ones and the crowns grow into each other.
	local CELL, CLOSE = 27, 0.76
	local W = Land.Wood
	local cells: { [string]: { { at: Vector3, room: number } } } = {} -- so a new tree only looks at its neighbours
	local grown = 0
	local function free(x: number, z: number, room: number): boolean
		local i, k = x // CELL, z // CELL
		for a = i - 1, i + 1 do
			for b = k - 1, k + 1 do
				for _, other in cells[a .. " " .. b] or {} do
					if (other.at - Vector3.new(x, 0, z)).Magnitude < (room + other.room) * CLOSE then
						return false
					end
				end
			end
		end
		return true
	end
	-- Not at the foot of a slope, where the ground would rise into the leaves.
	local function level(x: number, z: number): boolean
		local h = Land.height(x, z)
		for k = 1, 8 do
			local a = k * math.pi / 4
			if Land.height(x + math.cos(a) * 24, z + math.sin(a) * 24) > h + 5 then
				return false
			end
		end
		return true
	end
	-- Three in blossom, where the path opens and by the water.
	for _, spot in Land.Blossom do
		Forest.any(folder, ground(spot[1], spot[2]), random, false, Elder.Blossom)
		local key = (spot[1] // CELL) .. " " .. (spot[2] // CELL)
		cells[key] = cells[key] or {}
		table.insert(cells[key], { at = Vector3.new(spot[1], 0, spot[2]), room = Elder.room(Elder.Blossom) })
	end
	for _ = 1, 9000 do
		if grown >= 104 then
			break
		end
		local x, z = W.x + random:NextNumber(-1.2, 1.2) * W.rx, W.z + random:NextNumber(-1.2, 1.2) * W.rz
		local kind = Elder.pick(random)
		if x * x + z * z < (Config.PlayRadius - 14) ^ 2 and Land.wood(x, z) > 0 and Land.clear(x, z) > 0 and free(x, z, Elder.room(kind)) and level(x, z) then
			grown += 1
			local key = (x // CELL) .. " " .. (z // CELL)
			cells[key] = cells[key] or {}
			table.insert(cells[key], { at = Vector3.new(x, 0, z), room = Elder.room(kind) })
			Forest.any(folder, ground(x, z), random, false, kind)
			if grown % 60 == 0 then
				task.wait()
			end
			-- Low green and flowers between the stems, nothing above the waist of a tall avatar.
			local bx, bz = x + random:NextNumber(-7, 7), z + random:NextNumber(-7, 7)
			if random:NextNumber() < 0.5 and Land.clear(bx, bz) > 0 then
				Forest.bush(folder, ground(bx, bz), random:NextNumber(0.5, 0.85), random)
			end
			if random:NextNumber() < 0.3 and Land.clear(bx, bz) > -6 then
				Forest.flowers(folder, bx, bz, random, ground)
			end
		end
	end
	folder:SetAttribute("Trees", grown)
end

-- Boulders, dead wood and flowers. Few in the open, more under the trees.
local function litter(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Litter"
	folder.Parent = parent
	local random = Random.new(11)
	local function spot(inWoods: boolean, room: number): Vector3?
		for _ = 1, 40 do
			local x, z = random:NextNumber(-560, 560), random:NextNumber(-560, 560)
			if x * x + z * z < 560 ^ 2 and (Land.wood(x, z) > 0) == inWoods and Land.clear(x, z) > room and Land.height(x, z) > 3 then
				return ground(x, z)
			end
		end
		return nil
	end
	for i = 1, 48 do
		local at = spot(i > 26, 6)
		if at then
			local name = ({ "BoulderMoss", "BoulderWide", "Boulder" })[random:NextInteger(1, 3)]
			Forest.rock(folder, name, at, random:NextNumber(2.5, 6) * (if name == "Boulder" then 1.4 else 1), random)
			for _ = 1, random:NextInteger(1, 4) do
				Forest.rock(folder, ({ "Stone", "StoneFlat", "Pebbles" })[random:NextInteger(1, 3)], ground(at.X + random:NextNumber(-7, 7), at.Z + random:NextNumber(-7, 7)), random:NextNumber(0.5, 1.3), random)
			end
		end
	end
	for i = 1, 30 do
		local at = spot(true, 5)
		if at then
			if i % 3 == 0 then
				Forest.rock(folder, "Stump", at, random:NextNumber(3, 5), random)
			else
				Forest.rock(folder, if i % 3 == 1 then "LogMossy" else "Log", at, random:NextNumber(3, 4.6), random)
			end
		end
	end
	for i = 1, 150 do
		local at = spot(i > 105, -3)
		if at then
			Forest.flowers(folder, at.X, at.Z, random, ground)
		end
	end
	task.wait()
end

-- The land goes on level to where the air hides it, so no edge and no mountains can be seen.
local function plain()
	local wide = Config.HalfSize * 2
	for i = -1, 1 do
		for k = -1, 1 do
			if i ~= 0 or k ~= 0 then
				-- Terrain draws 2 studs above what is filled, the same as in terrain().
				local top = Land.Level - 2
				workspace.Terrain:FillBlock(CFrame.new(i * wide, top / 2, k * wide), Vector3.new(wide, top, wide), Enum.Material.Grass)
				task.wait()
			end
		end
	end
end

-- Beyond the gate: a hollow under a violet dusk, with the light stones, old trees and broken pillars.
local function realm(parent: Instance, start: Vector3, last: Courses.Step, home: CFrame)
	local folder = Instance.new("Folder")
	folder.Name = "Realm"
	folder.Parent = parent
	local t = workspace.Terrain
	local R = Land.Realm
	local cells = 40
	for cx = R.x - 240, R.x + 239, cells * 4 do
		for cz = -400, 239, cells * 4 do
			local size = Vector3.new(cells, 28, cells)
			local materials: any, fill: any = {}, {}
			for i = 1, cells do
				materials[i], fill[i] = {}, {}
				for j = 1, size.Y do
					materials[i][j], fill[i][j] = {}, {}
				end
				for k = 1, cells do
					local x, z = cx + i * 4 - 2, cz + k * 4 - 2
					local h = Land.height(x, z) - 2
					local skin = if math.noise(x / 24, z / 24, 7) > 0.12 then Enum.Material.Slate else Enum.Material.Mud
					for j = 1, size.Y do
						local solid = math.clamp((h - (284 + (j - 1) * 4)) / 4, 0, 1)
						materials[i][j][k] = if solid > 0 then skin else Enum.Material.Air
						fill[i][j][k] = solid
					end
				end
			end
			t:WriteVoxels(Region3.new(Vector3.new(cx, 284, cz), Vector3.new(cx + 160, 396, cz + 160)), 4, materials, fill)
		end
	end
	-- One gate where you arrive, one on the last deck. Both lead home.
	Portals.build(folder, CFrame.lookAt(start + Vector3.new(6, 0, 0), start), 0.8, false, home)
	local out = CFrame.new(last.x, last.y, last.z) * CFrame.Angles(0, -math.rad(last.heading), 0)
	Portals.build(folder, CFrame.lookAt((out * CFrame.new(5, 0, 0)).Position, out.Position), 0.62, false, home)

	local random = Random.new(90)
	local steps = Courses.List[1].steps
	local function open(x: number, z: number, room: number): boolean
		if (Vector3.new(x, 0, z) - Vector3.new(start.X, 0, start.Z)).Magnitude < room + 18 then
			return false
		end
		for _, s in steps do
			if math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2) < room + s.sx / 2 then
				return false
			end
		end
		return true
	end
	local planted = 0
	for _ = 1, 74 do
		local a, d = random:NextNumber(0, 6.3), random:NextNumber(20, R.r - 8)
		local x, z = R.x + math.cos(a) * d, R.z + math.sin(a) * d
		if planted < 5 and open(x, z, 34) then
			planted += 1
			Trees.grow(folder, x, z, { height = random:NextNumber(60, 84), trunk = 4.6, strands = 4, leaves = 0.4, seed = 300 + planted, veins = true })
		elseif open(x, z, 10) then
			-- Broken pillars
			local tall = random:NextNumber(4, 26)
			local foot = ground(x, z)
			local lean = CFrame.new(foot) * CFrame.Angles(random:NextNumber(-0.12, 0.12), random:NextNumber(0, 6), random:NextNumber(-0.12, 0.12))
			rod(folder, "Pillar", lean * Vector3.new(0, -3, 0), lean * Vector3.new(0, tall, 0), random:NextNumber(3, 4.6), Color3.fromRGB(78, 74, 92), Enum.Material.Slate)
			part(folder, "Capital", Vector3.new(5.4, 1, 5.4), lean * CFrame.new(0, tall * 0.98, 0), Color3.fromRGB(70, 66, 84), Enum.Material.Slate)
		end
	end
	for i = 1, 30 do
		local p = part(folder, "Edge", Vector3.new(2 * R.r * math.tan(math.pi / 30) + 2, 300, 4), CFrame.new(R.x, R.y + 100, R.z) * CFrame.Angles(0, i / 30 * math.pi * 2, 0) * CFrame.new(0, 0, -R.r - 8), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
		p.Transparency, p.CanQuery, p.CastShadow = 1, false, false
	end
end

function World.build(): Folder
	local old = workspace:FindFirstChild("World")
	if old then
		old:Destroy()
	end
	terrain()
	Garden.carve()

	local world = Instance.new("Folder")
	world.Name = "World"
	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = world

	if Config.GateOpen then
		for i, data in Courses.List do
			course(world, data, i)
		end
	end

	WorldTree.build(props, Land.Tree.x, Land.Tree.z)
	Garden.build(world)
	for i, spot in Land.Giants do
		local kind = "Elder" .. ({ 2, 1, 3 })[i % 3 + 1]
		Forest.tree(props, kind, ground(spot[1], spot[2]), spot[3] * 0.46, Random.new(40 + i))
	end

	local function west(x: number, z: number): CFrame
		local at = ground(x, z)
		return CFrame.lookAt(at, at - Vector3.xAxis)
	end
	swing(props, west(-72, -34))
	-- Benches come in pairs that face each other, on the grass beside a path.
	for _, spot in { { 44, 32 }, { -262, -66 }, { 84, 78 }, { -84, 130 } } do
		local a, c = ground(spot[1], spot[2]), ground(spot[1], spot[2] + 9)
		Build.bench(props, CFrame.lookAt(a, Vector3.new(c.X, a.Y, c.Z)))
		Build.bench(props, CFrame.lookAt(c, Vector3.new(a.X, c.Y, a.Z)))
	end
	campfire(props)
	Paving.build(world)
	Playground.build(props, swing)
	pathLamps(props)
	Christmas.build(props)
	Woodland.build(props)
	Nooks.build(props)
	draught(props, Land.Draught.x, Land.Draught.z, 236)
	local lift = TreePlan.Lift
	local lx, lz = Land.Tree.x + math.cos(lift.angle) * lift.r, Land.Tree.z + math.sin(lift.angle) * lift.r
	draught(props, lx, lz, Land.height(Land.Tree.x, Land.Tree.z) + TreePlan.Ring.y + 13 - Land.height(lx, lz))
	local gate = ground(Land.Gate.x, Land.Gate.z)
	local steps = Courses.List[1].steps
	local first, last = steps[1], steps[#steps]
	local start = Vector3.new(first.x + 20, Land.height(first.x + 20, first.z), first.z)
	Portals.build(props, CFrame.lookAt(gate, gate + Vector3.new(6, 0, 16)), 1, true, CFrame.lookAlong(start + Vector3.new(-6, 4, 0), -Vector3.xAxis))
	sign(props, ground(44, -58), Vector3.new(56, 0, -34), "The old gate", if Config.GateOpen then "Something is still on the other side." else "Coming soon")
	if Config.GateOpen then
		realm(world, start, last, CFrame.lookAt(gate + Vector3.new(3.4, 4, 9), gate + Vector3.new(12, 4, 32)))
	end
	woods(world)
	Grove.build(world)
	litter(world)
	plain()
	poles(props)

	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Name = "Spawn"
	spawnPoint.Anchored = true
	spawnPoint.Size = Vector3.new(10, 1, 10)
	spawnPoint.Transparency = 1
	spawnPoint.CanCollide = false
	spawnPoint.Neutral = true
	spawnPoint.Duration = 0
	spawnPoint.CFrame = west(Land.Spawn.x, Land.Spawn.z) + Vector3.new(0, 1, 0)
	spawnPoint.Parent = world

	local wall = Instance.new("Folder")
	wall.Name = "Edge"
	wall.Parent = world
	local sides = 40
	for i = 1, sides do
		local width = 2 * Config.PlayRadius * math.tan(math.pi / sides) + 2
		local p = part(wall, "Wall", Vector3.new(width, 400, 4), CFrame.Angles(0, i / sides * math.pi * 2, 0) * CFrame.new(0, 150, -Config.PlayRadius), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
		p.Transparency = 1
		p.CanQuery = false
		p.CastShadow = false
	end

	Near.far(world)
	world.Parent = workspace
	Near.whole(world)
	return world
end

return World
