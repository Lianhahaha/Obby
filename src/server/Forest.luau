--!strict
-- Trees, bushes, flowers and rocks. The meshes are scans from Roblox's own free Forest Pack (assets/Nature.rbxm).
local CollectionService = game:GetService("CollectionService")
local Elder = require(script.Parent.Elder)
local Models = game:GetService("ServerStorage"):WaitForChild("Nature")

local Forest = {}
local V = Vector3.new

-- The colour of a leaf that falls from each kind.
type Kind = { name: string, leaf: Color3 }
local TREES: { Kind } = {
	{ name = "Pine", leaf = Color3.fromRGB(96, 116, 62) },
	{ name = "Birch", leaf = Color3.fromRGB(196, 190, 84) },
	{ name = "Broadleaf", leaf = Color3.fromRGB(116, 140, 60) },
	{ name = "Redwood", leaf = Color3.fromRGB(84, 104, 58) },
	{ name = "Maple", leaf = Color3.fromRGB(214, 142, 56) },
	{ name = "Beech", leaf = Color3.fromRGB(124, 142, 62) },
}
-- In the woods no leaf hangs lower than this: tall people see where they go, and so does the camera behind them.
Forest.Clear = 17

-- Kinds that the pack does not have, put together from those it has.
local bases: { [string]: Model } = {}
local function based(name: string): Model
	if bases[name] then
		return bases[name]
	elseif name:sub(1, 5) == "Elder" then
		bases[name] = Elder.make(tonumber(name:sub(6)) :: number)
	elseif name == "Pine" then
		-- A slim stem and three skirts of needles, each narrower than the one under it.
		local from = Models:FindFirstChild("RedwoodFull") :: Model
		local m = Instance.new("Model")
		m.Name = name
		m.WorldPivot = CFrame.new()
		m:SetAttribute("Kind", "tree")
		m:SetAttribute("Tall", 100)
		m:SetAttribute("Wide", 5)
		for _, t in { { 0, 46, 4.4 }, { 45, 93, 2.6 } } do
			local stem = Instance.new("Part")
			stem.Name, stem.Shape, stem.Size = "Trunk", Enum.PartType.Cylinder, V(t[2] - t[1], t[3], t[3])
			stem.CFrame = CFrame.new(0, (t[1] + t[2]) / 2, 0) * CFrame.Angles(0, 0, math.rad(90))
			stem.Color, stem.Material, stem.MaterialVariant = Color3.fromRGB(226, 210, 190), Enum.Material.Wood, "Bark"
			stem.Anchored, stem.CanCollide, stem.CanTouch, stem.CanQuery = true, false, false, false
			stem.Parent = m
		end
		for i, t in { { 27, 66, 40 }, { 44, 84, 30 }, { 62, 101, 19 } } do
			local needles = (from:FindFirstChild("Leaves") :: MeshPart):Clone()
			needles.Name = "Needles"
			needles.Size = V(t[3], t[2] - t[1], t[3])
			needles.CFrame = CFrame.new(0, (t[1] + t[2]) / 2, 0) * CFrame.Angles(0, i * 2.1, 0)
			needles.Anchored, needles.CanCollide, needles.CanTouch, needles.CanQuery = true, false, false, false
			needles.Parent = m
		end
		bases[name] = m
	elseif name == "Birch" then
		local m = (Models:FindFirstChild("BeechSlim") :: Model):Clone()
		m.Name = name
		bases[name] = m
	elseif name == "Beech" or name == "BeechGiant" then
		-- The scan stands on the tips of its roots, with the stem in the air. Here the roots go into the ground.
		local m = (Models:FindFirstChild(name) :: Model):Clone()
		local deep = (m:GetAttribute("Tall") :: number) * 0.118
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") then
				d.CFrame += V(0, -deep, 0)
			end
		end
		m:SetAttribute("Tall", (m:GetAttribute("Tall") :: number) - deep)
		bases[name] = m
	else
		return Models:FindFirstChild(name) :: Model
	end
	return bases[name]
end

-- Draws the stem out until the crown begins "clear" studs up. The crown itself keeps its shape.
local function lift(m: Model, clear: number)
	local low = math.huge
	for _, d in m:GetChildren() do
		if d:IsA("BasePart") and (d.Name == "Leaves" or d.Name == "Needles") then
			low = math.min(low, d.Position.Y - d.Size.Y / 2)
		end
	end
	local rise = clear - low
	if rise <= 0 or low == math.huge then
		return
	end
	for _, d in m:GetChildren() do
		if not d:IsA("BasePart") then
			continue
		elseif d.Name == "Trunk" and d:IsA("MeshPart") then
			d.Size += V(0, rise, 0)
			d.CFrame += V(0, rise / 2, 0)
		elseif d.Name == "Trunk" and d.Position.Y - d.Size.X / 2 < 2 then -- the lower half of a stem that lies on its side
			d.Size += V(rise, 0, 0)
			d.CFrame += V(0, rise / 2, 0)
		else
			d.CFrame += V(0, rise, 0)
		end
	end
	m:SetAttribute("Tall", (m:GetAttribute("Tall") :: number) + rise)
end

local BUSHES = { "RhodoA", "RhodoB", "Laurel", "Fern", "FernTall", "Fern" }

local made: { [string]: { [number]: Model } } = {}
-- Scaling a model is slow, so each kind is scaled to a few sizes once and copied from there.
local function sized(name: string, height: number, clear: number?): Model
	local step = math.max(0.05, height * 0.06)
	local size = math.round(height / step) * step
	made[name] = made[name] or {}
	local k = math.round(size * 100) + (if clear then 0.5 else 0)
	if not made[name][k] then
		local from = based(name)
		local m = from:Clone()
		local scale = size / (from:GetAttribute("Tall") :: number)
		m:ScaleTo(scale)
		m:SetAttribute("Tall", size)
		if clear then
			lift(m, clear)
		end
		if from:GetAttribute("Kind") == "tree" then
			-- The scan is only looked at. This post is what people walk into.
			local wide = math.max(1.2, (from:GetAttribute("Wide") :: number) * scale * 0.55)
			local post = Instance.new("Part")
			post.Name = "Post"
			post.Shape = Enum.PartType.Cylinder
			post.Size = V(18, wide, wide)
			post.CFrame = CFrame.new(0, 7, 0) * CFrame.Angles(0, 0, math.rad(90))
			post.Anchored, post.Transparency, post.CanTouch, post.CanQuery, post.CastShadow = true, 1, false, false, false
			post.Parent = m
			m:SetAttribute("Trunk", wide / 2)
		end
		if from:GetAttribute("Kind") ~= "tree" and from:GetAttribute("Kind") ~= "rock" and size < 3.6 then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.CastShadow = false -- thousands of them, and grass hides what they would cast
				end
			end
		end
		made[name][k] = m
	end
	return made[name][k]
end

-- Any model of the pack, standing on a spot.
function Forest.put(parent: Instance, name: string, at: CFrame, height: number, clear: number?): Model
	local m = sized(name, height, clear):Clone()
	m:PivotTo(at)
	if m:GetAttribute("Kind") ~= "rock" then
		CollectionService:AddTag(m, "Plant") -- arrives in one piece (Near.luau)
	end
	m.Parent = parent
	return m
end

function Forest.tree(parent: Instance, name: string, at: Vector3, height: number, random: Random, clear: number?): Model
	local lean = CFrame.Angles(random:NextNumber(-0.035, 0.035), 0, random:NextNumber(-0.035, 0.035))
	local m = Forest.put(parent, name, CFrame.new(at - V(0, 0.8, 0)) * lean * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0), height, clear)
	for _, kind in TREES do
		if kind.name == name then
			m:SetAttribute("Leaf", kind.leaf)
		end
	end
	return m
end

-- One of the trees of these woods (Elder.luau), as tall as its kind grows. "small" keeps to those that fit beside a game.
function Forest.any(parent: Instance, at: Vector3, random: Random, small: boolean?, kind: number?): Model
	local k = kind or if small then (if random:NextNumber() < 0.5 then 1 else Elder.Young) else Elder.pick(random)
	return Forest.tree(parent, "Elder" .. k, at, if small then random:NextNumber(24, 29) else Elder.height(k, random), random, 13) -- no leaf at head height
end

-- Something knee- to shoulder-high.
function Forest.bush(parent: Instance, at: Vector3, size: number, random: Random): Model
	local name = BUSHES[random:NextInteger(1, #BUSHES)]
	local tall = (Models:FindFirstChild(name) :: Model):GetAttribute("Tall") :: number
	return Forest.put(parent, name, CFrame.new(at - V(0, 0.25, 0)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), tall * size * (if name == "FernTall" then 0.42 else 0.72))
end

-- Another colour over the picture of its leaves.
function Forest.tint(m: Model, color: Color3)
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") and (d.Parent :: Instance).Name == "Leaves" then
			(d :: any).Color = color
		elseif d:IsA("MeshPart") and d.Name == "Leaves" and not d:FindFirstChildOfClass("SurfaceAppearance") then
			d.Color = color -- the light flowers carry their colours in the mesh (dev/light)
		end
	end
end

-- Blossoms that hang like wisteria: a tuft of lavender upside down, its leaves at the top.
function Forest.wisteria(parent: Instance, at: Vector3, long: number, random: Random): Model
	local m = Forest.put(parent, if (at.X * 7.3 + at.Z * 3.1) % 1 < 0.6 then "Bellflower" else "Delphinium", CFrame.new(at) * CFrame.Angles(math.pi, random:NextNumber(0, 6), 0), long) -- turned over, its bells hang from the leaves
	Forest.tint(m, Color3.fromRGB(196, 206, 255):Lerp(Color3.fromRGB(228, 206, 255), random:NextNumber()))
	m:SetAttribute("Tall", long)
	return m
end

-- A handful of one kind of flower, the way they grow in a meadow.
function Forest.flowers(parent: Instance, x: number, z: number, random: Random, ground: (number, number) -> Vector3)
	local name = ({ "FlowerA", "FlowerB", "FlowerC", "FlowerD", "Clover" })[random:NextInteger(1, 5)]
	for _ = 1, random:NextInteger(4, 9) do
		local a, r = random:NextNumber(0, 6.28), 7 * math.sqrt(random:NextNumber())
		local at = ground(x + math.cos(a) * r, z + math.sin(a) * r)
		Forest.put(parent, name, CFrame.new(at - V(0, 0.15, 0)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), random:NextNumber(1.5, 2.5) * (if name == "Clover" then 0.6 else 1))
	end
end

-- Stones and dead wood sink into the ground a little, turned any way round.
function Forest.rock(parent: Instance, name: string, at: Vector3, height: number, random: Random): Model
	return Forest.put(parent, name, CFrame.new(at - V(0, height * 0.16, 0)) * CFrame.Angles(random:NextNumber(-0.12, 0.12), random:NextNumber(0, 6.28), random:NextNumber(-0.12, 0.12)), height)
end

-- A crown of leaves hung on the end of a branch, for the trees that are built by hand (Trees.luau).
function Forest.crown(parent: Instance, at: Vector3, across: number, random: Random)
	local from = (Models:FindFirstChild("Broadleaf") :: Model):FindFirstChild("Leaves") :: MeshPart
	local m = Instance.new("Model")
	m.Name = "Crown"
	local p = from:Clone()
	p.Size = from.Size * across / from.Size.Z * V(1.1, 0.72, 1)
	p.CFrame = CFrame.new(at) * CFrame.Angles(random:NextNumber(-0.25, 0.25), random:NextNumber(0, 6.28), random:NextNumber(-0.25, 0.25))
	local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
	skin.Color = Color3.fromRGB(222, 240, 150)
	p.Parent = m
	m.WorldPivot = CFrame.new(at)
	m:SetAttribute("Tall", 34)
	m:SetAttribute("Kind", "crown")
	CollectionService:AddTag(m, "Plant")
	m.Parent = parent
end

-- The greens of the great tree: deep inside, fresh at the tips, and now and then a bough that has turned to gold.
local function green(random: Random): Color3
	local shade = Color3.fromRGB(140, 218, 104):Lerp(Color3.fromRGB(200, 255, 136), random:NextNumber())
	return if random:NextNumber() < 0.05 then shade:Lerp(Color3.fromRGB(255, 214, 104), 0.6) else shade
end

-- Leaves for one twig of the great tree. Scans in many shades and sizes, so no two boughs look alike.
local SPRAYS = { "BeechSlim", "BeechSlim", "BeechSlim", "Broadleaf" } -- the two light ones (dev/light)
function Forest.spray(parent: Instance, at: Vector3, across: number, random: Random, kind: string?, color: Color3?): MeshPart
	local from = (Models:FindFirstChild(kind or SPRAYS[random:NextInteger(1, #SPRAYS)]) :: Model):FindFirstChild("Leaves") :: MeshPart
	local p = from:Clone()
	local most = math.max(from.Size.X, from.Size.Z)
	p.Size = from.Size * (across / most) * V(1, math.min(1, 0.7 * most / from.Size.Y), 1)
	p.CFrame = CFrame.new(at) * CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 6.28), random:NextNumber(-0.4, 0.4))
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
	skin.Color = color or green(random)
	p.Parent = parent
	return p
end

-- A whole cloud of leaves, as wide as a house. Many of them fill the crown, so no sky shows through its heart.
function Forest.cloud(parent: Instance, at: Vector3, across: number, random: Random)
	local from = (Models:FindFirstChild(if random:NextNumber() < 0.6 then "Broadleaf" else "BeechSlim") :: Model):FindFirstChild("Leaves") :: MeshPart
	local m = Instance.new("Model")
	m.Name = "Cloud"
	local p = from:Clone()
	p.Size = from.Size * across / math.max(from.Size.X, from.Size.Z) * V(1, random:NextNumber(0.62, 0.82), 1)
	p.CFrame = CFrame.new(at) * CFrame.Angles(random:NextNumber(-0.2, 0.2), random:NextNumber(0, 6.28), random:NextNumber(-0.2, 0.2))
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
	skin.Color = green(random)
	p.Parent = m
	m.WorldPivot = CFrame.new(at)
	m:SetAttribute("Tall", 60)
	m:SetAttribute("Kind", "crown")
	m:SetAttribute("Leaf", Color3.fromRGB(96, 138, 62))
	CollectionService:AddTag(m, "Plant")
	m.Parent = parent
end

return Forest
