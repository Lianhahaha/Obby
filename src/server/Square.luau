--!strict
-- The market square round the trunk: three stalls with their keepers, a terrace round a fire, a stage you play with
-- your feet, a wishing pool, game tables and the two lines down. Broad lanes to every bridge stay empty.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plan = require(Shared.TreePlan)
local Market = require(Shared.Market)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)
local Runes = require(script.Parent.Runes)
local Settle = require(script.Parent.Settle)

local Square = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, group = Build.part, Build.rod, Build.ball, Build.egg, Build.group
local wood, planks, cloth, metal, tile = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Carpet, Enum.Material.Metal, Enum.Material.CeramicTiles
local OAK, WALNUT, PALE, LINEN = C(140, 112, 86), C(84, 66, 54), C(176, 150, 120), C(206, 194, 172)
local MOSS, RUST, OCHRE, SEA, PLUM = C(86, 102, 70), C(142, 68, 44), C(178, 130, 60), C(66, 96, 104), C(92, 74, 104)
local BRASS, COPPER, IRON, CREAM = C(176, 136, 74), C(128, 72, 44), Build.Iron, C(214, 204, 184)
local CRUST, DOUGH, CHOC = C(166, 104, 54), C(206, 160, 100), C(70, 42, 28)

local function soft(p: BasePart): any
	p.CanCollide, p.CanTouch = false, false
	return p
end
local function small(p: BasePart): any
	p.CastShadow, p.CanQuery = false, false
	return soft(p)
end

-- Words on a board, seen from its front (-Z).
local function chalk(m: Instance, cf: CFrame, w: number, h: number, title: string, lines: { string })
	part(m, "Frame", V(w + 0.35, h + 0.35, 0.16), cf * CFrame.new(0, 0, 0.06), OAK, wood)
	local board = soft(part(m, "Chalk", V(w, h, 0.12), cf, C(38, 44, 42), Enum.Material.Slate))
	local gui = Instance.new("SurfaceGui")
	gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 0.3
	gui.Parent = board
	local list = Instance.new("UIListLayout")
	list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 5)
	list.Parent = gui
	for k = 1, #lines + 1 do
		local i = k - 1
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.LayoutOrder = 1, i
		l.Size = UDim2.new(0.92, 0, 0, if i == 0 then 44 else 29)
		l.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", if i == 0 then Enum.FontWeight.Bold else Enum.FontWeight.Regular)
		l.TextScaled = true
		local most = Instance.new("UITextSizeConstraint")
		most.MaxTextSize = if i == 0 then 36 else 23
		most.Parent = l
		l.TextColor3 = if i == 0 then C(240, 208, 152) else C(226, 222, 208)
		l.Text = if i == 0 then title else lines[i]
		l.Parent = gui
	end
end

local function steam(at: BasePart, y: number)
	local spot = Instance.new("Attachment")
	spot.WorldPosition = at.Position + V(0, y, 0)
	spot.Parent = at
	spot.WorldPosition = at.Position + V(0, y, 0)
	local s = Instance.new("ParticleEmitter")
	s.Texture = "rbxasset://textures/particles/smoke_main.dds"
	s.Rate, s.Lifetime, s.Speed = 4, NumberRange.new(1.4, 2.4), NumberRange.new(0.6, 1)
	s.Acceleration = V(-0.3, 0.3, 0.1)
	s.Size = NumberSequence.new(0.25, 1.3)
	s.Color = ColorSequence.new(C(255, 236, 214))
	s.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.84), NumberSequenceKeypoint.new(1, 1) })
	s.Parent = spot
end

-- A prompt that opens something. "Use" says what.
local function prompt(at: BasePart, action: string, object: string, reach: number, use: string): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = action, object
	p.MaxActivationDistance, p.RequiresLineOfSight = reach, false
	p.HoldDuration = 0
	p:SetAttribute("Use", use)
	p.Parent = at
	return p
end

-- A low bowl of bronze on a ring of slate, with a small fire in it, and four settles round it.
local function hearth(m: Instance, cf: CFrame, random: Random)
	small(rod(m, "Slate", cf * V(0, -0.05, 0), cf * V(0, 0.07, 0), 25, C(74, 72, 70), Enum.Material.Concrete))
	small(rod(m, "Inlay", cf * V(0, -0.05, 0), cf * V(0, 0.1, 0), 11.6, BRASS, metal))
	small(rod(m, "Slate", cf * V(0, -0.05, 0), cf * V(0, 0.13, 0), 11.2, C(64, 66, 72), Enum.Material.Concrete))
	for i = 0, 7 do -- letters round the fire
		Runes.carve(m, cf * CFrame.Angles(0, i / 8 * math.pi * 2, 0) * CFrame.new(0, 0.1, -4.7) * CFrame.Angles(math.rad(90), 0, 0), 1, i + 3, BRASS, false)
	end
	rod(m, "Foot", cf.Position, cf * V(0, 0.7, 0), 3, C(70, 70, 76), Enum.Material.Slate)
	rod(m, "Bowl", cf * V(0, 0.7, 0), cf * V(0, 1.5, 0), 4.6, C(122, 84, 48), metal)
	small(rod(m, "Rim", cf * V(0, 1.42, 0), cf * V(0, 1.58, 0), 4.9, BRASS, metal))
	small(rod(m, "Coal", cf * V(0, 1.5, 0), cf * V(0, 1.62, 0), 4.2, C(34, 28, 28), Enum.Material.Slate))
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		small(rod(m, "Log", cf * V(math.cos(a) * 1.3, 1.65, math.sin(a) * 1.3), cf * V(0, 2.35, 0), 0.34, C(58, 42, 34), wood))
	end
	local ember = small(egg(m, "Ember", V(2, 0.5, 2), cf * CFrame.new(0, 1.68, 0), C(220, 78, 24), Enum.Material.Neon))
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat = 5, 7
	fire.Color, fire.SecondaryColor = C(255, 164, 82), C(214, 70, 34)
	fire.Parent = ember
	Build.glow(ember, 26, 0.7, C(255, 170, 96))
	for i = 0, 3 do
		Settle(m, cf * CFrame.Angles(0, (i + 0.5) / 4 * math.pi * 2, 0) * CFrame.new(0, 0.07, -9.4) * CFrame.Angles(0, math.pi, 0), random, { left = if i % 2 == 0 then RUST else SEA, right = OCHRE })
	end
end

-- A settle at the rail that looks out over the land, with a lantern beside it.
local function outlook(m: Instance, cf: CFrame, random: Random, left: Color3)
	Settle(m, cf, random, { left = left, right = OCHRE })
	rod(m, "Post", cf * V(6.3, 0, 0.6), cf * V(6.3, 3, 0.6), 0.34, WALNUT, wood)
	small(rod(m, "Lamp", cf * V(6.3, 3, 0.6), cf * V(6.3, 3.16, 0.6), 0.95, BRASS, metal))
	small(egg(m, "Flame", V(0.3, 0.66, 0.3), cf * CFrame.new(6.3, 3.5, 0.6), Build.Flame, Enum.Material.Neon))
	small(rod(m, "Glass", cf * V(6.3, 3.16, 0.6), cf * V(6.3, 4.1, 0.6), 0.74, C(236, 214, 170), Enum.Material.Glass)).Transparency = 0.66
	small(rod(m, "Lamp", cf * V(6.3, 4.1, 0.6), cf * V(6.3, 4.24, 0.6), 0.95, BRASS, metal))
end

-- One of our own shapes (dev/props), its middle on the ground at cf.
local function shape(m: Instance, name: string, cf: CFrame, color: Color3, material: Enum.Material): MeshPart
	local from = game:GetService("ServerStorage"):WaitForChild("Nature"):WaitForChild(name) :: Model
	local p = (from:FindFirstChild("Shape") :: MeshPart):Clone()
	p.Name, p.Anchored = name, true
	p.Color, p.Material = color, material
	p.CFrame = cf * CFrame.new(from:GetAttribute("Mid") :: Vector3)
	p.Parent = m
	return p
end

-- A round tub of stone with one tall plant in the middle and low ones round it.
local STONE = C(168, 158, 142)
local TALL, LOW = { "Hydrangea", "Delphinium", "Laurel", "Iris" }, { "Lavender", "Fern", "BluePoppy", "Lavender" }
local planted = 0
local function planter(m: Instance, cf: CFrame)
	planted += 1
	local k = planted % 4 + 1
	shape(m, "Planter", cf, STONE, Enum.Material.Limestone)
	small(rod(m, "Soil", cf * V(0, 1.7, 0), cf * V(0, 1.96, 0), 3.5, C(62, 48, 38), Enum.Material.Ground))
	Forest.put(m, TALL[k], cf * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, planted, 0), if k == 2 then 3.8 else 2.9)
	for i = 0, 4 do
		local a = (i + planted * 0.3) / 5 * math.pi * 2
		Forest.put(m, LOW[k], cf * CFrame.new(math.cos(a) * 1.2, 1.8, math.sin(a) * 1.2) * CFrame.Angles(0, a * 3, 0), 1.3 + (i % 2) * 0.25)
	end
end

-- The bones of every stall: counter in front, shelves at its back, a striped roof. Faces -Z; the keeper stands in the middle.
local function stall(m: Instance, cf: CFrame, data: Market.Stall, a: Color3, b: Color3): Model
	local s = group(m, data.title)
	local w = 15
	part(s, "Floor", V(w + 0.6, 0.22, 8.4), cf * CFrame.new(0, 0.11, 0), WALNUT, planks)
	for _, x in { -w / 2, w / 2 } do
		rod(s, "Post", cf * V(x, 0, -3.6), cf * V(x, 9.4, -3.6), 0.55, WALNUT, wood)
		rod(s, "Post", cf * V(x, 0, 3.6), cf * V(x, 11.6, 3.6), 0.55, WALNUT, wood)
		small(rod(s, "Beam", cf * V(x, 9.3, -4.4), cf * V(x, 11.6, 4), 0.44, WALNUT, wood))
		part(s, "Side", V(0.35, 3.4, 6.6), cf * CFrame.new(x, 1.7, 0), OAK, planks)
	end
	small(rod(s, "Beam", cf * V(-w / 2 - 0.6, 9.4, -3.6), cf * V(w / 2 + 0.6, 9.4, -3.6), 0.5, WALNUT, wood))
	part(s, "Front", V(w, 3.2, 0.4), cf * CFrame.new(0, 1.8, -3.5), a:Lerp(WALNUT, 0.35), planks)
	for i = -3, 3 do
		small(part(s, "Panel", V(1.7, 2.2, 0.12), cf * CFrame.new(i * 2.1, 1.8, -3.74), a:Lerp(OAK, 0.25), wood))
	end
	local counter = part(s, "Counter", V(w + 0.8, 0.34, 2.3), cf * CFrame.new(0, 3.55, -3.3), PALE, planks)
	counter.Reflectance = 0.04
	part(s, "Back", V(w, 11, 0.3), cf * CFrame.new(0, 5.6, 3.8), OAK, planks)
	-- Striped cloth, with scallops along its edge.
	for i = 0, 11 do
		local x = -w / 2 + (i + 0.5) * w / 12
		local tone = if i % 2 == 0 then a else b
		soft(part(s, "Awning", V(w / 12, 0.14, 10), cf * CFrame.new(x, 10.65, -0.7) * CFrame.Angles(math.rad(-15.5), 0, 0), tone, cloth))
		small(egg(s, "Flap", V(w / 12, 1.5, 0.12), cf * CFrame.new(x, 9.25, -5.52), tone, cloth))
	end
	Rooms.bulbs(s, cf * V(-w / 2, 8.8, -4.4), cf * V(w / 2, 8.8, -4.4), 0.7, 14)
	for _, x in { -4.6, 4.6 } do
		Rooms.hanging(s, cf * V(x, 10.2, -1.6), 1.3, 20, 0.15)
	end
	Build.sign(s, cf * CFrame.new(0, 12.3, -5) * CFrame.Angles(math.rad(-7), 0, 0), V(9.4, 2.3, 0.3), data.title, data.small)
	for _, x in { -3.6, 3.6 } do
		small(rod(s, "Post", cf * V(x, 9.4, -4.4), cf * V(x, 12.4, -4.8), 0.24, WALNUT, wood))
	end
	local call = small(part(s, "Order", V(1, 1, 1), cf * CFrame.new(0, 4.6, -4), LINEN, wood))
	call.Transparency = 1
	prompt(call, "Order", data.title, 13, "shop:" .. data.id)
	-- The keeper. The client moves its head and arms (Square.luau there).
	local from = game:GetService("ServerStorage"):FindFirstChild("Keepers")
	local body = from and from:FindFirstChild(data.keeper)
	if body then
		local keeper = body:Clone() :: Model
		-- The owl is small, so it stands on a crate.
		local up = if data.keeper == "Owl" then 1.6 else 0
		if up > 0 then
			part(s, "Crate", V(3, up, 2.4), cf * CFrame.new(0, 0.22 + up / 2, -0.6), OAK, planks)
		end
		keeper:PivotTo(cf * CFrame.new(0, 0.22 + up, -0.6))
		keeper:SetAttribute("Stall", data.id)
		keeper.Parent = s
		CollectionService:AddTag(keeper, "Keeper")
	end
	return s
end

local function shelves(s: Instance, cf: CFrame, w: number)
	for i = 0, 1 do
		small(part(s, "Shelf", V(w, 0.2, 1.3), cf * CFrame.new(0, 5.6 + i * 2.1, 3), WALNUT, wood))
	end
end

local function cafe(m: Instance, cf: CFrame, data: Market.Stall)
	local s = stall(m, cf, data, MOSS, CREAM)
	shelves(s, cf, 14)
	for i = 0, 10 do
		local x = -6 + i * 1.2
		Rooms.mug(s, cf * V(x, 5.7, 2.8 + (i % 2) * 0.3), ({ SEA, CREAM, RUST, OCHRE })[i % 4 + 1])
		small(rod(s, "Jar", cf * V(x, 7.8, 2.9), cf * V(x, 8.7, 2.9), 0.72, ({ CHOC, OCHRE, MOSS, C(96, 60, 38) })[i % 4 + 1], Enum.Material.Glass))
		small(rod(s, "Lid", cf * V(x, 8.7, 2.9), cf * V(x, 8.84, 2.9), 0.62, OAK, wood))
	end
	-- The machine: a copper body with an eagle's worth of polish, two groups, a wand and cups warming on top.
	local e = cf * CFrame.new(4.6, 3.72, -3)
	for _, p in {
		part(s, "Machine", V(4, 0.35, 1.9), e * CFrame.new(0, 0.25, 0), IRON, metal),
		part(s, "Machine", V(3.9, 1.15, 1), e * CFrame.new(0, 0.95, 0.45), COPPER, metal),
		part(s, "Machine", V(4.1, 0.75, 1.9), e * CFrame.new(0, 1.85, 0), COPPER, metal),
		rod(s, "Machine", e * V(-2.05, 2.2, 0), e * V(2.05, 2.2, 0), 1.2, COPPER, metal),
	} do
		p.Reflectance = 0.2
	end
	for _, x in { -1, 1 } do
		small(rod(s, "Group", e * V(x, 1.5, 0.05), e * V(x, 1.16, 0.05), 0.62, BRASS, metal)).Reflectance = 0.2
		small(rod(s, "Handle", e * V(x, 1.22, 0.2), e * V(x, 1.12, 1.4), 0.2, CHOC, wood))
		Rooms.mug(s, e * V(x, 0.44, 0.05), CREAM)
	end
	small(rod(s, "Wand", e * V(1.8, 1.7, 0.7), e * V(2.1, 0.7, 1), 0.1, BRASS, metal))
	small(rod(s, "Gauge", e * V(0, 1.9, -0.98), e * V(0, 1.9, -0.94), 0.5, CREAM, tile))
	for i = -3, 3 do
		small(rod(s, "Cup", e * V(i * 0.5, 2.75, 0), e * V(i * 0.5, 3.05, 0), 0.42, if i % 2 == 0 then CREAM else SEA, tile))
	end
	steam(small(part(s, "Spout", V(0.2, 0.2, 0.2), e * CFrame.new(1, 0.9, 0.05), COPPER, metal)), 0.2)
	-- Grinder, kettle, cake under glass, a jar for thanks.
	small(rod(s, "Grinder", cf * V(1.7, 3.72, -3), cf * V(1.7, 5, -3), 0.75, IRON, metal))
	small(rod(s, "Beans", cf * V(1.7, 5, -3), cf * V(1.7, 5.7, -3), 0.86, CHOC, Enum.Material.Glass)).Transparency = 0.2
	Rooms.kettle(s, cf * V(-1.6, 3.74, -2.9), COPPER)
	local cake = cf * CFrame.new(-4.4, 3.72, -3.2)
	small(rod(s, "Stand", cake * V(0, 0, 0), cake * V(0, 0.5, 0), 0.3, CREAM, tile))
	small(rod(s, "Stand", cake * V(0, 0.5, 0), cake * V(0, 0.6, 0), 2, CREAM, tile))
	small(rod(s, "Cake", cake * V(0, 0.6, 0), cake * V(0, 1.3, 0), 1.4, CHOC, Enum.Material.Sandstone))
	small(rod(s, "Cream", cake * V(0, 1.3, 0), cake * V(0, 1.42, 0), 1.42, CREAM, Enum.Material.SmoothPlastic))
	for i = 0, 5 do
		small(ball(s, "Berry", cake * V(math.cos(i) * 0.5, 1.5, math.sin(i) * 0.5), 0.22, C(140, 30, 40), Enum.Material.SmoothPlastic))
	end
	small(egg(s, "Dome", V(1.9, 2, 1.9), cake * CFrame.new(0, 1.05, 0), C(220, 230, 235), Enum.Material.Glass)).Transparency = 0.78
	chalk(s, cf * CFrame.new(-6.6, 6.6, -4) * CFrame.Angles(0, math.rad(8), 0), 2.6, 3, "Today", { "Cocoa  3", "Mint tea  3", "Honey latte  4" })
	for _, x in { -5, -1.7, 1.7, 5 } do
		Rooms.stool(s, cf * CFrame.new(x, 0, -6.4) * CFrame.Angles(0, math.pi, 0), if math.abs(x) > 2 then RUST else SEA)
	end
end

local function bakery(m: Instance, cf: CFrame, data: Market.Stall)
	local s = stall(m, cf, data, RUST, CREAM)
	shelves(s, cf * CFrame.new(-2.6, 0, 0), 8.6)
	for i = 0, 5 do
		small(egg(s, "Loaf", V(1.25, 0.8, 0.85), cf * CFrame.new(-6.2 + i * 1.4, 6.05, 3), if i % 2 == 0 then CRUST else DOUGH, Enum.Material.Sandstone))
		small(rod(s, "Baguette", cf * V(-6.4 + i * 1.4, 7.9, 3.2), cf * V(-5.6 + i * 1.4, 9.1, 3), 0.4, CRUST, Enum.Material.Sandstone))
	end
	-- The oven: brick, with a round mouth and a real fire.
	local o = cf * CFrame.new(5, 0.2, 2)
	local brick = Enum.Material.Brick
	part(s, "Oven", V(4.4, 3.4, 3.2), o * CFrame.new(0, 1.7, 0), C(126, 84, 68), brick)
	soft(egg(s, "Oven", V(4.4, 3.6, 3.2), o * CFrame.new(0, 3.5, 0), C(134, 92, 74), brick))
	rod(s, "Chimney", o * V(0, 4.6, 0.4), o * V(0, 12.8, 0.4), 1.1, C(118, 80, 66), brick)
	local mouth = small(egg(s, "Mouth", V(2.2, 1.9, 0.6), o * CFrame.new(0, 3.5, -1.5), C(24, 18, 18), Enum.Material.Slate))
	local ember = small(egg(s, "Ember", V(1.5, 0.7, 0.4), o * CFrame.new(0, 3.1, -1.66), C(255, 104, 40), Enum.Material.Neon))
	mouth.CastShadow = false
	local fire = Build.glow(ember, 18, 0.7, C(255, 158, 84))
	fire.Name = "OvenLight"
	small(rod(s, "Peel", o * V(-2.7, 0.2, -1), o * V(-2.7, 6.2, -0.6), 0.16, OAK, wood))
	small(part(s, "Peel", V(1.1, 1.5, 0.1), o * CFrame.new(-2.7, 6.8, -0.56), PALE, wood))
	-- What is on the counter: a glass case with three trays, a basket, a stack of rolls.
	local g = cf * CFrame.new(-3.6, 3.72, -3.3)
	for _, x in { -2.6, 2.6 } do
		small(part(s, "Case", V(0.12, 1.9, 1.7), g * CFrame.new(x, 0.95, 0), BRASS, metal))
	end
	small(part(s, "Case", V(5.3, 0.1, 1.8), g * CFrame.new(0, 1.92, 0), OAK, wood))
	small(part(s, "Glass", V(5.2, 1.8, 0.06), g * CFrame.new(0, 0.95, -0.85), C(220, 230, 235), Enum.Material.Glass)).Transparency = 0.8
	for row = 0, 1 do
		small(part(s, "Tray", V(5, 0.08, 1.4), g * CFrame.new(0, 0.12 + row * 0.95, 0), PALE, wood))
		for i = 0, 6 do
			local at = g * CFrame.new(-2.1 + i * 0.7, 0.2 + row * 0.95, (i % 2) * 0.4 - 0.2)
			if row == 0 then
				small(rod(s, "Tart", at.Position, at * V(0, 0.2, 0), 0.6, CRUST, Enum.Material.Sandstone))
				small(egg(s, "Berries", V(0.48, 0.24, 0.48), at * CFrame.new(0, 0.22, 0), if i % 2 == 0 then C(126, 26, 44) else C(74, 50, 110), Enum.Material.SmoothPlastic))
			else
				small(rod(s, "Cookie", at.Position, at * V(0, 0.12, 0), 0.62, if i % 3 == 0 then CHOC else CRUST, Enum.Material.Sandstone))
			end
		end
	end
	for i = 0, 5 do
		local up = if i > 3 then 0.44 else 0
		local at = cf * CFrame.new(2.4 + (i % 4) * 0.72 + (if i > 3 then 0.7 else 0), 3.98 + up, -3.3)
		local bun = small(egg(s, "Bun", V(0.78, 0.5, 0.78), at, DOUGH, Enum.Material.Sandstone))
		small(egg(s, "Glaze", V(0.54, 0.2, 0.54), at * CFrame.new(0, 0.2, 0), CREAM, Enum.Material.SmoothPlastic))
		if i == 5 then
			steam(bun, 0.3)
		end
	end
	for i = 0, 2 do -- flour
		soft(egg(s, "Sack", V(1.7, 2.1, 1.5), cf * CFrame.new(-6.2 + i * 1.5, 1.1, 2.4), LINEN, cloth))
	end
	chalk(s, cf * CFrame.new(6.6, 6.6, -4) * CFrame.Angles(0, math.rad(-8), 0), 2.6, 3, "Fresh", { "Oat cookie  2", "Cinnamon roll  3", "Berry tart  4" })
end

local function balloon(m: Instance, at: Vector3, to: Vector3, color: Color3)
	small(egg(m, "Balloon", V(1.7, 2.1, 1.7), CFrame.new(to), color, Enum.Material.SmoothPlastic)).Reflectance = 0.06
	small(rod(m, "String", at, to - V(0, 1, 0), 0.04, LINEN, cloth))
end

local function lights(m: Instance, cf: CFrame, data: Market.Stall)
	local s = stall(m, cf, data, C(64, 62, 104), C(188, 168, 128))
	shelves(s, cf, 14)
	-- Fireflies in jars.
	for row = 0, 1 do
		for i = 0, 7 do
			local at = cf * V(-6.1 + i * 1.74, 5.7 + row * 2.1, 2.9)
			small(rod(s, "Jar", at, at + V(0, 1.1, 0), 0.8, C(210, 226, 214), Enum.Material.Glass)).Transparency = 0.6
			small(rod(s, "Lid", at + V(0, 1.1, 0), at + V(0, 1.25, 0), 0.66, BRASS, metal))
			for k = 0, 1 do
				local fly = small(ball(s, "Bulb", at + V(k * 0.24 - 0.1, 0.35 + k * 0.4, 0.1 - k * 0.16), 0.15, if row == 0 then C(214, 220, 90) else C(255, 176, 84), Enum.Material.Neon))
				fly:SetAttribute("Beat", (i + k * 3) % 7)
				CollectionService:AddTag(fly, "Twinkle")
			end
		end
	end
	-- Paper lanterns under the roof and on the counter.
	for i, x in { -6.2, -2.4, 2.4, 6.2 } do
		local at = cf * V(x, 7.4, -2.4)
		small(rod(s, "Cord", at + V(0, 2.8, 0), at + V(0, 0.7, 0), 0.05, IRON, cloth))
		small(egg(s, "Paper", V(1.4, 1.5, 1.4), CFrame.new(at), ({ C(226, 150, 84), C(196, 110, 92), C(214, 170, 96), C(150, 122, 176) })[i], Enum.Material.SmoothPlastic)).Transparency = 0.08
	end
	for i = 0, 2 do
		local at = cf * CFrame.new(-5.6 + i * 1.7, 3.74, -3.2)
		small(part(s, "Lantern", V(1, 1.3, 1), at * CFrame.new(0, 0.7, 0), C(222, 164, 104), Enum.Material.SmoothPlastic)).Transparency = 0.1
		for _, y in { 0.05, 1.36 } do
			small(part(s, "Lantern", V(1.1, 0.1, 1.1), at * CFrame.new(0, y, 0), OAK, wood))
		end
	end
	-- A globe of the sky, and balloons tied to the corner.
	small(rod(s, "Globe", cf * V(5, 3.72, -3.2), cf * V(5, 4.1, -3.2), 0.8, BRASS, metal))
	small(ball(s, "Globe", cf * V(5, 4.9, -3.2), 1.6, C(34, 40, 78), Enum.Material.Glass)).Reflectance = 0.1
	for i = 0, 6 do
		small(ball(s, "Star", cf * V(5 + math.cos(i * 1.7) * 0.74, 4.9 + math.sin(i * 2.3) * 0.5, -3.2 - math.abs(math.sin(i * 1.7)) * 0.6), 0.09, C(255, 230, 170), Enum.Material.Neon))
	end
	local knot = cf * V(8.6, 3.4, -4)
	rod(s, "Bollard", cf * V(8.6, 0, -4), knot, 0.4, WALNUT, wood)
	for i, c in { C(190, 78, 60), C(206, 154, 76), C(84, 120, 126), C(140, 96, 140), C(206, 194, 172) } do
		balloon(s, knot, knot + V(math.cos(i * 1.26) * 1.7, 5.4 + i % 3 * 1.3, math.sin(i * 1.26) * 1.7), c)
	end
	chalk(s, cf * CFrame.new(0, 1.9, -4.1) * CFrame.Angles(math.rad(4), 0, 0), 4.2, 2.3, "Take one home", { "Lanterns  5", "Balloons  5" })
end

-- Two settles face each other under a beam with lanterns and ferns.
local function arbour(m: Instance, cf: CFrame, random: Random)
	for _, side in { -1, 1 } do
		Settle(m, cf * CFrame.new(0, 0, side * 5) * CFrame.Angles(0, if side < 0 then math.pi else 0, 0), random, { left = MOSS, right = if side < 0 then RUST else OCHRE })
	end
	Forest.put(m, "Trough", cf, 1.5)
	for i = -1, 1 do
		Forest.put(m, "Fern", cf * CFrame.new(i * 0.9, 1, 0) * CFrame.Angles(0, i * 2, 0), 1.7)
	end
	for _, x in { -8.4, 8.4 } do
		rod(m, "Post", cf * V(x, 0, 0), cf * V(x, 11, 0), 0.5, WALNUT, wood)
		small(rod(m, "Brace", cf * V(x, 9, 0), cf * V(x * 0.78, 10.9, 0), 0.32, WALNUT, wood))
	end
	small(rod(m, "Beam", cf * V(-9, 11, 0), cf * V(9, 11, 0), 0.5, WALNUT, wood))
	for i = -3, 3 do
		Forest.put(m, "Fern", cf * CFrame.new(i * 2.5, 10.9, 0), 1.5)
	end
	for _, x in { -5, 0, 5 } do
		Rooms.hanging(m, cf * V(x, 10.8, 0), 2, 20, 0.18)
	end
end

-- Eight tiles in a bow; the client plays a bell when a foot lands on one.
local BELLS = { 0, 2, 4, 7, 9, 12, 14, 16 }
local function stage(m: Instance, cf: CFrame)
	rod(m, "Stage", cf * V(0, 0, 0), cf * V(0, 0.5, 0), 17.4, WALNUT, planks)
	small(rod(m, "Stage", cf * V(0, 0.42, 0), cf * V(0, 0.54, 0), 16.6, OAK, planks))
	for i = 0, 7 do
		local a = math.rad(-90 + (i - 3.5) * 25)
		local at = CFrame.lookAt((cf * CFrame.new(math.cos(a) * -6, 0.6, math.sin(a) * -6 - 1.4)).Position, cf * V(0, 0.6, -1.4))
		local hue = Color3.fromHSV((0.02 + i * 0.115) % 1, 0.52, 0.9)
		small(part(m, "Rim", V(2.6, 0.14, 3.7), at * CFrame.new(0, -0.02, 0), BRASS, metal))
		local key = small(part(m, "Chime", V(2.3, 0.2, 3.4), at * CFrame.new(0, 0.05, 0), hue:Lerp(WALNUT, 0.45), Enum.Material.SmoothPlastic))
		key:SetAttribute("Pitch", 2 ^ ((BELLS[i + 1] - 5) / 12))
		key:SetAttribute("Bright", hue)
		CollectionService:AddTag(key, "Chime")
	end
	-- A backdrop: two posts, drapes and a rain of bulbs.
	for _, x in { -8.6, 8.6 } do
		rod(m, "Post", cf * V(x, 0, 7), cf * V(x, 12, 7), 0.6, WALNUT, wood)
		for i = 0, 4 do
			small(egg(m, "Drape", V(0.9, 11.6, 0.6), cf * CFrame.new(x * (1 - i * 0.085), 6, 7.3 + (i % 2) * 0.2), PLUM, cloth))
		end
	end
	small(rod(m, "Beam", cf * V(-9.4, 12, 7), cf * V(9.4, 12, 7), 0.6, WALNUT, wood))
	for i = 0, 7 do
		small(egg(m, "Swag", V(2.7, 1.9, 0.5), cf * CFrame.new(-8.4 + i * 2.4, 11.2, 7.2), PLUM, cloth))
	end
	for i = 0, 6 do
		local top = cf * V(-5.1 + i * 1.7, 11.7, 7.3)
		Rooms.bulbs(m, top, top - V(0, 5 + (i * 3 % 4) * 1.1, 0), 0, 6)
	end
	Build.sign(m, cf * CFrame.new(0, 13.4, 6.9), V(9, 2, 0.3), "Dance a song", "Every tile is a bell")
	for _, x in { -7.8, 7.8 } do -- fire bowls
		local at = cf * CFrame.new(x * 1.28, 0, 2)
		small(rod(m, "Bowl", at.Position, at * V(0, 2.2, 0), 0.4, IRON, metal))
		small(egg(m, "Bowl", V(2.2, 1.1, 2.2), at * CFrame.new(0, 2.4, 0), IRON, metal))
		local ember = small(egg(m, "Ember", V(1.6, 0.5, 1.6), at * CFrame.new(0, 2.8, 0), C(255, 116, 46), Enum.Material.Neon))
		local fire = Instance.new("Fire")
		fire.Size, fire.Heat = 3.4, 5
		fire.Color, fire.SecondaryColor = C(255, 164, 82), C(214, 70, 34)
		fire.Parent = ember
		Build.glow(ember, 20, 0.5, C(255, 158, 84))
	end
	-- Sofas and cushions for whoever listens.
	Rooms.rug(m, cf * CFrame.new(0, 0, -11.4), 14, 3.6, PLUM, OCHRE)
	for i = -2, 2 do
		local at = cf * CFrame.new(i * 2.9, 0.42, -11.6 + math.abs(i) * 0.3)
		Rooms.cushion(m, at, V(2, 0.55, 2), ({ RUST, OCHRE, SEA, MOSS, PLUM })[i + 3])
		Build.seat(m, "Sit", at * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, math.pi, 0), V(1.8, 0.2, 1.8))
	end
end

-- A fountain of pale stone: water runs from bowl to bowl into the basin, and its wide rim is a bench.
local STREAM = "rbxassetid://1190623231"
local function pour(holder: BasePart, mid: CFrame, count: number, turn: number, r: number, top: number, out: number, low: number, wide: number)
	for i = 0, count - 1 do
		local way = (mid * CFrame.Angles(0, (i + turn) / count * math.pi * 2, 0)).LookVector
		local from, to = mid.Position + way * r + V(0, top, 0), mid.Position + way * out + V(0, low, 0)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = holder, holder
		a.WorldCFrame = CFrame.lookAlong(from, way) * CFrame.Angles(0, math.rad(90), 0) -- X points outward
		b.WorldCFrame = CFrame.lookAlong(to, -Vector3.yAxis, way) * CFrame.Angles(0, math.rad(90), 0) -- and down
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a, b
		beam.CurveSize0, beam.CurveSize1 = (out - r) * 0.9, (top - low) * 0.5
		beam.Width0, beam.Width1 = wide, wide * 0.8
		beam.Segments, beam.FaceCamera = 8, true
		beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = STREAM, Enum.TextureMode.Static, 6, 0.9
		beam.Color = ColorSequence.new(C(206, 214, 216))
		beam.LightInfluence, beam.LightEmission = 1, 0
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.2, 0.6), NumberSequenceKeypoint.new(1, 0.75) })
		beam.Parent = holder
	end
end
local function pool(m: Instance, cf: CFrame)
	shape(m, "Fountain", cf, STONE, Enum.Material.Limestone)
	small(rod(m, "Bed", cf * V(0, 0.1, 0), cf * V(0, 0.5, 0), 11.1, C(150, 152, 140), Enum.Material.Pebble))
	local water: BasePart = nil :: any
	for _, w in { { 1.66, 11.2 }, { 4.84, 5.8 }, { 7.04, 2.9 } } do -- the basin and the two bowls
		water = small(rod(m, "Water", cf * V(0, w[1] - 0.1, 0), cf * V(0, w[1], 0), w[2], C(128, 168, 166), Enum.Material.Glass))
		water.Transparency, water.Reflectance = 0.55, 0.12
	end
	for i = 1, 9 do -- what others wished with
		local p = cf * V(math.cos(i * 2.4) * (2.6 + i % 3), 0.5, math.sin(i * 2.4) * (2.6 + i % 3))
		small(rod(m, "Coin", p, p + V(0, 0.05, 0), 0.4, BRASS, metal))
	end
	pour(water, cf, 14, 0, 3.16, 4.97, 3.75, 1.6, 0.6)
	pour(water, cf, 8, 0.5, 1.66, 7.13, 2.1, 4.8, 0.45)
	-- Where it falls in, the water is white and moves.
	local foam = small(rod(m, "Foam", cf * V(0, 1.66, 0), cf * V(0, 1.7, 0), 7.8, CREAM, Enum.Material.SmoothPlastic))
	foam.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Orientation = "rbxassetid://534953301", Enum.ParticleOrientation.VelocityPerpendicular
	e.Shape, e.ShapeStyle, e.ShapePartial = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Surface, 1
	e.EmissionDirection = Enum.NormalId.Right -- the axis of a rod is X
	e.Rate, e.Lifetime, e.Speed = 14, NumberRange.new(1, 1.8), NumberRange.new(0.03, 0.05)
	e.Size = NumberSequence.new(0.5, 1.7)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Rotation, e.Color, e.LightInfluence = NumberRange.new(0, 360), ColorSequence.new(C(240, 238, 234)), 1
	e.Parent = foam
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.Looped, s.Playing = "rbxassetid://9118187543", 0.16, 1.25, true, true
	s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 7, 46
	s.Parent = foam
	Build.glow(foam, 15, 0.45, C(255, 204, 138))
	for i = 0, 5 do
		Build.seat(m, "Sit", cf * CFrame.Angles(0, (i + 0.5) / 6 * math.pi * 2, 0) * CFrame.new(0, 2.2, -6.15), V(2.2, 0.2, 1.2))
	end
	local call = small(part(m, "Wish", V(1, 1, 1), cf * CFrame.new(0, 7.4, 0), CREAM, wood))
	call.Transparency = 1
	prompt(call, "Make a wish", "The wishing fountain", 13, "wish")
end

-- A board that stands up between two stools. The rules are in FourRules, the playing in Four.luau.
local function four(m: Instance, cf: CFrame, n: number)
	local g = group(m, "Four" .. n)
	Rooms.rug(g, cf, 9, 7, if n == 1 then SEA else RUST, LINEN)
	Rooms.tableAt(g, cf, 4.6, 2.5, OAK)
	local step = 0.62
	small(part(g, "Foot", V(5, 0.3, 0.9), cf * CFrame.new(0, 2.78, 0), WALNUT, wood))
	for i = 0, 7 do
		small(part(g, "Slat", V(0.07, step * 6 + 0.1, 0.34), cf * CFrame.new((i - 3.5) * step, 2.93 + step * 3, 0), BRASS, wood))
	end
	for _, z in { -0.15, 0.15 } do
		for r = 0, 6 do
			small(part(g, "Slat", V(step * 7, 0.06, 0.05), cf * CFrame.new(0, 2.95 + r * step, z), WALNUT, wood))
		end
	end
	for c = 1, 7 do
		local key = small(part(g, "Column", V(step - 0.04, step * 6 + 1, 0.9), cf * CFrame.new((c - 4) * step, 3.4 + step * 3, 0), C(255, 214, 150), Enum.Material.Neon))
		key.Transparency, key.CanQuery = 1, true
		key:SetAttribute("Column", c)
		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 16
		click.Parent = key
	end
	for i, z in { -3.4, 3.4 } do
		local at = cf * CFrame.new(0, 0, z) * CFrame.Angles(0, if z < 0 then math.pi else 0, 0)
		part(g, "Stool", V(2.9, 0.24, 1.7), at * CFrame.new(0, 1.42, 0), OAK, wood).CanTouch = false
		small(part(g, "Cushion", V(2.7, 0.26, 1.5), at * CFrame.new(0, 1.67, 0), if i == 1 then RUST else OCHRE, Enum.Material.SmoothPlastic))
		for _, x in { -1.1, 1.1 } do
			small(part(g, "Leg", V(0.24, 1.36, 1.4), at * CFrame.new(x, 0.68, 0), WALNUT, wood))
		end
		Build.seat(g, "Sit", at * CFrame.new(0, 1.9, 0), V(1.8, 0.2, 1.5))
		for _, s in g:GetChildren() do
			if s:IsA("Seat") and s.Name == "Sit" then
				s.Name = "Player" .. i
			end
		end
	end
	local words = Instance.new("BillboardGui")
	words.Name = "Words"
	words.Size, words.StudsOffsetWorldSpace = UDim2.fromScale(9, 1.1), V(0, 4.9, 0)
	words.MaxDistance, words.LightInfluence = 34, 0
	words.Adornee = g:FindFirstChild("Foot") :: BasePart
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Size, l.TextScaled = 1, UDim2.fromScale(1, 1), true
	l.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json")
	l.TextColor3, l.TextStrokeColor3, l.TextStrokeTransparency = C(255, 236, 206), C(20, 16, 20), 0.4
	l.Text = "Four in a row: sit down to play"
	l.Parent = words
	words.Parent = g
	g:SetAttribute("Frame", cf)
	CollectionService:AddTag(g, "Four")
end

-- A line down to the land. Hands hold it at "From" and let go at "To".
local function line(m: Instance, base: Vector3, l: Plan.Line, name: string)
	local from = base + V(l.from[1], l.from[2], l.from[3])
	local ground = Build.ground(base.X + l.x, base.Z + l.z)
	local to = ground + V(0, 8, 0)
	local flat = V(to.X - from.X, 0, to.Z - from.Z).Unit
	local across = V(-flat.Z, 0, flat.X)
	local g = group(m, "Line")
	small(rod(g, "Cable", from - flat * 1.5 + V(0, 0.4, 0), to + flat * 3 + V(0, 0.4, 0), 0.16, IRON, metal))
	for _, s in { -1, 1 } do
		-- Two posts with a beam at the top, and a leaning pair at the bottom.
		local foot = from - flat * 1.5 + across * s * 2.4
		rod(g, "Post", foot - V(0, 8.4, 0), foot + V(0, 1.2, 0), 0.5, WALNUT, wood)
		rod(g, "Post", ground + flat * 3.4 + across * s * 2.6 - V(0, 1.6, 0), to + flat * 3 + across * s * 0.3 + V(0, 0.9, 0), 0.6, WALNUT, wood)
	end
	small(rod(g, "Beam", from - flat * 1.5 - across * 3 + V(0, 0.6, 0), from - flat * 1.5 + across * 3 + V(0, 0.6, 0), 0.5, WALNUT, wood))
	Rooms.hanging(g, from - flat * 1.5 + across * 1.7 + V(0, 0.4, 0), 1.2, 18, 0.18)
	small(rod(g, "Pulley", from + across * 0.12, from + across * 0.12 + V(0, 0.8, 0), 0.24, BRASS, metal))
	small(rod(g, "Bar", from - across * 1.1, from + across * 1.1, 0.2, BRASS, metal))
	for i = 1, 9 do -- hay to land in
		small(egg(g, "Hay", V(3.2, 1, 2.6), CFrame.new(Build.ground(ground.X - flat.X * 2 + math.cos(i * 2.4) * i * 0.4, ground.Z - flat.Z * 2 + math.sin(i * 2.4) * i * 0.4) + V(0, 0.2, 0)) * CFrame.Angles(0, i, 0), C(176, 146, 84), Enum.Material.Grass))
	end
	local call = small(part(g, "Grip", V(1, 1, 1), CFrame.new(from - flat * 2.5 - V(0, 4.5, 0)), LINEN, wood))
	call.Transparency = 1
	call:SetAttribute("From", from)
	call:SetAttribute("To", to)
	CollectionService:AddTag(call, "ZipLine")
	prompt(call, "Ride down", name, 9, "zip")
end

-- A small tree in a tub of flowers. The bench round it seats eight.
local function grove(m: Instance, cf: CFrame, name: string, random: Random)
	for i = 0, 9 do
		local at = cf * CFrame.Angles(0, i / 10 * math.pi * 2, 0)
		part(m, "Tub", V(2.2, 1.9, 0.4), at * CFrame.new(0, 0.95, -3.1), WALNUT:Lerp(OAK, (i % 3) / 4), planks)
		small(part(m, "Leg", V(0.3, 1.6, 1.1), at * CFrame.new(0, 0.8, -4.2), WALNUT, wood))
		if i % 5 ~= 4 then
			Build.seat(m, "Sit", at * CFrame.new(0, 1.92, -4.1), V(1.9, 0.2, 1.4))
		end
	end
	-- The seat is a ring of slats with a finger of air between them, so none lies in the next one; a rail carries their ends.
	for i = 0, 29 do
		part(m, "Bench", V(0.66, 0.24, 1.5), cf * CFrame.Angles(0, i / 30 * math.pi * 2, 0) * CFrame.new(0, 1.7, -4.1), OAK:Lerp(WALNUT, (i * 7 % 5) * 0.07), wood).CanTouch = false
	end
	for i = 0, 14 do
		local a, b = i / 15 * math.pi * 2, (i + 1) / 15 * math.pi * 2
		small(rod(m, "Rail", cf * V(math.sin(a) * 4.7, 1.46, math.cos(a) * 4.7), cf * V(math.sin(b) * 4.7, 1.46, math.cos(b) * 4.7), 0.24, WALNUT, wood))
	end
	small(rod(m, "Earth", cf * V(0, 1.3, 0), cf * V(0, 1.7, 0), 6, C(66, 50, 40), Enum.Material.Ground))
	local tree = Forest.put(m, "BeechSlim", cf * CFrame.new(0, 1.2, 0), 16)
	Forest.tint(tree, if name == "BeechSlim" then C(170, 236, 120) else C(255, 206, 104))
	for i = 0, 6 do
		local a = i * 0.9
		Forest.put(m, ({ "Tulip", "Lavender", "Cosmos", "Iris" })[i % 4 + 1], cf * CFrame.new(math.cos(a) * 2.1, 1.6, math.sin(a) * 2.1) * CFrame.Angles(0, a * 3, 0), random:NextNumber(1.5, 2.1))
	end
	Rooms.hanging(m, cf * V(1.6, 9, 1.2), 2, 20, 0.2)
	Rooms.hanging(m, cf * V(-1.8, 9.6, -0.8), 3, 20, 0.2)
end

-- Two swings under a frame that wisteria has grown over. They hang on rods and really swing.
local function bower(m: Instance, cf: CFrame, random: Random, bare: boolean?)
	for _, x in { -6, 6 } do
		for _, z in { -2, 2 } do
			rod(m, "Post", cf * V(x, 0, z), cf * V(x, 10.6, z), 0.55, WALNUT, wood)
		end
		small(rod(m, "Beam", cf * V(x, 10.4, -3), cf * V(x, 10.4, 3), 0.5, WALNUT, wood))
	end
	for _, z in { -2, 2 } do
		small(rod(m, "Beam", cf * V(-7.4, 10.8, z), cf * V(7.4, 10.8, z), 0.5, WALNUT, wood))
	end
	for i = -4, 4 do
		small(part(m, "Lath", V(0.3, 0.4, 6.4), cf * CFrame.new(i * 1.7, 11.2, 0), OAK, wood))
	end
	local bar = rod(m, "Bar", cf * V(-6, 10.2, 0), cf * V(6, 10.2, 0), 0.4, WALNUT, wood)
	for _, x in { -2.9, 2.9 } do
		local s = Instance.new("Seat")
		s.Name, s.Size, s.Color, s.Material = "SwingSeat", V(3.4, 0.3, 1.7), OAK, wood
		s.CFrame = cf * CFrame.new(x, 2.4, 0)
		s.Parent = m
		CollectionService:AddTag(s, "Swing")
		for _, side in { -1.5, 1.5 } do
			local low, high = Instance.new("Attachment"), Instance.new("Attachment")
			low.Position = V(side, 0.15, 0)
			low.Parent = s
			high.Parent = bar
			high.WorldPosition = cf * V(x + side, 10, 0)
			local rope = Instance.new("RodConstraint")
			rope.Attachment0, rope.Attachment1 = high, low
			rope.Length = (high.WorldPosition - low.WorldPosition).Magnitude
			rope.Visible, rope.Thickness, rope.Color = true, 0.14, BrickColor.new("Brown")
			rope.Parent = s
		end
	end
	for i = 0, 15 do
		Forest.wisteria(m, cf * V(-7 + (i % 8) * 2, 10.9, if i < 8 then -2.6 else 2.6), random:NextNumber(1.8, 3.4), random)
	end
	for i = -3, 3 do
		Forest.put(m, "Laurel", cf * CFrame.new(i * 2.1, 11, random:NextNumber(-1.5, 1.5)) * CFrame.Angles(0, i, 0), 2.3)
	end
	for _, x in if bare then {} else { -6, 6 } do
		Forest.put(m, "Hydrangea", cf * CFrame.new(x * 1.2, -0.7, 0), 3)
	end
	Rooms.bulbs(m, cf * V(-7, 10.2, -2.2), cf * V(7, 10.2, -2.2), 1.2, 14)
end

-- Cloth on two posts that one person really lies in: it hangs on a hinge and rocks (Move.luau), and whoever is in it
-- stretches out (client Square.luau). The head is at -X.
local LOWEST, AXIS = 1.5, 1.5 + 3.62 -- the lowest point of the cloth, and the line it turns about
local function hammock(m: Instance, cf: CFrame, color: Color3)
	local post: BasePart
	for _, s in { -1, 1 } do
		post = rod(m, "Post", cf * V(s * 5.7, -1.2, 0), cf * V(s * 6.05, 6.3, 0), 0.62, WALNUT, wood)
		small(rod(m, "Bind", cf * V(s * 5.97, AXIS - 0.2, 0), cf * V(s * 5.99, AXIS + 0.2, 0), 0.72, C(206, 184, 148), Enum.Material.SmoothPlastic))
		small(ball(m, "Knob", cf * V(s * 6.06, 6.35, 0), 0.78, OAK, wood))
	end
	local seat = Instance.new("Seat")
	seat.Name, seat.Size, seat.Transparency, seat.CanCollide = "Hammock", V(1.8, 0.2, 1.4), 1, false
	local lean = math.rad(26) -- how far the back is raised from lying flat
	local up = cf:VectorToWorldSpace(V(-math.cos(lean), math.sin(lean), 0))
	local side = cf:VectorToWorldSpace(V(0, 0, 1))
	seat.CFrame = CFrame.fromMatrix(cf * V(0.55, LOWEST + 0.66, 0), side, up)
	seat.Parent = m
	CollectionService:AddTag(seat, "Swing")
	CollectionService:AddTag(seat, "Hammock")
	local hang = cf * CFrame.new(0, LOWEST, 0)
	local rest = small(part(m, "Cushion", V(0.9, 0.42, 1.5), hang * CFrame.new(-2.95, 1.2, 0) * CFrame.Angles(0, 0, math.rad(-38)), CREAM:Lerp(color, 0.25), cloth))
	for _, p in { shape(m, "HammockA", hang, color:Lerp(C(255, 244, 220), 0.12), cloth), shape(m, "HammockB", hang, C(226, 214, 190), cloth), shape(m, "HammockRopes", hang, C(206, 184, 148), Enum.Material.SmoothPlastic), rest } :: { any } do
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = seat, p, p
		p.Anchored = false
	end
	local axis = cf * CFrame.new(0, AXIS, 0)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = post, seat
	a.WorldCFrame, b.WorldCFrame = axis, axis
	local hinge = Instance.new("HingeConstraint")
	hinge.Attachment0, hinge.Attachment1 = a, b
	hinge.LimitsEnabled, hinge.LowerAngle, hinge.UpperAngle, hinge.Restitution = true, -30, 30, 0.1
	hinge.Parent = seat
	local call = prompt(seat, "Lie down", "Hammock", 9, "lie")
	call.UIOffset = Vector2.new(0, -20)
end

local function flowerCart(m: Instance, cf: CFrame, random: Random)
	part(m, "Bed", V(8, 0.3, 4), cf * CFrame.new(0, 2.4, 0), OAK, planks)
	for _, z in { -2, 2 } do
		part(m, "Side", V(8, 0.9, 0.2), cf * CFrame.new(0, 2.9, z), WALNUT, planks)
	end
	for _, z in { -2.4, 2.4 } do
		small(rod(m, "Wheel", cf * V(-1.8, 1.6, z - 0.14), cf * V(-1.8, 1.6, z + 0.14), 3.2, WALNUT, wood))
		small(rod(m, "Wheel", cf * V(-1.8, 1.6, z - 0.2), cf * V(-1.8, 1.6, z + 0.2), 0.7, BRASS, metal))
		small(rod(m, "Shaft", cf * V(4, 2.4, z * 0.7), cf * V(7, 1.9, z * 0.7), 0.3, WALNUT, wood))
		rod(m, "Leg", cf * V(3.4, 0, z * 0.7), cf * V(3.4, 2.4, z * 0.7), 0.34, WALNUT, wood)
	end
	for i, name in { "Tulip", "Rose", "Lavender", "Iris", "Delphinium", "Lily", "BluePoppy", "Cosmos", "Hydrangea", "Bellflower" } do
		local at = cf * CFrame.new(-3.3 + (i - 1) % 5 * 1.65, 2.55, if i <= 5 then -1 else 1)
		small(rod(m, "Bucket", at.Position, at * V(0, 1.1, 0), 1.3, ({ C(150, 156, 158), SEA, LINEN })[i % 3 + 1], metal))
		Forest.put(m, name, at * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, i, 0), if name == "Delphinium" then 3.2 else random:NextNumber(1.9, 2.4))
	end
	Build.sign(m, cf * CFrame.new(0, 7.6, 0), V(6.4, 1.8, 0.3), "Fresh from the garden", "Smell as many as you like")
	for _, x in { -3, 3 } do
		small(rod(m, "Post", cf * V(x, 2.4, 0), cf * V(x, 8.4, 0), 0.3, WALNUT, wood))
	end
end

local function telescope(m: Instance, cf: CFrame)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2
		rod(m, "Leg", cf * V(math.cos(a) * 1.5, 0, math.sin(a) * 1.5), cf * V(0, 4, 0), 0.26, WALNUT, wood)
	end
	small(ball(m, "Joint", cf * V(0, 4.1, 0), 0.7, BRASS, metal))
	small(rod(m, "Tube", cf * V(0, 3.7, 1.8), cf * V(0, 5.3, -3), 0.8, C(58, 44, 40), Enum.Material.Leather))
	small(rod(m, "Tube", cf * V(0, 5.2, -2.7), cf * V(0, 5.36, -3.2), 1, BRASS, metal))
	small(rod(m, "Tube", cf * V(0, 3.5, 2.4), cf * V(0, 3.75, 1.7), 0.5, BRASS, metal))
end

-- base: the foot of the tree.
function Square.build(parent: Instance, base: Vector3)
	local m = group(parent, "Market")
	local random = Random.new(31)
	local ring = Plan.Ring
	local function spot(degrees: number, r: number): CFrame -- on the boards, looking away from the trunk
		local a = math.rad(degrees)
		local out = V(math.cos(a), 0, math.sin(a))
		local at = base + out * r + V(0, ring.y, 0)
		return CFrame.lookAt(at, at + out)
	end
	local rim = group(m, "Rim")
	local builders = { cafe = cafe, bakery = bakery, lights = lights }
	for _, data in Market.Stalls do
		builders[data.id](m, spot(data.angle, 30.6), data)
	end

	-- The terrace is for sitting: a fire in the middle, and settles at the rail that look out into the evening.
	local terrace = group(m, "Terrace")
	hearth(group(m, "Hearth"), spot(84, 58), random)
	for i, t in { { 62, 75.5, SEA }, { 84, 77, RUST }, { 106, 75.5, SEA }, { 174, 75.5, MOSS } } :: { any } do
		outlook(terrace, spot(t[1], t[2]), random, t[3])
	end
	arbour(group(m, "Arbour"), spot(156, 55), random)
	stage(group(m, "Stage"), spot(228, 64) * CFrame.Angles(0, math.pi, 0))
	pool(group(m, "Pool"), spot(12, 50))
	four(m, spot(-46, 58) * CFrame.Angles(0, math.rad(90), 0), 1)
	four(m, spot(-72, 61) * CFrame.Angles(0, math.rad(90), 0), 2)

	-- Trees in round tubs, each with a bench all the way round it.
	for i, t in { { 133, 70, "Gold" }, { 141, 46, "BeechSlim" }, { 30, 64, "Gold" }, { -38, 70, "BeechSlim" }, { 204, 62, "BeechSlim" }, { 247, 70, "BeechSlim" }, { 165, 70, "BeechSlim" } } :: { any } do
		grove(group(m, "Grove"), spot(t[1], t[2]), t[3], random)
	end
	-- Swings under wisteria, hammocks and a telescope, along the quiet edge.
	bower(group(m, "Bower"), spot(-6, 71), random)
	bower(group(m, "Bower"), spot(150, 73), random)
	hammock(group(m, "Hammock"), spot(-54, 74), SEA)
	hammock(group(m, "Hammock"), spot(-78, 75), RUST)
	flowerCart(group(m, "Flower cart"), spot(212, 74), random)
	telescope(group(m, "Telescope"), spot(-64, 76.5))
	-- Wisteria hangs from the rim, so the square looks like a garden from below too.
	for i = 0, 71 do
		local a = i * 5 + random:NextNumber(-1.4, 1.4)
		if math.abs((a - math.deg(Plan.Lift.angle) + 180) % 360 - 180) > 6 then
			Forest.wisteria(rim, spot(a, ring.outer - 0.9) * V(0, -0.7, 0), random:NextNumber(2.4, 5.4), random)
		end
	end

	-- Flowers and lamps mark both sides of the lane to every bridge.
	local edge = group(m, "Lanes")
	for _, h in Plan.Houses do
		local a = math.deg(h.angle)
		for _, side in { -1, 1 } do
			local lamp = spot(a + side * 5, 78.4)
			rod(edge, "Post", lamp.Position, lamp * V(0, 13, 0), 0.5, WALNUT, wood)
			small(rod(edge, "Arm", lamp * V(0, 12, 0), lamp * V(0, 12.4, 2.4), 0.3, WALNUT, wood))
			Rooms.hanging(edge, lamp * V(0, 12.4, 2.3), 1.3, 24, 0.16)
			Rooms.bulbs(edge, lamp * V(0, 12.8, 0), spot(a + side * 9, Plan.girth(ring.y + 20) - 1) * V(0, 21, 0), 6, 22)
			for _, r in { 54, 68 } do
				planter(edge, spot(a + side * 330 / r, r))
			end
		end
		Build.sign(edge, spot(a, 80.6) * CFrame.new(0, 10.4, 0), V(7, 1.9, 0.3), ({ Hearth = "The hearth", Tea = "Tea room", Books = "Story room", Dream = "Dream room", Lookout = "Fairy court" })[h.name] or h.name, "over the bridge")
		for _, x in { -2.9, 2.9 } do
			rod(edge, "Post", spot(a, 80.6) * V(x * 1.25, 0, 0), spot(a, 80.6) * V(x * 1.25, 11.6, 0), 0.42, WALNUT, wood)
		end
	end
	-- Garlands of bulbs from lamp to lamp, all the way round.
	for i, h in Plan.Houses do
		local from, to = math.deg(h.angle) + 5, math.deg(Plan.Houses[i % 5 + 1].angle) - 5
		to += if to < from then 360 else 0
		local last = spot(from, 78.4) * V(0, 12.8, 0)
		for k = 1, 3 do
			local a = from + (to - from) * k / 3
			local next_ = spot(a, 78.4) * V(0, 12.8, 0)
			if k < 3 then
				local foot = spot(a, 78.4)
				rod(edge, "Post", foot.Position, next_ + V(0, 0.4, 0), 0.5, WALNUT, wood)
				small(ball(edge, "Knob", next_ + V(0, 0.6, 0), 0.7, BRASS, metal))
				-- A basket of flowers on every post, at the height of the eyes.
				small(egg(edge, "Basket", V(2, 1.3, 2), foot * CFrame.new(0, 7, 1.1), C(150, 112, 74), cloth))
				Forest.put(edge, if k == 1 then "Hydrangea" else "Bellflower", foot * CFrame.new(0, 7.2, 1.1), 1.9)
				Forest.wisteria(edge, foot * V(0, 7, 1.7), 1.7, random)
			end
			Rooms.bulbs(edge, last, next_, 1.7, 13)
			last = next_
		end
	end
	-- What there is to do, at the top of the stairs.
	local board = spot(-46, 28) * CFrame.Angles(0, math.rad(-20), 0)
	for _, x in { -3.6, 3.6 } do
		rod(m, "Post", board * V(x, 0, 0.3), board * V(x, 8, 0.3), 0.46, WALNUT, wood)
	end
	chalk(m, board * CFrame.new(0, 5, 0), 6.6, 5, "Welcome to the square", { "Find golden acorns, spend them here", "Make a wish every day", "Raise a cup with a friend", "Visit ten places, fill your book" })

	line(m, base, Plan.Lines[1], "The line to the fire")
	line(m, base, Plan.Lines[2], "The line to Santa's clearing")
end

return Square
