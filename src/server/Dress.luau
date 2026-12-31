--!strict
-- What makes the houses in the tree look lived in: panelled walls, stone, shelves, pictures and lamps inside, flower boxes
-- and a bench outside. The furniture itself is in Rooms.luau. A room's CFrame stands on its floor, the door is at -Z.
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)

local Dress = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg = Build.part, Build.rod, Build.ball, Build.egg
local wood, planks, metal, cloth = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Metal, Enum.Material.Carpet
local OAK, WALNUT, LINEN, BRASS = C(150, 122, 94), C(92, 72, 58), C(222, 210, 188), C(190, 146, 78)
local MOSS, RUST, OCHRE, SEA, PLUM = C(92, 108, 74), C(152, 74, 48), C(190, 138, 62), C(74, 104, 112), C(98, 84, 122)

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

type Hole = { wall: string, at: number, wide: number, low: number, high: number }
local PAINT: { [string]: Color3 } = { Hearth = C(116, 84, 66), Tea = C(134, 152, 128), Books = C(70, 92, 96), Dream = C(128, 118, 150) }

-- The foot of every wall is panelled and painted, with a rail on top. It stops at doors and low windows.
local function panels(m: Instance, room: CFrame, w: number, d: number, color: Color3)
	local HIGH = 2.6
	for _, wall in { "front", "back", "left", "right" } do
		local side = wall == "left" or wall == "right"
		local long = if side then d else w
		local face = if wall == "front" then CFrame.new(0, 0, -d / 2) elseif wall == "back" then CFrame.new(0, 0, d / 2)
			elseif wall == "left" then CFrame.new(-w / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0) else CFrame.new(w / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
		local spans = if wall == "front" then { { -long / 2, -3.3 }, { 3.3, long / 2 } } else { { -long / 2, long / 2 } }
		for _, s in spans do
			local a, b = s[1], s[2]
			local at = room * face * CFrame.new((a + b) / 2, 0, 0)
			small(part(m, "Panel", V(b - a, HIGH, 0.16), at * CFrame.new(0, HIGH / 2, 0), color, planks))
			small(part(m, "Rail", V(b - a, 0.22, 0.42), at * CFrame.new(0, HIGH, 0), WALNUT, wood))
			small(part(m, "Skirt", V(b - a, 0.5, 0.34), at * CFrame.new(0, 0.25, 0), WALNUT, wood))
			local count = math.max(1, math.round((b - a) / 3.4))
			for i = 0, count do
				small(part(m, "Stile", V(0.34, HIGH, 0.3), at * CFrame.new(-(b - a) / 2 + i * (b - a) / count, HIGH / 2, 0), color:Lerp(Color3.new(), 0.18), wood))
			end
		end
	end
end

-- A brass arm with a small shade. at stands on the wall and looks into the room (-Z).
local function sconce(m: Instance, at: CFrame, bright: number)
	small(rod(m, "Sconce", at.Position, at * V(0, 0, -0.14), 0.7, BRASS, metal))
	small(rod(m, "Sconce", at * V(0, 0, -0.1), at * V(0, 0.1, -0.8), 0.13, BRASS, metal))
	small(rod(m, "Sconce", at * V(0, 0.05, -0.8), at * V(0, 0.2, -0.8), 0.5, BRASS, metal))
	local shade = small(egg(m, "Shade", V(0.72, 1, 0.72), at * CFrame.new(0, 0.62, -0.8), C(255, 206, 146), Enum.Material.Glass))
	shade.Transparency = 0.35
	local flame = small(egg(m, "Flame", V(0.24, 0.5, 0.24), at * CFrame.new(0, 0.6, -0.8), Build.Flame, Enum.Material.Neon))
	Build.glow(flame, 17, bright, C(255, 206, 150))
end

local function floorLamp(m: Instance, at: CFrame, color: Color3)
	small(rod(m, "Lamp", at.Position, at * V(0, 0.2, 0), 1.5, BRASS, metal))
	small(rod(m, "Lamp", at * V(0, 0.2, 0), at * V(0, 5.6, 0), 0.16, BRASS, metal))
	small(rod(m, "Lamp", at * V(0, 5, 0), at * V(0, 6.4, 0), 1.9, color:Lerp(C(255, 226, 180), 0.45), Enum.Material.SmoothPlastic))
	small(rod(m, "Lamp", at * V(0, 6.3, 0), at * V(0, 6.6, 0), 1.3, color:Lerp(C(255, 226, 180), 0.45), Enum.Material.SmoothPlastic))
	local bulb = small(ball(m, "Flame", at * V(0, 4.95, 0), 0.5, Build.Flame, Enum.Material.Neon))
	Build.glow(bulb, 18, 0.18, C(255, 206, 150))
end

-- Pictures hung close together, no two the same size. at is on the wall, its -Z looks into the room.
local ART = { { C(226, 146, 104), C(84, 92, 66) }, { C(120, 150, 170), C(66, 88, 96) }, { C(214, 190, 140), C(128, 92, 58) }, { C(120, 98, 140), C(60, 58, 88) }, { C(232, 186, 160), C(150, 84, 70) } }
local function gallery(m: Instance, at: CFrame, first: number)
	for i, p in { { -2.3, 0.2, 2, 2.6 }, { 0, 0.9, 1.7, 1.3 }, { 0, -0.9, 1.7, 1.4 }, { 2.2, 0.1, 1.8, 2.2 } } do
		local art = ART[(first + i) % #ART + 1]
		Rooms.picture(m, at * CFrame.new(p[1], p[2], -0.1), p[3], p[4], art[1], art[2])
	end
end

-- A board on two brackets with things on it.
local function ledge(m: Instance, at: CFrame, long: number, random: Random)
	small(part(m, "Ledge", V(long, 0.18, 1), at * CFrame.new(0, 0, -0.5), OAK, wood))
	for _, x in { -long / 2 + 0.5, long / 2 - 0.5 } do
		small(part(m, "Bracket", V(0.14, 0.6, 0.7), at * CFrame.new(x, -0.36, -0.4), WALNUT, wood))
	end
	local x = -long / 2 + 0.6
	while x < long / 2 - 0.4 do
		local kind = random:NextInteger(1, 4)
		local spot = at * CFrame.new(x, 0.09, -0.5)
		if kind == 1 then
			small(egg(m, "Vase", V(0.6, 0.8, 0.6), spot * CFrame.new(0, 0.38, 0), ({ SEA, RUST, LINEN })[random:NextInteger(1, 3)], Enum.Material.CeramicTiles))
			Forest.put(m, ({ "FlowerC", "FlowerB", "Daisy" })[random:NextInteger(1, 3)], spot * CFrame.new(0, 0.6, 0), 0.9)
		elseif kind == 2 then
			for i = 0, 2 do
				small(part(m, "Book", V(0.26, 1.05 - i * 0.1, 0.75), spot * CFrame.new(i * 0.28 - 0.2, 0.5 - i * 0.05, 0), ({ C(112, 44, 40), C(48, 74, 78), C(142, 108, 62) })[i + 1], Enum.Material.Leather))
			end
		elseif kind == 3 then
			Rooms.candles(m, spot, 2)
		else
			small(rod(m, "Jar", spot.Position, spot * V(0, 0.8, 0), 0.55, ({ OCHRE, MOSS, RUST })[random:NextInteger(1, 3)], Enum.Material.Glass))
			small(rod(m, "Lid", spot * V(0, 0.8, 0), spot * V(0, 0.92, 0), 0.5, WALNUT, wood))
		end
		x += random:NextNumber(1.1, 1.6)
	end
end

local OWN: { [string]: (m: Instance, room: CFrame, w: number, d: number, tall: number, random: Random) -> () } = {}

-- The stove stands in a breast of stone with a beam over it.
OWN.Hearth = function(m: Instance, room: CFrame, w: number, d: number, tall: number, random: Random)
	local wall = room * CFrame.new(0, 0, d / 2)
	part(m, "Breast", V(7.6, tall, 0.9), wall * CFrame.new(0, tall / 2, -0.35), C(120, 112, 106), Enum.Material.Cobblestone)
	for i = 0, 15 do -- a few stones stand out of the wall
		local side = if i % 2 == 0 then -1 else 1
		small(part(m, "Stone", V(random:NextNumber(0.9, 1.7), random:NextNumber(0.6, 1), 0.5), wall * CFrame.new(side * random:NextNumber(2.2, 3.4), 0.7 + (i // 2) * 1.3, -0.72) * CFrame.Angles(0, 0, random:NextNumber(-0.06, 0.06)), C(132, 124, 116):Lerp(C(92, 86, 84), random:NextNumber()), Enum.Material.Slate))
	end
	small(part(m, "Mantel", V(8.4, 0.5, 1.7), wall * CFrame.new(0, 5.4, -0.9), WALNUT, wood))
	ledge(m, wall * CFrame.new(-2.5, 5.74, -0.5), 3, random)
	ledge(m, wall * CFrame.new(2.5, 5.74, -0.5), 3, random)
	Rooms.picture(m, wall * CFrame.new(0, 8, -0.9), 3.4, 2.3, ART[1][1], ART[1][2])
	gallery(m, room * CFrame.new(9.6, 6, d / 2), 1)
	gallery(m, room * CFrame.new(-9.6, 6, d / 2), 3)
	floorLamp(m, room * CFrame.new(-7.8, 0, 6.4), LINEN)
	floorLamp(m, room * CFrame.new(-10.4, 0, -8.2), OCHRE)
	Rooms.rug(m, room * CFrame.new(w / 2 - 3.2, 0, -4.6), 7.4, 7, MOSS, LINEN)
	-- A basket of logs and a kettle that is always warm.
	small(rod(m, "Basket", room * V(-3.4, 0, d / 2 - 2.4), room * V(-3.4, 1.3, d / 2 - 2.4), 2, C(156, 118, 74), cloth))
	for i = 0, 2 do
		small(rod(m, "Firewood", room * V(-3.8 + i * 0.4, 0.8, d / 2 - 2.6), room * V(-3.6 + i * 0.3, 2.2, d / 2 - 2.2), 0.42, C(126, 92, 64), wood))
	end
	Rooms.kettle(m, room * V(0.6, 3.24, d / 2 - 1.8), C(150, 88, 56))
end

OWN.Tea = function(m: Instance, room: CFrame, w: number, d: number, tall: number, random: Random)
	-- Two long shelves over the counter, beside the window.
	for _, side in { -1, 1 } do
		for row = 0, 1 do
			ledge(m, room * CFrame.new(side * 7.4, 6.9 + row * 1.9, d / 2), 6, random)
		end
	end
	-- Tiles behind the counter.
	for _, side in { -1, 1 } do
		small(part(m, "Tiles", V(w / 2 - 3.2, 2.2, 0.12), room * CFrame.new(side * (w / 4 + 1.6), 4, d / 2 - 0.04), C(188, 200, 190), Enum.Material.CeramicTiles))
	end
	gallery(m, room * CFrame.new(-w / 2, 6, 5) * CFrame.Angles(0, math.rad(-90), 0), 2)
	gallery(m, room * CFrame.new(w / 2, 6, 5) * CFrame.Angles(0, math.rad(90), 0), 4)
	-- A sofa between the tables, so that somebody can wait for a friend.
	Rooms.sofa(m, room * CFrame.new(-8.6, 0, -8.6) * CFrame.Angles(0, math.pi, 0), 6, C(190, 138, 62), LINEN)
	Rooms.sofa(m, room * CFrame.new(8.6, 0, -8.6) * CFrame.Angles(0, math.pi, 0), 6, C(134, 152, 128), RUST)
	for _, x in { -5.6, 5.6 } do
		Rooms.hanging(m, room * V(x, tall - 0.2, -1.4), 3.4, 20, 0.14)
	end
end

OWN.Books = function(m: Instance, room: CFrame, w: number, d: number, tall: number, random: Random)
	-- A ladder on a brass rail along the high shelves.
	local z = d / 2 - 1.6
	small(rod(m, "Rail", room * V(-w / 2 + 1, 8.5, z), room * V(w / 2 - 1, 8.5, z), 0.16, BRASS, metal))
	for _, x in { 6.2, 7.8 } do
		small(rod(m, "Ladder", room * V(x, 0, z - 2.2), room * V(x, 8.6, z), 0.24, OAK, wood))
	end
	for i = 1, 7 do
		small(rod(m, "Rung", room * V(6.2, i * 1.07, z - 2.2 + i * 0.27), room * V(7.8, i * 1.07, z - 2.2 + i * 0.27), 0.18, OAK, wood))
	end
	floorLamp(m, room * CFrame.new(6.9, 0, 2.8), LINEN)
	floorLamp(m, room * CFrame.new(-8.4, 0, -2.8), C(128, 160, 158))
	-- A nest of cushions in the front corner, for whoever reads on the floor.
	local nest = room * CFrame.new(-9.4, 0, -6.9)
	Rooms.rug(m, nest, 6.6, 5.4, SEA, LINEN)
	for i, p in { V(-1.6, 0.4, -1), V(1.4, 0.4, -1.2), V(0, 0.4, 1.1) } do
		local at = nest * CFrame.new(p)
		Rooms.cushion(m, at, V(2, 0.5, 2), ({ RUST, OCHRE, MOSS })[i])
		Build.seat(m, "Sit", CFrame.lookAt(at.Position + V(0, 0.25, 0), nest * V(0, 0.65, 0)), V(1.8, 0.2, 1.8))
	end
	gallery(m, room * CFrame.new(w / 2, 6.4, 6.6) * CFrame.Angles(0, math.rad(90), 0), 2)
	ledge(m, room * CFrame.new(-w / 2, 6.2, -5.6) * CFrame.Angles(0, math.rad(-90), 0), 5, random)
end

OWN.Dream = function(m: Instance, room: CFrame, w: number, d: number, tall: number, random: Random)
	-- Long curtains fall from a ring over the big bed.
	local head = room * CFrame.new(0, 9.4, d / 2 - 1.6)
	small(rod(m, "Ring", head.Position, head * V(0, 0.3, 0), 3, BRASS, metal))
	for _, s in { -1, 1 } do
		for i = 0, 4 do
			local top, foot = head * V(s * (0.4 + i * 0.22), 0, 0.6 - i * 0.4), head * V(s * (2.6 + i * 0.16), -8.6, 0.9 - i * 0.62)
			local veil = small(rod(m, "Veil", top, foot, 0.62, C(214, 200, 226), Enum.Material.SmoothPlastic))
			veil.Transparency = 0.2
		end
	end
	-- A moon and three stars on the wall.
	local sky = room * CFrame.new(-w / 2, 7.6, -1.6) * CFrame.Angles(0, math.rad(-90), 0)
	local moon = small(rod(m, "Moon", sky * V(0, 0, -0.05), sky * V(0, 0, -0.25), 2.6, C(255, 214, 150), Enum.Material.Neon))
	moon.Transparency = 0.25
	Build.glow(moon, 16, 0.25, C(255, 220, 170))
	small(rod(m, "Moon", sky * V(0.7, 0.3, -0.1), sky * V(0.7, 0.3, -0.32), 2.1, PLUM, Enum.Material.SmoothPlastic))
	for _, p in { V(-2.4, 0.8, -0.1), V(2.9, 1.2, -0.1), V(2.4, -1.2, -0.1) } do
		small(part(m, "Star", V(0.5, 0.5, 0.1), sky * CFrame.new(p) * CFrame.Angles(0, 0, math.rad(45)), C(255, 214, 150), Enum.Material.Neon))
	end
	Rooms.shelf(m, room * CFrame.new(-w / 2 + 0.9, 0, -7.6) * CFrame.Angles(0, math.rad(-90), 0), 4, 3, random, 0.7)
	Rooms.rug(m, room * CFrame.new(0, 0, 5.4), 12, 7, LINEN, C(128, 118, 150))
	floorLamp(m, room * CFrame.new(w / 2 - 1.6, 0, 2.4), C(206, 190, 224))
	gallery(m, room * CFrame.new(w / 2, 6.6, 6) * CFrame.Angles(0, math.rad(90), 0), 3)
end

function Dress.inside(name: string, m: Instance, room: CFrame, w: number, d: number, tall: number, holes: { Hole }, random: Random)
	panels(m, room, w - 0.1, d - 0.1, PAINT[name])
	for _, x in { -4.4, 4.4 } do
		sconce(m, room * CFrame.new(x, 5.6, -d / 2) * CFrame.Angles(0, math.pi, 0), 0.14)
	end
	for _, x in { -1, 1 } do
		sconce(m, room * CFrame.new(x * w / 2, 5.8, -8.4) * CFrame.Angles(0, math.rad(90 * x), 0), 0.14)
	end
	OWN[name](m, room, w, d, tall, random)
end

-- Boxes of flowers under the front windows, a bench, a wreath and a mat. w and d are the outside of the walls.
function Dress.outside(m: Instance, room: CFrame, w: number, d: number, holes: { Hole }, random: Random)
	local front = room * CFrame.new(0, 0, -d / 2 - 1.1)
	for _, h in holes do
		if h.wall ~= "back" then
			local face = if h.wall == "front" then front * CFrame.new(h.at, 0, 0)
				elseif h.wall == "left" then room * CFrame.new(-w / 2 - 1.1, 0, h.at) * CFrame.Angles(0, math.rad(90), 0)
				else room * CFrame.new(w / 2 + 1.1, 0, h.at) * CFrame.Angles(0, math.rad(-90), 0)
			local at = face * CFrame.new(0, h.low - 0.95, -0.5)
			small(part(m, "Box", V(h.wide + 0.6, 0.8, 1), at, C(98, 70, 50), planks))
			for i = 1, math.floor(h.wide / 1.05) do
				Forest.put(m, ({ "Tulip", "Daisy", "Rose", "Lavender" })[(i + math.floor(h.at)) % 4 + 1], at * CFrame.new(-h.wide / 2 + i * 1.05 - 0.4, 0.3, 0) * CFrame.Angles(0, i, 0), random:NextNumber(1.2, 1.6))
			end
		end
	end
	small(part(m, "Mat", V(4.4, 0.08, 2.6), front * CFrame.new(0, 0.05, -1.4), C(150, 112, 74), Enum.Material.Carpet))
	small(part(m, "Mat", V(3.8, 0.09, 2), front * CFrame.new(0, 0.06, -1.4), C(104, 76, 56), Enum.Material.Carpet))
	-- A wreath over the door.
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		small(egg(m, "Wreath", V(0.75, 0.6, 0.5), front * CFrame.new(math.cos(a) * 0.95, 9.2 + math.sin(a) * 0.95, -0.4) * CFrame.Angles(0, 0, a), if i % 4 == 1 then RUST else MOSS, Enum.Material.LeafyGrass))
	end
end

-- The lookout has no walls to hang a lamp on: they stand on its posts.
function Dress.lookout(m: Instance, room: CFrame, random: Random)
	for _, p in { { -10.4, -7, 45 }, { 10.4, -7, -45 }, { -10.4, 10.4, 135 }, { 10.4, 10.4, -135 } } do
		Rooms.hanging(m, room * V(p[1] * 0.93, 10, p[2] * 0.9), 2.4, 24, 0.3)
	end
	for _, x in { -5, 5 } do
		Rooms.hanging(m, room * V(x, 13, 1.4), 3.2, 28, 0.25)
	end
	for _, x in { -11, 11 } do
		Rooms.bulbs(m, room * V(x, 10, -7.6), room * V(x, 10, 11), 1.2, 16)
		Forest.put(m, "Laurel", room * CFrame.new(x * 0.96, 0, -7), 3)
		for i = 0, 2 do
			Forest.wisteria(m, room * V(x, 10.1, -4 + i * 5), random:NextNumber(1.6, 2.6), random)
		end
	end
	floorLamp(m, room * CFrame.new(-8.6, 0, 6.6), LINEN)
	floorLamp(m, room * CFrame.new(8.6, 0, -4), OCHRE)
end

Dress.floorLamp = floorLamp
return Dress
