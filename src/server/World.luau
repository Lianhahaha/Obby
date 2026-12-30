--!strict
-- Builds the whole place from Land and Courses. Runs once, when the server starts or from the dev plugin.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Courses = require(Shared.Courses)
local Land = require(Shared.Land)

local World = {}

local GOLD, BLUE = Color3.fromRGB(255, 176, 74), Color3.fromRGB(96, 150, 255)
local WOOD, BARK, IRON = Color3.fromRGB(116, 82, 56), Color3.fromRGB(70, 52, 40), Color3.fromRGB(52, 48, 46)
local STONE = Color3.fromRGB(126, 116, 106)

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

-- A round post between two points.
local function rod(parent: Instance, name: string, a: Vector3, b: Vector3, width: number, color: Color3, material: Enum.Material): Part
	local length = (b - a).Magnitude
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local cf = CFrame.lookAt(a:Lerp(b, 0.5), b, up) * CFrame.Angles(0, math.rad(90), 0)
	local p = part(parent, name, Vector3.new(length, width, width), cf, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function ground(x: number, z: number): Vector3
	return Vector3.new(x, Land.height(x, z), z)
end

local function group(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function terrain()
	local t = workspace.Terrain
	t:Clear()
	t:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(124, 126, 62))
	t:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(104, 78, 54))
	t:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(150, 122, 82))
	t:SetMaterialColor(Enum.Material.Rock, Color3.fromRGB(104, 95, 86))

	local cells = 40 -- a chunk is 160 studs across
	local bottom = -20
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
					if h < Config.WaterLevel + 3.4 then
						skin = Enum.Material.Sand
					elseif Land.pathDistance(x, z) < 4 + math.noise(x / 13, z / 13) * 2 then
						skin = Enum.Material.Ground
					end
					for j = 1, layers do
						local y = bottom + (j - 1) * 4
						local solid = math.clamp((h - y) / 4, 0, 1)
						local wet = math.clamp((Config.WaterLevel - y) / 4, 0, 1)
						if solid <= 0 and wet > 0 then
							materials[i][j][k], fill[i][j][k] = Enum.Material.Water, wet
						elseif solid > 0 then
							materials[i][j][k], fill[i][j][k] = skin, solid
						else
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

	local random = Random.new(11)
	for _ = 1, 34 do
		local x, z = random:NextNumber(-560, 560), random:NextNumber(-560, 560)
		if Land.pathDistance(x, z) > 16 and Land.height(x, z) > 2 then
			for _ = 1, random:NextInteger(1, 3) do
				local spot = ground(x + random:NextNumber(-5, 5), z + random:NextNumber(-5, 5))
				t:FillBall(spot, random:NextNumber(2.5, 5), Enum.Material.Rock)
			end
		end
	end
end

local function seat(parent: Instance, cf: CFrame, size: Vector3): Seat
	local s = Instance.new("Seat")
	s.Name = "Sit"
	s.Anchored = true
	s.Transparency = 1
	s.CanCollide = false
	s.Size = size
	s.CFrame = cf
	s.Parent = parent
	return s
end

-- Faces along the CFrame's look direction. Origin is on the ground under the middle.
local function bench(parent: Instance, cf: CFrame)
	local m = group(parent, "Bench")
	for i = -1, 1 do
		part(m, "Slat", Vector3.new(6, 0.22, 0.6), cf * CFrame.new(0, 1.7, i * 0.68), WOOD, Enum.Material.WoodPlanks)
	end
	for i = 0, 1 do
		part(m, "Back", Vector3.new(6, 0.6, 0.2), cf * CFrame.new(0, 2.6 + i * 0.75, 1.2 + i * 0.12) * CFrame.Angles(math.rad(9), 0, 0), WOOD, Enum.Material.WoodPlanks)
	end
	for _, side in { -2.6, 2.6 } do
		part(m, "Leg", Vector3.new(0.3, 1.7, 1.9), cf * CFrame.new(side, 0.8, 0), IRON, Enum.Material.Metal)
		part(m, "Arm", Vector3.new(0.3, 2.2, 0.3), cf * CFrame.new(side, 2.5, 1.3) * CFrame.Angles(math.rad(9), 0, 0), IRON, Enum.Material.Metal)
	end
	seat(m, cf * CFrame.new(-1.4, 1.85, 0), Vector3.new(2, 0.2, 2))
	seat(m, cf * CFrame.new(1.4, 1.85, 0), Vector3.new(2, 0.2, 2))
end

local function tree(parent: Instance, x: number, z: number, height: number, seed: number)
	local random = Random.new(seed)
	local m = group(parent, "Tree")
	local function leaves(at: Vector3, amount: number)
		for _ = 1, amount do
			local offset = random:NextUnitVector() * random:NextNumber(0.5, height * 0.11)
			local length = random:NextNumber(1.7, 3.2)
			local leaf = part(m, "Leaf", Vector3.new(length, 0.08, length * 0.3),
				CFrame.new(at + offset) * CFrame.Angles(random:NextNumber(-0.7, 0.7), random:NextNumber(0, 6.28), random:NextNumber(-0.7, 0.7)),
				Color3.fromRGB(random:NextInteger(96, 140), random:NextInteger(92, 112), 42), Enum.Material.LeafyGrass)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = leaf
			leaf.CanCollide = false
			leaf.CastShadow = random:NextNumber() < 0.4
			leaf.CanTouch = false
			leaf.CanQuery = false
			CollectionService:AddTag(leaf, "WindShake")
		end
	end
	local function branch(from: Vector3, direction: Vector3, length: number, width: number, depth: number)
		local bend = (direction + random:NextUnitVector() * 0.16).Unit
		local to = from + bend * length
		local limb = rod(m, "Wood", from, to, width, BARK, Enum.Material.Wood)
		limb.CanCollide = width > height * 0.04
		if depth == 0 then
			leaves(to, 13)
			return
		end
		if depth == 1 then
			leaves(to, 6)
		end
		local count = if depth >= 3 then 4 else 3
		local spin = random:NextNumber(0, 6.28)
		for i = 1, count do
			local angle = spin + i / count * math.pi * 2
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
			branch(to, (bend * 0.75 + out * random:NextNumber(0.6, 0.95)).Unit, length * random:NextNumber(0.58, 0.74), width * 0.6, depth - 1)
		end
	end
	branch(ground(x, z) - Vector3.new(0, 1.5, 0), Vector3.yAxis, height * 0.4, height * 0.075, 3)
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
	for i = 0, 11 do
		local base = ground(420 - i * 82, -150 + math.sin(i * 0.7) * 10)
		local top = base + Vector3.new(0, 27, 0)
		rod(m, "Pole", base - Vector3.new(0, 2, 0), top, 1, BARK, Enum.Material.Wood)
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
			if i == #data.steps then
				local here = (cf * CFrame.new(3.5, 0, 0)).Position
				bench(m, CFrame.lookAt(here, here - Vector3.xAxis))
			end
		end

		if s.lift then
			local before = data.steps[i - 1]
			local back = cf * CFrame.new(-s.sx / 2 - s.gap / 2, 0, 0)
			local low = Land.height(back.X, back.Z)
			local tall = s.y + 6 - low
			local column = part(m, "Updraft", Vector3.new(tall, Config.LiftRadius * 2, Config.LiftRadius * 2),
				CFrame.new(back.X, low + tall / 2, back.Z) * CFrame.Angles(0, 0, math.rad(90)), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
			column.Shape = Enum.PartType.Cylinder
			column.Transparency = 1
			column.CanCollide = false
			column.CanQuery = false
			column.CastShadow = false
			column:SetAttribute("Top", s.y + 5)
			column:SetAttribute("Bottom", before.y - 8)
			local mouth = part(m, "Mouth", Vector3.new(6, 0.2, 6), CFrame.new(back.X, math.max(before.y - 7, low + 0.5), back.Z), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
			mouth.Transparency = 1
			mouth.CanCollide = false
			mouth.CanQuery = false
			local dust = Instance.new("ParticleEmitter")
			dust.Rate = 34
			dust.Speed = NumberRange.new(20, 28)
			dust.Lifetime = NumberRange.new((s.y - before.y + 12) / 26)
			dust.SpreadAngle = Vector2.new(4, 4)
			dust.Size = NumberSequence.new(0.35, 0.1)
			dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(1, 1) })
			dust.Color = ColorSequence.new(Color3.fromRGB(255, 232, 190))
			dust.LightEmission = 0.6
			dust.EmissionDirection = Enum.NormalId.Top
			dust.Parent = mouth
			CollectionService:AddTag(column, "Updraft")
		end
	end
end

function World.build(): Folder
	local old = workspace:FindFirstChild("World")
	if old then
		old:Destroy()
	end
	terrain()

	local world = Instance.new("Folder")
	world.Name = "World"
	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = world

	for i, data in Courses.List do
		course(world, data, i)
	end

	tree(props, Land.Tree.x, Land.Tree.z, 46, 5)
	for i, spot in { { -235, 150, 26 }, { -360, 40, 24 }, { 250, 40, 30 }, { 190, -250, 34 }, { -70, -320, 28 }, { 390, -90, 26 }, { -450, -240, 30 }, { 340, 290, 32 }, { 120, -140, 22 } } do
		tree(props, spot[1], spot[2], spot[3], 40 + i)
	end

	local function facingSun(x: number, z: number): CFrame
		local at = ground(x, z)
		return CFrame.lookAt(at, at - Vector3.xAxis)
	end
	swing(props, facingSun(-190, 62))
	bench(props, facingSun(52, 14))
	bench(props, facingSun(-262, -62))
	bench(props, facingSun(-128, 0))
	bench(props, facingSun(228, 66))
	poles(props)

	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Name = "Spawn"
	spawnPoint.Anchored = true
	spawnPoint.Size = Vector3.new(10, 1, 10)
	spawnPoint.Transparency = 1
	spawnPoint.CanCollide = false
	spawnPoint.Neutral = true
	spawnPoint.Duration = 0
	spawnPoint.CFrame = facingSun(Land.Spawn.x, Land.Spawn.z) + Vector3.new(0, 1, 0)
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

	world.Parent = workspace
	return world
end

return World
