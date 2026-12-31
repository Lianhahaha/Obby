--!strict
-- Furniture, and five rooms made of it. Every room has one thing you look at first, seats that face each other round a rug,
-- light at three heights, and a clear way in from the door.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)

local Rooms = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg = Build.part, Build.rod, Build.ball, Build.egg
local OAK, WALNUT, PINE = C(150, 122, 94), C(92, 72, 58), C(182, 154, 122)
local LINEN, WOOL, MOSS, RUST, OCHRE, SEA = C(214, 200, 176), C(196, 176, 146), C(92, 108, 74), C(152, 74, 48), C(190, 138, 62), C(74, 104, 112)
local BRASS = C(190, 146, 78)
local SOFT = C(255, 212, 164) -- lamplight indoors: deep orange light turns every wall the same colour
local wood, planks, cloth, metal = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Carpet, Enum.Material.Metal

local function soft(p: BasePart): any
	p.CanCollide, p.CanTouch = false, false
	return p
end

local function rug(m: Instance, cf: CFrame, w: number, d: number, a: Color3, b: Color3)
	soft(part(m, "Rug", V(w, 0.08, d), cf * CFrame.new(0, 0.05, 0), a, Enum.Material.Carpet))
	soft(part(m, "Rug", V(w - 0.9, 0.08, d - 0.9), cf * CFrame.new(0, 0.07, 0), b, Enum.Material.Carpet))
	soft(part(m, "Rug", V(w - 1.5, 0.08, d - 1.5), cf * CFrame.new(0, 0.09, 0), a:Lerp(b, 0.25), Enum.Material.Carpet))
	for i = -2, 2 do
		soft(part(m, "Rug", V(0.9, 0.08, 0.9), cf * CFrame.new(i * (w - 3) / 5, 0.11, 0) * CFrame.Angles(0, math.rad(45), 0), b, Enum.Material.Carpet))
	end
	for _, side in { -1, 1 } do
		soft(part(m, "Fringe", V(0.35, 0.05, d - 0.2), cf * CFrame.new(side * (w / 2 + 0.15), 0.04, 0), LINEN, Enum.Material.Carpet))
	end
end

-- A cushion is a box with round edges: a block between two flat balls.
local function cushion(m: Instance, cf: CFrame, size: Vector3, color: Color3)
	soft(egg(m, "Cushion", size * V(1.08, 1.3, 1.08), cf, color, cloth))
	soft(part(m, "Cushion", size * V(0.86, 0.72, 0.86), cf, color, cloth))
end

-- Faces -Z.
local function sofa(m: Instance, cf: CFrame, w: number, color: Color3, throw: Color3)
	part(m, "Sofa", V(w, 0.9, 2.5), cf * CFrame.new(0, 0.85, 0), color, cloth)
	part(m, "Sofa", V(w, 2.2, 0.7), cf * CFrame.new(0, 1.9, 1.2) * CFrame.Angles(math.rad(9), 0, 0), color, cloth)
	soft(rod(m, "Sofa", cf * V(-w / 2, 3, 1.36), cf * V(w / 2, 3, 1.36), 0.72, color, cloth))
	for _, s in { -1, 1 } do
		part(m, "Sofa", V(0.6, 1.5, 2.6), cf * CFrame.new(s * (w / 2 + 0.1), 1.2, 0), color, cloth)
		soft(rod(m, "Sofa", cf * V(s * (w / 2 + 0.1), 1.95, -1.3), cf * V(s * (w / 2 + 0.1), 1.95, 1.3), 0.76, color, cloth))
		for _, z in { -1, 1 } do
			soft(rod(m, "Leg", cf * V(s * (w / 2 - 0.2), 0, z), cf * V(s * (w / 2 - 0.2), 0.45, z), 0.24, WALNUT, wood))
		end
	end
	local seats = math.max(1, math.floor(w / 2.1))
	for i = 1, seats do
		local x = (i - (seats + 1) / 2) * w / seats
		cushion(m, cf * CFrame.new(x, 1.5, -0.12), V(w / seats - 0.1, 0.5, 2.2), color:Lerp(Color3.new(1, 1, 1), 0.08))
		Build.seat(m, "Sit", cf * CFrame.new(x, 1.75, -0.2), V(1.8, 0.2, 1.8))
	end
	cushion(m, cf * CFrame.new(-w / 2 + 0.75, 2.2, 0.55) * CFrame.Angles(math.rad(70), 0, math.rad(12)), V(1.2, 0.42, 1.2), throw)
	-- A blanket over one arm.
	soft(part(m, "Blanket", V(0.95, 0.1, 1.3), cf * CFrame.new(w / 2 + 0.1, 2.36, -0.1), throw, Enum.Material.Carpet))
	soft(part(m, "Blanket", V(0.1, 1.3, 1.3), cf * CFrame.new(w / 2 + 0.52, 1.75, -0.1), throw, Enum.Material.Carpet))
end

local function tableAt(m: Instance, cf: CFrame, wide: number, tall: number, color: Color3)
	rod(m, "Table", cf * V(0, tall - 0.13, 0), cf * V(0, tall + 0.13, 0), wide, color, wood)
	rod(m, "Leg", cf * V(0, 0.15, 0), cf * V(0, tall - 0.1, 0), 0.42, WALNUT, wood)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2
		soft(rod(m, "Leg", cf * V(0, 0.55, 0), cf * V(math.cos(a) * wide * 0.36, 0.1, math.sin(a) * wide * 0.36), 0.26, WALNUT, wood))
	end
end

local function stool(m: Instance, cf: CFrame, color: Color3)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2 + 0.4
		soft(rod(m, "Leg", cf * V(math.cos(a) * 0.75, 0, math.sin(a) * 0.75), cf * V(math.cos(a) * 0.45, 1.5, math.sin(a) * 0.45), 0.2, WALNUT, wood))
	end
	soft(rod(m, "Stool", cf * V(0, 1.45, 0), cf * V(0, 1.7, 0), 1.7, OAK, wood))
	soft(rod(m, "Stool", cf * V(0, 1.7, 0), cf * V(0, 1.92, 0), 1.5, color, cloth))
	Build.seat(m, "Sit", cf * CFrame.new(0, 1.95, 0), V(1.6, 0.2, 1.6))
end

-- A shelf against a wall; its back is at +Z.
local function shelf(m: Instance, cf: CFrame, w: number, rows: number, random: Random, full: number)
	local tall = rows * 1.55 + 0.4
	for _, s in { -1, 1 } do
		part(m, "Shelf", V(0.22, tall, 1.2), cf * CFrame.new(s * w / 2, tall / 2, 0), WALNUT, wood)
	end
	soft(part(m, "Shelf", V(w, tall, 0.12), cf * CFrame.new(0, tall / 2, 0.56), WALNUT, planks))
	local colors = { C(112, 44, 40), C(48, 74, 78), C(142, 108, 62), C(64, 76, 52), C(92, 66, 88), C(170, 150, 118), C(54, 50, 60) }
	for row = 0, rows do
		soft(part(m, "Shelf", V(w, 0.16, 1.2), cf * CFrame.new(0, 0.2 + row * 1.55, 0), OAK, wood))
		if row < rows then
			local x = -w / 2 + 0.2
			while x < w / 2 - 0.35 do
				local thick, high = random:NextNumber(0.16, 0.38), random:NextNumber(0.85, 1.22)
				if random:NextNumber() < full then
					soft(part(m, "Book", V(thick - 0.02, high, random:NextNumber(0.7, 0.86)), cf * CFrame.new(x + thick / 2, 0.29 + row * 1.55 + high / 2, 0.05) * CFrame.Angles(0, 0, if random:NextNumber() < 0.12 then -0.12 else 0), colors[random:NextInteger(1, #colors)], Enum.Material.Leather)).CastShadow = false
				elseif random:NextNumber() < 0.16 then
					soft(ball(m, "Jar", cf * V(x + 0.3, 0.62 + row * 1.55, 0), 0.62, ({ SEA, RUST, LINEN })[random:NextInteger(1, 3)], Enum.Material.CeramicTiles))
					x += 0.6
				end
				x += thick
			end
		end
	end
end

-- A lantern that swings from a beam (Nature.luau moves it).
local function hanging(m: Instance, at: Vector3, drop: number, range: number, bright: number)
	local l = Instance.new("Model")
	l.Name = "Hanging"
	rod(l, "Cord", at, at - V(0, drop, 0), 0.07, Build.Iron, cloth)
	local y = at.Y - drop
	rod(l, "Cap", V(at.X, y, at.Z), V(at.X, y - 0.16, at.Z), 0.85, BRASS, metal)
	rod(l, "Foot", V(at.X, y - 1.1, at.Z), V(at.X, y - 1.26, at.Z), 0.75, BRASS, metal)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		rod(l, "Rib", V(at.X + math.cos(a) * 0.33, y - 0.1, at.Z + math.sin(a) * 0.33), V(at.X + math.cos(a) * 0.33, y - 1.15, at.Z + math.sin(a) * 0.33), 0.07, BRASS, metal)
	end
	local glass = rod(l, "Glass", V(at.X, y - 0.14, at.Z), V(at.X, y - 1.12, at.Z), 0.58, C(255, 206, 140), Enum.Material.Glass)
	glass.Transparency = 0.55
	local flame = egg(l, "Flame", V(0.2, 0.46, 0.2), CFrame.new(at.X, y - 0.72, at.Z), Build.Flame, Enum.Material.Neon)
	for _, p in l:GetChildren() do
		soft(p :: BasePart).CastShadow = false
	end
	Build.glow(flame, range, bright, SOFT)
	l.WorldPivot = CFrame.new(at)
	l:SetAttribute("Kind", "hang")
	l:SetAttribute("Tall", drop + 1)
	CollectionService:AddTag(l, "Sway")
	l.Parent = m
end
Rooms.hanging = hanging

local function candles(m: Instance, cf: CFrame, count: number)
	for i = 1, count do
		local x, tall = (i - (count + 1) / 2) * 0.36, 0.35 + (i * 7 % 3) * 0.18
		soft(rod(m, "Candle", cf * V(x, 0, (i % 2) * 0.16), cf * V(x, tall, (i % 2) * 0.16), 0.22, C(232, 220, 194), Enum.Material.SmoothPlastic))
		soft(egg(m, "Wick", V(0.1, 0.26, 0.1), cf * CFrame.new(x, tall + 0.14, (i % 2) * 0.16), Build.Flame, Enum.Material.Neon)).CastShadow = false
	end
end

local function plant(m: Instance, cf: CFrame, name: string, tall: number, pot: Color3)
	soft(rod(m, "Pot", cf * V(0, 0, 0), cf * V(0, tall * 0.3, 0), tall * 0.36, pot, Enum.Material.Sandstone))
	soft(rod(m, "Pot", cf * V(0, tall * 0.27, 0), cf * V(0, tall * 0.33, 0), tall * 0.42, pot, Enum.Material.Sandstone))
	Forest.put(m, name, cf * CFrame.new(0, tall * 0.3, 0), tall * 0.75)
end

-- A picture: hills under a sun, made of paint on a board. Hangs on a wall behind it (+Z).
local function picture(m: Instance, cf: CFrame, w: number, h: number, sky: Color3, land: Color3)
	soft(part(m, "Frame", V(w + 0.3, h + 0.3, 0.12), cf, BRASS, wood))
	soft(part(m, "Paint", V(w, h, 0.06), cf * CFrame.new(0, 0, -0.06), sky, cloth))
	soft(part(m, "Paint", V(w, h * 0.36, 0.05), cf * CFrame.new(0, -h * 0.32, -0.09), land, cloth))
	local sun = soft(rod(m, "Paint", cf * V(w * 0.18, h * 0.1, -0.1), cf * V(w * 0.18, h * 0.1, -0.08), h * 0.26, C(250, 200, 120), cloth))
	sun.CastShadow = false
end

local function curtain(m: Instance, cf: CFrame, w: number, h: number, color: Color3)
	soft(rod(m, "Rail", cf * V(-w / 2 - 0.4, h / 2, 0), cf * V(w / 2 + 0.4, h / 2, 0), 0.12, BRASS, metal))
	for _, s in { -1, 1 } do
		for i = 0, 3 do
			soft(egg(m, "Curtain", V(0.36, h + 0.5, 0.3), cf * CFrame.new(s * (w / 2 + 0.15 - i * 0.24), -0.25, (i % 2) * 0.1), color, cloth))
		end
	end
end

local function mug(m: Instance, at: Vector3, color: Color3)
	soft(rod(m, "Mug", at, at + V(0, 0.42, 0), 0.36, color, Enum.Material.CeramicTiles))
	soft(rod(m, "Drink", at + V(0, 0.4, 0), at + V(0, 0.43, 0), 0.29, C(76, 44, 28), Enum.Material.SmoothPlastic))
end

-- An iron stove with a fire you can see. Its door looks along -Z.
local function stove(m: Instance, cf: CFrame, up: number)
	part(m, "Slab", V(4, 0.25, 3.4), cf * CFrame.new(0, 0.12, 0), C(96, 92, 92), Enum.Material.Slate)
	local iron = C(38, 36, 40)
	part(m, "Stove", V(2.5, 2.3, 2), cf * CFrame.new(0, 1.9, 0.2), iron, metal)
	soft(part(m, "Stove", V(2.9, 0.22, 2.4), cf * CFrame.new(0, 3.12, 0.2), iron, metal))
	for _, x in { -1, 1 } do
		for _, z in { -0.5, 0.9 } do
			soft(rod(m, "Stove", cf * V(x, 0.2, z), cf * V(x, 0.8, z), 0.24, iron, metal))
		end
	end
	soft(part(m, "Door", V(1.7, 1.3, 0.12), cf * CFrame.new(0, 1.9, -0.84), C(26, 24, 28), metal))
	local fire = soft(part(m, "Fire", V(1.35, 0.95, 0.06), cf * CFrame.new(0, 1.9, -0.9), C(255, 112, 40), Enum.Material.Neon))
	fire.CastShadow = false
	for i = -2, 2 do
		soft(part(m, "Grate", V(0.07, 1, 0.08), cf * CFrame.new(i * 0.28, 1.9, -0.95), iron, metal))
	end
	Build.glow(fire, 16, 0.5, C(255, 170, 104))
	soft(rod(m, "Pipe", cf * V(0, 3.2, 0.5), cf * V(0, up, 0.5), 0.72, iron, metal))
	-- Firewood beside it.
	for i = 0, 5 do
		local row = if i < 3 then 0 else 1
		local x = 2.5 + (i % 3) * 0.5 + row * 0.25 - (if i == 5 then 0.6 else 0)
		soft(rod(m, "Firewood", cf * V(x, 0.28 + row * 0.44, -0.7), cf * V(x, 0.28 + row * 0.44, 1.1), 0.5, C(126, 92, 64), wood))
	end
end

local function kettle(m: Instance, at: Vector3, color: Color3)
	soft(egg(m, "Kettle", V(0.95, 0.8, 0.95), CFrame.new(at + V(0, 0.4, 0)), color, metal)).Reflectance = 0.15
	soft(rod(m, "Kettle", at + V(0.35, 0.4, 0), at + V(0.72, 0.72, 0), 0.14, color, metal))
	soft(ball(m, "Kettle", at + V(0, 0.84, 0), 0.18, BRASS, metal))
end

local function bulbs(m: Instance, a: Vector3, b: Vector3, sag: number, count: number)
	local last = a
	for i = 1, count do
		local t = i / count
		local p = a:Lerp(b, t) - V(0, 4 * sag * t * (1 - t), 0)
		soft(rod(m, "Wire", last, p, 0.05, C(40, 36, 32), cloth)).CastShadow = false
		if i < count then
			local bulb = soft(ball(m, "Bulb", p - V(0, 0.14, 0), 0.2, Build.Flame, Enum.Material.Neon))
			bulb.CastShadow = false
			bulb:SetAttribute("Beat", i % 7)
			CollectionService:AddTag(bulb, "Twinkle")
		end
		last = p
	end
end
Rooms.bulbs = bulbs

-- cf: on the floor in the middle of the room, the door is at -Z. w and d are the room, tall its walls.
type Room = (m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random) -> ()
Rooms.List = {} :: { [string]: Room }

-- The fire is what you see from the door; two sofas and a low table stand round it.
Rooms.List.Hearth = function(m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random)
	stove(m, cf * CFrame.new(0, 0, d / 2 - 1.9), tall + 6)
	rug(m, cf * CFrame.new(0, 0, 1), 11, 8, RUST, LINEN)
	sofa(m, cf * CFrame.new(-5, 0, 1.2) * CFrame.Angles(0, math.rad(-90), 0), 6.4, MOSS, OCHRE)
	sofa(m, cf * CFrame.new(5, 0, 1.2) * CFrame.Angles(0, math.rad(90), 0), 6.4, WOOL, RUST)
	tableAt(m, cf * CFrame.new(0, 0, 0.6), 3.2, 1.25, OAK)
	-- A games corner on one side, a wall of books and a deep chair on the other.
	local games = cf * CFrame.new(w / 2 - 3.2, 0, -4.6)
	tableAt(m, games, 2.8, 2.5, WALNUT)
	for i = 0, 7 do
		soft(part(m, "Card", V(0.34, 0.03, 0.5), games * CFrame.new(math.cos(i * 0.8) * 0.8, 2.65, math.sin(i * 0.8) * 0.8) * CFrame.Angles(0, i * 0.7, 0), if i % 2 == 0 then LINEN else RUST, Enum.Material.SmoothPlastic)).CastShadow = false
	end
	for i = 0, 2 do
		stool(m, games * CFrame.Angles(0, i * math.pi * 2 / 3 + 0.5, 0) * CFrame.new(0, 0, 2.4), ({ RUST, MOSS, OCHRE })[i + 1])
	end
	shelf(m, cf * CFrame.new(-w / 2 + 0.75, 0, 3.6) * CFrame.Angles(0, math.rad(-90), 0), 5, 4, random, 0.8)
	sofa(m, cf * CFrame.new(-w / 2 + 2.6, 0, -5) * CFrame.Angles(0, math.rad(-125), 0), 2.4, C(110, 66, 42), LINEN)
	mug(m, cf * V(-0.6, 1.4, 0.3), RUST)
	mug(m, cf * V(0.55, 1.4, -0.3), LINEN)
	candles(m, cf * CFrame.new(0, 1.4, 0.55), 3)
	picture(m, cf * CFrame.new(-4.4, 5.8, d / 2 - 0.25), 2.4, 1.7, C(226, 146, 104), C(84, 92, 66))
	plant(m, cf * CFrame.new(w / 2 - 1.2, 0, d / 2 - 1.2), "Fern", 3.4, C(150, 92, 66))
	plant(m, cf * CFrame.new(-w / 2 + 1, 0, -d / 2 + 1), "Laurel", 4, C(120, 116, 108))
end

-- A long counter under the window, a round table with four stools, herbs drying from the beam.
Rooms.List.Tea = function(m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random)
	local z = d / 2 - 1.1
	part(m, "Counter", V(w - 0.6, 2.7, 1.8), cf * CFrame.new(0, 1.35, z), C(104, 122, 108), planks)
	part(m, "Counter", V(w - 0.3, 0.22, 2.1), cf * CFrame.new(0, 2.8, z - 0.05), OAK, wood)
	for i = -2, 2 do
		soft(part(m, "Door", V((w - 1.4) / 5 - 0.2, 2.1, 0.08), cf * CFrame.new(i * (w - 1) / 5, 1.35, z - 0.94), C(118, 136, 120), wood))
		soft(ball(m, "Knob", cf * V(i * (w - 1) / 5 + 0.7, 1.6, z - 1.02), 0.16, BRASS, metal))
	end
	kettle(m, cf * V(-3.6, 2.9, z), C(150, 88, 56))
	kettle(m, cf * V(-2.3, 2.9, z + 0.2), C(70, 96, 100))
	for i = 0, 4 do
		mug(m, cf * V(1.2 + i * 0.62, 2.9, z + (i % 2) * 0.3), ({ LINEN, SEA, RUST, OCHRE, LINEN })[i + 1])
	end
	for _, x in { -8.6, -7.4, 8, 9.2 } do
		soft(rod(m, "Jar", cf * V(x, 2.92, z + 0.2), cf * V(x, 3.9, z + 0.2), 0.8, if x < 0 then OCHRE else MOSS, Enum.Material.Glass))
		soft(rod(m, "Lid", cf * V(x, 3.9, z + 0.2), cf * V(x, 4.05, z + 0.2), 0.7, WALNUT, wood))
	end
	soft(part(m, "Board", V(1.9, 0.1, 1.1), cf * CFrame.new(5, 2.96, z), PINE, wood))
	soft(egg(m, "Bread", V(1.3, 0.62, 0.7), cf * CFrame.new(5, 3.25, z), C(184, 122, 66), Enum.Material.Sandstone))
	for _, x in { -w / 2 + 1.6, w / 2 - 1.6 } do
		soft(part(m, "Shelf", V(2.4, 0.16, 0.9), cf * CFrame.new(x, 5.2, d / 2 - 0.6), OAK, wood))
		for i = -1, 1 do
			soft(rod(m, "Jar", cf * V(x + i * 0.7, 5.28, d / 2 - 0.6), cf * V(x + i * 0.7, 5.95, d / 2 - 0.6), 0.5, ({ OCHRE, MOSS, RUST })[i + 2], Enum.Material.Glass))
		end
	end
	-- Two round tables, so two parties can have their own.
	for side = -1, 1, 2 do
		local spot = cf * CFrame.new(side * 5.6, 0, -1.4)
		rug(m, spot, 8, 7.4, if side < 0 then SEA else RUST, LINEN)
		tableAt(m, spot, 3.6, 2.5, OAK)
		candles(m, spot * CFrame.new(0, 2.65, 0), 3)
		mug(m, spot * V(1.1, 2.65, 0.4), if side < 0 then RUST else SEA)
		mug(m, spot * V(-0.9, 2.65, -0.7), LINEN)
		for i = 0, 3 do
			stool(m, spot * CFrame.Angles(0, i * math.pi / 2 + math.pi / 4, 0) * CFrame.new(0, 0, 2.9), if i % 2 == 0 then RUST else OCHRE)
		end
	end
	plant(m, cf * CFrame.new(-w / 2 + 1.3, 0, -d / 2 + 1.3), "Laurel", 4, C(150, 92, 66))
	plant(m, cf * CFrame.new(w / 2 - 1.3, 0, -d / 2 + 1.3), "Fern", 3.6, SEA)
	for i = -3, 3 do
		if i ~= 0 then
			local at = cf * V(i * 1.7, tall - 0.2, 1.6)
			soft(rod(m, "String", at, at - V(0, 0.8, 0), 0.05, LINEN, cloth))
			soft(egg(m, "Herbs", V(0.5, 1.2, 0.5), CFrame.new(at - V(0, 1.2, 0)) * CFrame.Angles(math.pi, 0, 0), ({ MOSS, C(120, 104, 130), C(110, 124, 80) })[i % 3 + 1], Enum.Material.LeafyGrass))
		end
	end
	soft(rod(m, "Bar", cf * V(-w / 2, tall - 0.2, 1.6), cf * V(w / 2, tall - 0.2, 1.6), 0.16, WALNUT, wood))
end

-- Books on three sides, a deep chair under a lamp, a desk by the window.
Rooms.List.Books = function(m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random)
	for _, x in { -w / 4 - 0.2, w / 4 + 0.2 } do
		shelf(m, cf * CFrame.new(x, 0, d / 2 - 0.75), w / 2 - 1, 5, random, 0.9)
	end
	shelf(m, cf * CFrame.new(-w / 2 + 0.75, 0, 2.2) * CFrame.Angles(0, math.rad(-90), 0), 6.4, 5, random, 0.86)
	rug(m, cf * CFrame.new(-0.6, 0, 0.6), 11, 8.4, C(108, 50, 48), OCHRE)
	sofa(m, cf * CFrame.new(4.4, 0, 0.4) * CFrame.Angles(0, math.rad(90), 0), 2.4, C(110, 66, 42), OCHRE)
	sofa(m, cf * CFrame.new(-5.2, 0, -0.6) * CFrame.Angles(0, math.rad(-100), 0), 2.4, C(110, 66, 42), LINEN)
	sofa(m, cf * CFrame.new(-0.6, 0, 4.2), 6.4, SEA, OCHRE)
	tableAt(m, cf * CFrame.new(-0.6, 0, 0.6), 2.8, 1.3, WALNUT)
	for i = 0, 2 do
		soft(part(m, "Book", V(1 - i * 0.1, 0.18, 0.74), cf * CFrame.new(-0.9, 1.52 + i * 0.19, 0.6) * CFrame.Angles(0, i * 0.4, 0), ({ C(112, 44, 40), C(48, 74, 78), C(142, 108, 62) })[i + 1], Enum.Material.Leather))
	end
	mug(m, cf * V(0.1, 1.43, 0.9), LINEN)
	plant(m, cf * CFrame.new(-w / 2 + 1.4, 0, -d / 2 + 1.6), "Laurel", 4.4, C(120, 116, 108))
	-- The desk, with an open book and a globe.
	local desk = cf * CFrame.new(w / 2 - 1.4, 0, -2.6)
	part(m, "Desk", V(1.9, 0.18, 4.2), desk * CFrame.new(0, 2.55, 0), WALNUT, wood)
	for _, dz in { -1.8, 1.8 } do
		part(m, "Desk", V(1.6, 2.5, 0.2), desk * CFrame.new(0, 1.25, dz), WALNUT, wood)
	end
	for _, s in { -1, 1 } do
		soft(part(m, "Page", V(0.8, 0.06, 0.6), desk * CFrame.new(-0.2, 2.7, s * 0.31) * CFrame.Angles(math.rad(s * 7), 0, 0), C(236, 226, 202), cloth))
	end
	soft(ball(m, "Globe", desk * V(0.2, 3.35, 1.4), 1, SEA, Enum.Material.SmoothPlastic))
	soft(egg(m, "Globe", V(0.6, 0.5, 1.02), desk * CFrame.new(0.05, 3.4, 1.4), MOSS, cloth))
	soft(rod(m, "Globe", desk * V(0.2, 2.64, 1.4), desk * V(0.2, 2.86, 1.4), 0.5, BRASS, metal))
	candles(m, desk * CFrame.new(0.4, 2.64, -1.4) * CFrame.Angles(0, math.rad(90), 0), 2)
	stool(m, desk * CFrame.new(-1.9, 0, 0), RUST)
end

-- A big bed under a slanting roof, a chest, a bench in the window, stars of glass over it.
Rooms.List.Dream = function(m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random)
	local bed = cf * CFrame.new(0, 0, d / 2 - 3.6)
	part(m, "Bed", V(5.6, 1, 6.6), bed * CFrame.new(0, 0.7, 0), WALNUT, wood)
	part(m, "Bed", V(5.9, 3.6, 0.35), bed * CFrame.new(0, 2, 3.35), WALNUT, planks)
	for _, x in { -2.85, 2.85 } do
		soft(rod(m, "Bed", bed * V(x, 0, 3.3), bed * V(x, 4.3, 3.3), 0.42, WALNUT, wood))
		soft(rod(m, "Bed", bed * V(x, 0, -3.3), bed * V(x, 2.1, -3.3), 0.42, WALNUT, wood))
	end
	part(m, "Mattress", V(5.3, 0.7, 6.3), bed * CFrame.new(0, 1.5, 0), LINEN, cloth)
	-- The quilt is sewn from squares.
	local quilt = { RUST, OCHRE, SEA, MOSS, LINEN }
	for i = 0, 4 do
		for k = 0, 3 do
			soft(part(m, "Quilt", V(1.14, 0.2, 1.14), bed * CFrame.new(-2.24 + i * 1.12, 1.92 + ((i + k) % 2) * 0.02, -2.6 + k * 1.12), quilt[(i * 2 + k * 3) % 5 + 1], cloth))
		end
	end
	for _, s in { -1, 1 } do
		soft(part(m, "Quilt", V(0.12, 0.8, 4.5), bed * CFrame.new(s * 2.86, 1.6, -0.92), RUST, cloth))
		cushion(m, bed * CFrame.new(s * 1.3, 2.2, 2.4) * CFrame.Angles(math.rad(-16), 0, 0), V(2.1, 0.55, 1.2), C(226, 216, 196))
		Build.seat(m, "Sit", bed * CFrame.new(s * 1.3, 2.05, -2.2), V(1.8, 0.2, 1.8))
		-- Night tables.
		part(m, "Stand", V(1.5, 1.9, 1.5), bed * CFrame.new(s * 3.9, 0.95, 2.4), OAK, wood)
	end
	candles(m, bed * CFrame.new(-3.9, 1.9, 2.4), 3)
	plant(m, bed * CFrame.new(3.9, 1.9, 2.4), "FlowerB", 1.7, SEA)
	rug(m, cf * CFrame.new(0, 0, -2.4), 11, 6.4, C(98, 92, 128), LINEN)
	-- A chest at the foot of the wall.
	local chest = cf * CFrame.new(-w / 2 + 1.5, 0, -3.6) * CFrame.Angles(0, math.rad(-90), 0)
	part(m, "Chest", V(3, 1.3, 1.6), chest * CFrame.new(0, 0.65, 0), OAK, planks)
	soft(rod(m, "Chest", chest * V(-1.5, 1.3, 0), chest * V(1.5, 1.3, 0), 1.58, OAK, planks))
	for _, x in { -1.1, 1.1 } do
		soft(part(m, "Strap", V(0.2, 1.36, 1.66), chest * CFrame.new(x, 0.68, 0), Build.Iron, metal))
	end
	local bench = cf * CFrame.new(w / 2 - 1.2, 0, -2.4) * CFrame.Angles(0, math.rad(90), 0)
	part(m, "Bench", V(4, 1.4, 1.7), bench * CFrame.new(0, 0.7, 0), OAK, planks)
	for _, x in { -1, 1 } do
		cushion(m, bench * CFrame.new(x, 1.6, 0), V(1.9, 0.42, 1.6), C(98, 92, 128))
		Build.seat(m, "Sit", bench * CFrame.new(x, 1.8, 0), V(1.8, 0.2, 1.6))
	end
	-- A small bed with its own quilt, a wardrobe, and a nest of cushions to talk in.
	local small = cf * CFrame.new(-w / 2 + 2.4, 0, d / 2 - 4)
	part(m, "Bed", V(3.6, 0.9, 6.4), small * CFrame.new(0, 0.65, 0), OAK, wood)
	part(m, "Bed", V(3.8, 3, 0.3), small * CFrame.new(0, 1.7, 3.2), OAK, planks)
	part(m, "Mattress", V(3.4, 0.6, 6.1), small * CFrame.new(0, 1.35, 0), LINEN, cloth)
	soft(part(m, "Quilt", V(3.6, 0.22, 4.3), small * CFrame.new(0, 1.66, -0.9), SEA, cloth))
	soft(part(m, "Quilt", V(3.64, 0.24, 0.7), small * CFrame.new(0, 1.67, 1), OCHRE, cloth))
	cushion(m, small * CFrame.new(0, 1.95, 2.3) * CFrame.Angles(math.rad(-16), 0, 0), V(2.4, 0.55, 1.2), C(226, 216, 196))
	Build.seat(m, "Sit", small * CFrame.new(0, 1.8, -2), V(1.8, 0.2, 1.8))
	local robe = cf * CFrame.new(w / 2 - 3, 0, d / 2 - 1.2)
	part(m, "Wardrobe", V(4.4, 7, 2), robe * CFrame.new(0, 3.6, 0), WALNUT, planks)
	soft(part(m, "Wardrobe", V(4.8, 0.3, 2.3), robe * CFrame.new(0, 7.2, 0), WALNUT, wood))
	for _, x in { -1.05, 1.05 } do
		soft(part(m, "Door", V(1.96, 6.2, 0.1), robe * CFrame.new(x, 3.7, -1.04), OAK, wood))
		soft(ball(m, "Knob", robe * V(x * 0.25, 3.7, -1.16), 0.2, BRASS, metal))
	end
	for i = 0, 3 do
		local a = i * math.pi / 2 + 0.6
		local at = cf * CFrame.new(math.cos(a) * 2.6, 0.4, -2.4 + math.sin(a) * 1.9)
		cushion(m, at, V(1.9, 0.5, 1.9), ({ RUST, OCHRE, SEA, MOSS })[i + 1])
		Build.seat(m, "Sit", CFrame.lookAt(at.Position + V(0, 0.25, 0), cf * V(0, 0.65, -2.4)), V(1.8, 0.2, 1.8))
	end
	for i = 1, 22 do
		local at = cf * V(random:NextNumber(-8, 8), tall + 0.6, random:NextNumber(-4, 5))
		local low = at - V(0, random:NextNumber(0.8, 2.8), 0)
		soft(rod(m, "Thread", at, low, 0.03, LINEN, cloth)).CastShadow = false
		local star = soft(ball(m, "Bulb", low, 0.24, C(255, 196, 120), Enum.Material.Neon))
		star.CastShadow = false
		star:SetAttribute("Beat", i % 7)
		CollectionService:AddTag(star, "Twinkle")
	end
end

-- No walls: cushions round a low table, a telescope at the rail, the whole field below.
Rooms.List.Lookout = function(m: Instance, cf: CFrame, w: number, d: number, tall: number, random: Random)
	rug(m, cf * CFrame.new(0, 0, 0), 14, 11, C(70, 76, 104), OCHRE)
	tableAt(m, cf * CFrame.new(0, 0, 0.2), 3.6, 1.05, OAK)
	candles(m, cf * CFrame.new(0, 1.2, 0.2), 5)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2 + 0.3
		local at = cf * CFrame.new(math.cos(a) * 4.6, 0, 0.2 + math.sin(a) * 4)
		cushion(m, at * CFrame.new(0, 0.38, 0), V(1.9, 0.5, 1.9), ({ RUST, OCHRE, SEA, MOSS, WOOL, C(110, 78, 104) })[i % 6 + 1])
		Build.seat(m, "Sit", CFrame.lookAt((at * CFrame.new(0, 0.6, 0)).Position, (cf * V(0, 0.6, 0.2))), V(1.8, 0.2, 1.8))
	end
	-- A long bench each side, under the bulbs.
	for _, side in { -1, 1 } do
		sofa(m, cf * CFrame.new(side * (w / 2 - 1.6), 0, 1.4) * CFrame.Angles(0, math.rad(side * 90), 0), 6.4, if side < 0 then SEA else WOOL, OCHRE)
	end
	local eye = cf * CFrame.new(4.4, 0, d / 2 - 1.6)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2
		soft(rod(m, "Tripod", eye * V(math.cos(a) * 0.95, 0, math.sin(a) * 0.95), eye * V(0, 2.9, 0), 0.16, WALNUT, wood))
	end
	soft(rod(m, "Telescope", eye * V(0, 2.7, -1.1), eye * V(0, 3.6, 1.5), 0.42, BRASS, metal)).Reflectance = 0.15
	soft(rod(m, "Telescope", eye * V(0, 3.5, 1.2), eye * V(0, 3.75, 1.95), 0.58, BRASS, metal)).Reflectance = 0.15
	soft(rod(m, "Telescope", eye * V(0, 2.55, -1.5), eye * V(0, 2.72, -1.05), 0.26, Build.Iron, metal))
	plant(m, cf * CFrame.new(-w / 2 + 1, 0, d / 2 - 1), "Fern", 3.2, C(150, 92, 66))
end

Rooms.curtain, Rooms.rug, Rooms.shelf, Rooms.cushion, Rooms.sofa, Rooms.tableAt, Rooms.stool = curtain, rug, shelf, cushion, sofa, tableAt, stool
Rooms.mug, Rooms.candles, Rooms.plant, Rooms.kettle, Rooms.stove, Rooms.picture = mug, candles, plant, kettle, stove, picture
return Rooms
