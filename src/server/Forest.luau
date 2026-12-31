--!strict
-- Trees and grass. A few trees are grown once and then copied, turned and scaled, so hundreds are cheap.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Build = require(script.Parent.Build)

local Forest = {}
local V = Vector3.new

local function shade(random: Random, a: Color3, b: Color3): Color3
	return a:Lerp(b, random:NextNumber())
end

local function leaf(m: Instance, size: Vector3, cf: CFrame, color: Color3, casts: boolean)
	local p = Build.egg(m, "Leaves", size, cf, color, Enum.Material.Fabric)
	p.CastShadow = casts
	p.CanTouch, p.CanQuery = false, false
end

local function limb(m: Instance, a: Vector3, b: Vector3, width: number, color: Color3, solid: boolean)
	local p = Build.rod(m, "Wood", a, b, width, color, Enum.Material.Wood)
	p.CanCollide = solid
	p.CanTouch, p.CanQuery = false, false
end

-- Leaves are cut once into one solid piece, then that piece is copied everywhere. Cheap and still leafy.
local cut: { [string]: PartOperation } = {}
local function joined(name: string, pieces: { BasePart }): PartOperation
	local first = table.remove(pieces, 1) :: BasePart
	for _, p in pieces do
		p.Parent = workspace
	end
	first.Parent = workspace
	local whole = first:UnionAsync(pieces, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) :: PartOperation
	first:Destroy()
	for _, p in pieces do
		p:Destroy()
	end
	whole.Name = "Leaves"
	whole.UsePartColor = true
	whole.Anchored, whole.CanCollide, whole.CanTouch, whole.CanQuery = true, false, false, false
	whole.Material = Enum.Material.Grass
	whole.Parent = nil
	cut[name] = whole
	return whole
end

local function blade(size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.CFrame = true, size, cf
	return p
end

-- A round clump, 10 studs across, of leaves that point outward and a little down.
local function clump(kind: number): PartOperation
	local name = "clump" .. kind
	if cut[name] then
		return cut[name]
	end
	local random = Random.new(kind)
	local pieces: { BasePart } = {}
	for i = 1, 46 do
		local up = 1 - (i - 0.5) / 46 * 1.75
		local round = math.sqrt(math.max(0, 1 - up * up))
		local a = i * 2.39996 + random:NextNumber(-0.3, 0.3)
		local out = V(math.cos(a) * round, up * 0.72, math.sin(a) * round)
		local at = out * random:NextNumber(2.9, 4.4)
		local long = random:NextNumber(2.2, 3.4)
		local cf = CFrame.lookAt(at, at + out + V(random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.2), random:NextNumber(-0.5, 0.5))) * CFrame.Angles(0, 0, random:NextNumber(-0.7, 0.7)) * CFrame.Angles(0, math.rad(45), 0)
		table.insert(pieces, blade(V(long * 0.72, 0.07, long * 0.72), cf)) -- a square on its corner is a leaf
	end
	return joined(name, pieces)
end

-- One whorl of a pine, 10 studs across: boughs with needles down both sides.
local function whorl(kind: number): PartOperation
	local name = "whorl" .. kind
	if cut[name] then
		return cut[name]
	end
	local random = Random.new(40 + kind)
	local pieces: { BasePart } = {}
	for k = 1, 7 do
		local bough = CFrame.Angles(0, k / 7 * math.pi * 2 + random:NextNumber(-0.2, 0.2), 0) * CFrame.Angles(math.rad(random:NextNumber(-30, -16)), 0, 0)
		local long = random:NextNumber(4.2, 5)
		table.insert(pieces, blade(V(0.5, 0.16, long), bough * CFrame.new(0, 0, -long / 2)))
		for n = 1, 6 do
			local t = n / 6.6
			local side = 2.1 * (1.15 - t)
			for _, s in { -1, 1 } do
				table.insert(pieces, blade(V(0.42, 0.09, side + 0.7), bough * CFrame.new(0, 0, -long * t) * CFrame.Angles(0, -s * math.rad(52), 0) * CFrame.Angles(math.rad(-9), 0, 0) * CFrame.new(0, 0, -side / 2)))
			end
		end
	end
	return joined(name, pieces)
end

local function put(m: Instance, from: PartOperation, size: Vector3, cf: CFrame, color: Color3, casts: boolean)
	local p = from:Clone()
	p.Size = from.Size * size / 10
	p.CFrame = cf
	p.Color = color
	p.CastShadow = casts
	p.Parent = m
end

-- A clump with a dark heart, so the sky does not show through the middle.
local function foliage(m: Instance, at: Vector3, across: number, color: Color3, random: Random)
	local turn = CFrame.Angles(random:NextNumber(-0.3, 0.3), random:NextNumber(0, 6), random:NextNumber(-0.3, 0.3))
	put(m, clump(random:NextInteger(1, 3)), V(across, across * 0.8, across), CFrame.new(at) * turn, color, true)
	leaf(m, V(across * 0.62, across * 0.42, across * 0.62), CFrame.new(at) * turn, color:Lerp(Color3.new(), 0.55), false)
end

-- All are grown at the origin, about 30 studs tall.
local function oak(random: Random): Model
	local m = Instance.new("Model")
	local bark = shade(random, Color3.fromRGB(74, 62, 54), Color3.fromRGB(96, 82, 70))
	local bend = V(random:NextNumber(-1.6, 1.6), 0, random:NextNumber(-1.6, 1.6))
	local fork = V(0, 9.5, 0) + bend
	limb(m, V(0, -2, 0), V(0, 4.6, 0) + bend * 0.3, 2.1, bark, true)
	limb(m, V(0, 4.4, 0) + bend * 0.3, fork, 1.7, bark, true)
	for i = 1, 4 do
		local a = i / 4 * math.pi * 2 + random:NextNumber(-0.4, 0.4)
		limb(m, V(0, -1.2, 0) + V(math.cos(a), 0, math.sin(a)) * 2, V(0, 1.6, 0), 0.9, bark, false)
	end
	local green, light = Color3.fromRGB(56, 90, 54), Color3.fromRGB(104, 140, 80)
	limb(m, fork, fork + V(0, 10, 0) + bend, 1.1, bark, false)
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		local tip = fork + V(math.cos(a) * 6.6, random:NextNumber(3.4, 6), math.sin(a) * 6.6)
		limb(m, fork, tip, 0.8, bark, false)
		foliage(m, tip + V(0, 0.8, 0), random:NextNumber(9.5, 12), green:Lerp(light, random:NextNumber(0, 0.4)), random)
		local b = a + 0.6
		foliage(m, fork + V(math.cos(b) * 3.8, random:NextNumber(9.5, 12), math.sin(b) * 3.8), random:NextNumber(8.5, 10.5), green:Lerp(light, random:NextNumber(0.4, 0.8)), random)
	end
	foliage(m, fork + V(0, 15.4, 0) + bend, 9, light, random)
	foliage(m, fork + V(0, 7, 0), 10, green, random)
	return m
end

local function pine(random: Random): Model
	local m = Instance.new("Model")
	local bark = shade(random, Color3.fromRGB(70, 54, 46), Color3.fromRGB(92, 72, 60))
	limb(m, V(0, -2, 0), V(0, 16, 0), 1.4, bark, true)
	limb(m, V(0, 16, 0), V(0, 31, 0), 0.7, bark, false)
	for ring = 0, 11 do
		local s = ring / 11
		local wide = (15.5 * (1 - s) ^ 0.85 + 2) * random:NextNumber(0.92, 1.1)
		put(m, whorl(random:NextInteger(1, 2)), V(wide, 8.5 * (1 - s * 0.35), wide), CFrame.new(0, 4.2 + s * 26, 0) * CFrame.Angles(0, random:NextNumber(0, 6), 0), shade(random, Color3.fromRGB(40, 74, 58), Color3.fromRGB(66, 104, 76)), ring % 2 == 0)
	end
	return m
end

local function birch(random: Random): Model
	local m = Instance.new("Model")
	local pale = Color3.fromRGB(176, 176, 172)
	for stem = 1, random:NextInteger(1, 2) do
		local a = random:NextNumber(0, 6)
		local lean = V(math.cos(a), 0, math.sin(a)) * random:NextNumber(1, 4)
		local foot = V(math.cos(a), 0, math.sin(a)) * (stem - 1) * 1.6
		local top = foot + lean + V(0, random:NextNumber(23, 28), 0)
		local root = foot - V(0, 2, 0)
		limb(m, root, top, 0.85, pale, true)
		for _ = 1, 4 do
			local at = root:Lerp(top, random:NextNumber(0.1, 0.5))
			Build.rod(m, "Mark", at, at + V(0, 0.25, 0), 0.9, Color3.fromRGB(48, 46, 48), Enum.Material.Wood).CanCollide = false
		end
		for k = 1, 7 do
			local t = 0.42 + k / 7 * 0.6
			local spin = k * 2.4 + random:NextNumber(-0.4, 0.4)
			local wide = 3.2 * math.sin(math.clamp((1.12 - t) / 0.7, 0.08, 1) * math.pi * 0.8)
			foliage(m, foot:Lerp(top, t) + V(math.cos(spin), 0, math.sin(spin)) * wide, random:NextNumber(5.4, 7.6), shade(random, Color3.fromRGB(88, 118, 68), Color3.fromRGB(128, 148, 86)), random)
		end
	end
	return m
end

local function bush(random: Random): Model
	local m = Instance.new("Model")
	for _ = 1, 2 do
		foliage(m, V(random:NextNumber(-1.4, 1.4), random:NextNumber(0.8, 1.6), random:NextNumber(-1.4, 1.4)), random:NextNumber(4, 5.4), shade(random, Color3.fromRGB(46, 74, 48), Color3.fromRGB(80, 108, 66)), random)
	end
	return m
end

local molds: { [string]: { Model } } = {}
local function mold(kind: string): { Model }
	if not molds[kind] then
		local grow = ({ oak = oak, pine = pine, birch = birch, bush = bush } :: any)[kind]
		local made = {}
		for i = 1, 5 do
			local m = grow(Random.new(#kind * 100 + i))
			m.Name = kind
			m.WorldPivot = CFrame.new()
			made[i] = m
		end
		molds[kind] = made
	end
	return molds[kind]
end

function Forest.plant(parent: Instance, kind: string, at: Vector3, height: number, random: Random): Model
	local set = mold(kind)
	local tree = set[random:NextInteger(1, #set)]:Clone()
	tree:ScaleTo(if kind == "bush" then height else height / 30)
	tree:PivotTo(CFrame.new(at) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0))
	tree:SetAttribute("Tall", if kind == "bush" then height * 4 else height)
	CollectionService:AddTag(tree, "Sway") -- Nature.luau on every player's side bends it
	tree.Parent = parent
	return tree
end

-- Tufts of grass for Nature.luau. Players cannot cut unions, so the server makes them once.
function Forest.tufts()
	local folder = Instance.new("Folder")
	folder.Name = "Tufts"
	for kind = 1, 4 do
		local random = Random.new(700 + kind)
		local pieces: { BasePart } = {}
		for i = 1, 20 do
			local a = i * 2.39996
			local r = math.sqrt(i / 20)
			local tall = random:NextNumber(1.6, 2.7) * (1.1 - r * 0.4)
			local lean = math.rad(6 + r * random:NextNumber(14, 34))
			local w = Instance.new("WedgePart")
			w.Anchored = true
			w.Size = V(0.05, tall, random:NextNumber(0.16, 0.26))
			w.CFrame = CFrame.new(math.cos(a) * r * 0.95, 0, math.sin(a) * r * 0.95) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -lean) * CFrame.Angles(0, random:NextNumber(-0.9, 0.9), 0) * CFrame.new(0, tall / 2, 0)
			table.insert(pieces, w)
		end
		local tuft = joined("tuft" .. kind, pieces)
		tuft.Name = "Tuft"
		tuft.Material = Enum.Material.SmoothPlastic -- the grass texture sparkles on something this thin
		tuft.CastShadow = false
		tuft:SetAttribute("Middle", tuft.Position) -- the root is at the origin
		tuft.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

-- One of the mixed trees of these woods.
function Forest.any(parent: Instance, at: Vector3, random: Random): Model
	local pick = random:NextNumber()
	local kind = if pick < 0.42 then "oak" elseif pick < 0.75 then "pine" else "birch"
	return Forest.plant(parent, kind, at, random:NextNumber(26, if kind == "pine" then 50 else 42), random)
end

return Forest
