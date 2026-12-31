--!strict
-- Five small places beside the forest path, each for another way of doing nothing: hammocks, a picnic with a game, a camp
-- with tents, swings in a meadow of flowers, and a lily pond with deck chairs. Land.Nooks says where; no tree grows there.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local Build = require(script.Parent.Build)
local Fairy = require(script.Parent.Fairy)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)
local Square = require(script.Parent.Square)
local Woodland = require(script.Parent.Woodland)
local Workshop = require(script.Parent.Workshop)

local Nooks = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, egg, ground, group, small = Build.part, Build.rod, Build.egg, Build.ground, Build.group, Fairy.small
local wood, planks, cloth, smooth = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Fabric, Enum.Material.SmoothPlastic
local WALNUT, OAK, LINEN = C(92, 68, 50), C(176, 138, 96), C(222, 208, 180)
local SEA, OCHRE, RUST, MOSS = C(58, 104, 108), C(196, 146, 66), C(160, 82, 50), C(98, 118, 70)
local TAU = math.pi * 2

-- A place on the ground, seen from the middle of the nook. Turned so that -Z looks along the frame.
local function on(cf: CFrame, x: number, z: number, turn: number?): CFrame
	local p = cf * V(x, 0, z)
	return CFrame.new(p.X, Land.height(p.X, p.Z), p.Z) * cf.Rotation * CFrame.Angles(0, math.rad(turn or 0), 0)
end

-- Flowers in drifts of one kind, where butterflies like to sit (Wings.luau).
local function drift(m: Instance, at: Vector3, name: string, count: number, wide: number, tall: number, random: Random)
	for _ = 1, count do
		local a, r = random:NextNumber(0, TAU), wide * math.sqrt(random:NextNumber())
		local p = ground(at.X + math.cos(a) * r, at.Z + math.sin(a) * r)
		local f = Forest.put(m, name, CFrame.new(p - V(0, 0.12, 0)) * CFrame.Angles(0, random:NextNumber(0, TAU), 0), tall * random:NextNumber(0.8, 1.2))
		CollectionService:AddTag(f, "Perch")
	end
end

local FLOWERS = { "Cosmos", "Lavender", "BluePoppy", "Iris", "Bellflower", "Tulip", "Delphinium" }
-- A wreath of flowers and ferns round the edge, open toward the path.
local function edge(m: Instance, cf: CFrame, r: number, random: Random)
	for i = 0, 13 do
		local a = i / 14 * TAU
		if math.cos(a) > 0.8 then
			continue -- the way in
		end
		local p = (cf * CFrame.Angles(0, a, 0)) * V(0, 0, -r)
		if i % 3 == 0 then
			Forest.put(m, "Fern", CFrame.new(ground(p.X, p.Z) - V(0, 0.2, 0)) * CFrame.Angles(0, i, 0), random:NextNumber(2.4, 3.2))
		else
			drift(m, p, FLOWERS[i % #FLOWERS + 1], 6, 2.2, if FLOWERS[i % #FLOWERS + 1] == "Delphinium" then 4 else 2.2, random)
		end
	end
end

-- A lantern on a crook, warm and low.
local function crook(m: Instance, at: CFrame)
	rod(m, "Post", at * V(0, -1.2, 0), at * V(0, 8.4, 0), 0.34, WALNUT, wood)
	small(rod(m, "Arm", at * V(0, 8.2, 0), at * V(0, 8.8, -1.8), 0.24, WALNUT, wood))
	Rooms.hanging(m, at * V(0, 8.7, -1.7), 1.2, 20, 0.07)
end

local function board(m: Instance, cf: CFrame, r: number, words: string, less: string)
	local at = on(cf, 6.4, -r + 1.5, 0)
	for _, x in { -2.5, 2.5 } do
		rod(m, "Post", at * V(x, -1.2, 0), at * V(x, 5, 0), 0.4, WALNUT, wood)
	end
	Build.sign(m, at * CFrame.new(0, 4, 0), V(6.2, 1.9, 0.3), words, less)
end

local List: { [string]: (Instance, CFrame, Random) -> () } = {}

List.hammocks = function(m: Instance, cf: CFrame, random: Random)
	for i, c in { SEA, OCHRE, MOSS } do
		Square.hammock(group(m, "Hammock"), on(cf, ({ -8, 0, 8 })[i], ({ 1, 8.4, 1 })[i], ({ 78, 0, -78 })[i]), c)
	end
	-- A slice of a trunk for cups and a book.
	local t = on(cf, 0, 0.6)
	local round = rod(m, "Table", t * V(0, -0.5, 0), t * V(0, 1.5, 0), 3.4, C(200, 184, 172), wood)
	round.MaterialVariant = "RedBark"
	small(rod(m, "Top", t * V(0, 1.5, 0), t * V(0, 1.58, 0), 3.1, C(190, 152, 108), wood))
	Rooms.mug(m, t * V(0.7, 1.58, 0.4), SEA)
	Rooms.mug(m, t * V(-0.6, 1.58, 0.7), RUST)
	small(part(m, "Book", V(0.9, 0.2, 1.2), t * CFrame.new(-0.3, 1.68, -0.6) * CFrame.Angles(0, 0.5, 0), C(66, 84, 72), Enum.Material.Leather))
	crook(m, on(cf, -5, -7, 30))
	crook(m, on(cf, 11, 9, 150))
	Rooms.rug(m, on(cf, 0, 0.6) * CFrame.new(0, 0.06, 0), 9, 7, SEA, LINEN)
	for k, s in { -1, 1 } do
		local c = on(cf, s * 2.9, 0.4) * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, math.rad(s * 90), 0)
		Rooms.cushion(m, c, V(1.9, 0.5, 1.9), if k == 1 then OCHRE else MOSS)
		Build.seat(m, "Sit", c * CFrame.new(0, 0.34, 0), V(1.7, 0.2, 1.7))
	end
end

-- A line of small lights from crook to crook.
local function lights(m: Instance, a: CFrame, b: CFrame, count: number)
	Rooms.bulbs(m, a * V(0, 8.6, 0), b * V(0, 8.6, 0), 1.1, count)
end

List.picnic = function(m: Instance, cf: CFrame, random: Random)
	for i, s in { { -6, -1, 24, RUST }, { -3, 9, -30, SEA } } :: { any } do
		local at = on(cf, s[1], s[2], s[3])
		-- Checked cloth.
		small(part(m, "Blanket", V(8, 0.1, 6.6), at * CFrame.new(0, 0.12, 0), LINEN, cloth))
		for k = -1, 1 do
			small(part(m, "Blanket", V(1.1, 0.1, 6.6), at * CFrame.new(k * 2.6, 0.135, 0), s[4], cloth))
			small(part(m, "Blanket", V(8, 0.1, 0.95), at * CFrame.new(0, 0.15, k * 2.2), s[4]:Lerp(LINEN, 0.3), cloth))
		end
		for k, x in { { -2.7, -1.9, 200 }, { 2.7, -1.8, 160 }, { -2.6, 2, -20 }, { 2.6, 2, 20 } } :: { any } do
			local c = at * CFrame.new(x[1], 0.42, x[2]) * CFrame.Angles(0, math.rad(180 + x[3]), 0)
			Rooms.cushion(m, c, V(1.8, 0.45, 1.8), ({ OCHRE, SEA, MOSS, RUST })[(k + i) % 4 + 1])
			Build.seat(m, "Sit", c * CFrame.new(0, 0.32, 0), V(1.7, 0.2, 1.7))
		end
		-- Basket, bread, cups.
		small(egg(m, "Basket", V(1.9, 1.3, 1.3), at * CFrame.new(-0.4, 0.6, 0.5), C(158, 116, 68), Enum.Material.Fabric))
		small(part(m, "Napkin", V(1.3, 0.12, 1.5), at * CFrame.new(-0.4, 1.2, 0.5) * CFrame.Angles(0, 0.3, 0.1), LINEN, cloth))
		small(egg(m, "Bread", V(0.7, 0.4, 1.5), at * CFrame.new(0.9, 0.4, 0.2) * CFrame.Angles(0, 0.6, 0), C(188, 128, 66), Enum.Material.Sandstone))
		Rooms.mug(m, at * V(0.6, 0.2, -0.8), SEA)
		Rooms.mug(m, at * V(-0.9, 0.2, -0.9), OCHRE)
	end
	Square.four(m, on(cf, 7.6, 4.5, -60), 3)
	crook(m, on(cf, -11, 4, -90))
	crook(m, on(cf, 12, -3, 60))
	lights(m, on(cf, -11, 4), on(cf, 12, -3), 20)
end

-- A tent of canvas over a ridge pole, open at the front (-Z). Cushions and a lamp inside; room for two.
local function tent(m: Instance, at: CFrame, color: Color3)
	local W, H, L = 4.6, 7.4, 10
	local slope = math.atan2(H, W)
	local side = math.sqrt(W * W + H * H)
	for _, s in { -1, 1 } do
		for i = 0, 3 do -- four strips, so the cloth is not one flat sheet
			local p = part(m, "Canvas", V(0.14, side, L / 4 + 0.03), at * CFrame.new(s * W / 2, H / 2, -L / 2 + (i + 0.5) * L / 4) * CFrame.Angles(0, 0, s * (math.pi / 2 - slope)), color:Lerp(LINEN, if i % 2 == 0 then 0.1 else 0.55), cloth)
			p.CanTouch = false
		end
		rod(m, "Pole", at * V(s * (W + 0.3), -0.8, -L / 2 - 0.1), at * V(-s * 0.35, H + 0.6, -L / 2 - 0.1), 0.26, WALNUT, wood)
		rod(m, "Pole", at * V(s * (W + 0.3), -0.8, L / 2 + 0.1), at * V(-s * 0.35, H + 0.6, L / 2 + 0.1), 0.26, WALNUT, wood)
		small(rod(m, "Rope", at * V(s * W * 0.5, H * 0.5, 0), at * V(s * (W + 3), 0.1, 0), 0.07, LINEN, cloth))
		-- The flaps of the door, tied back.
		small(egg(m, "Flap", V(1.1, 5.4, 0.4), at * CFrame.new(s * 2.9, 2.8, -L / 2) * CFrame.Angles(0, 0, s * (math.pi / 2 - slope)), LINEN, cloth))
		Rooms.cushion(m, at * CFrame.new(s * 1.5, 0.5, 1.6), V(2.2, 0.5, 2.4), if s < 0 then SEA else OCHRE)
		Build.seat(m, "Sit", at * CFrame.new(s * 1.5, 0.85, 1.5), V(1.9, 0.2, 1.9))
	end
	for i = 0, 5 do -- the back wall, boards of cloth that follow the slope
		local x = (i - 2.5) * W * 2 / 6
		local tall = H * (1 - math.abs(x) / W) - 0.1
		small(part(m, "Back", V(W / 3 + 0.02, tall, 0.1), at * CFrame.new(x, tall / 2, L / 2 - 0.1), color:Lerp(LINEN, 0.35), cloth))
	end
	small(rod(m, "Ridge", at * V(0, H + 0.05, -L / 2 - 0.8), at * V(0, H + 0.05, L / 2 + 0.6), 0.24, WALNUT, wood))
	Rooms.rug(m, at * CFrame.new(0, 0.1, -0.2), 6.6, 8.6, color, LINEN)
	Rooms.hanging(m, at * V(0, H - 0.2, 0.6), 0.9, 14, 0.09)
end

List.camp = function(m: Instance, cf: CFrame, random: Random)
	local fire = on(cf, 0, -1.5).Position
	Workshop.fire(m, fire.X, fire.Z, 4, 6.4)
	tent(group(m, "Tent"), on(cf, -8.2, 10.4, 28), SEA)
	tent(group(m, "Tent"), on(cf, 7.6, 11, -26), RUST)
	-- A kettle on three legs beside the fire, and mugs on a stump.
	local pot = on(cf, 3.8, -1.2)
	for k = 0, 2 do
		small(rod(m, "Leg", pot * V(math.cos(k * 2.09) * 1.3, 0, math.sin(k * 2.09) * 1.3), pot * V(0, 3.4, 0), 0.12, Build.Iron, Enum.Material.Metal))
	end
	small(rod(m, "Chain", pot * V(0, 3.3, 0), pot * V(0, 2.1, 0), 0.05, Build.Iron, Enum.Material.Metal))
	Rooms.kettle(m, pot * V(0, 1.2, 0), C(120, 128, 134))
	local stump = on(cf, 0.6, 7.4)
	Forest.rock(m, "Stump", stump.Position, 2, random)
	Rooms.mug(m, stump * V(0.3, 1.7, 0), RUST)
	-- Wood for the evening, and a line of lights from tent to tent.
	local pile = on(cf, 12.4, 0, 80)
	for r = 0, 2 do
		for i = 0, 4 - r do
			small(rod(m, "Firewood", pile * V((i - (4 - r) / 2) * 0.92, 0.45 + r * 0.8, -1.4), pile * V((i - (4 - r) / 2) * 0.92, 0.45 + r * 0.8, 1.4), 0.88, C(164, 128, 92), wood))
		end
	end
	local a, b = on(cf, -13, 1).Position + V(0, 9.6, 0), on(cf, 12.6, 4).Position + V(0, 9.6, 0)
	for _, p in { a, b } do
		rod(m, "Post", p - V(0, 10.8, 0), p, 0.4, WALNUT, wood)
	end
	Rooms.bulbs(m, a, b, 1.6, 22)
end

List.swings = function(m: Instance, cf: CFrame, random: Random)
	Square.bower(group(m, "Bower"), on(cf, 0, 7.4), random)
	-- The meadow in front of it, with a trodden way through.
	for i = 0, 11 do
		local a = math.rad(-200 + i * 20)
		local r = 6 + (i % 3) * 2.6
		local p = cf * V(math.cos(a) * r * 1.2, 0, math.sin(a) * r * 0.75 - 1)
		if math.abs((cf:PointToObjectSpace(p)).X) > 3 then
			drift(m, p, FLOWERS[i % 5 + 1], 7, 2, 2, random)
		end
	end
	Build.bench(m, on(cf, -11.4, 3, -100))
	Square.telescope(m, on(cf, 11.4, 2, 40))
end

List.pond = function(m: Instance, cf: CFrame, random: Random)
	local at = on(cf, 0, 2)
	local mid = at.Position
	local bed = small(rod(m, "Bed", mid - V(0, 0.6, 0), mid + V(0, 0.22, 0), 17.4, C(34, 92, 98), smooth))
	bed.Material = Enum.Material.Slate
	local water = small(rod(m, "Water", mid + V(0, 0.22, 0), mid + V(0, 0.42, 0), 17.6, C(48, 112, 116), smooth))
	water.Transparency, water.Reflectance = 0.12, 0.24
	for i = 0, 26 do
		local a = i / 27 * TAU
		local p = mid + V(math.cos(a), 0, math.sin(a)) * (9 + math.sin(i * 2.6) * 0.35)
		Forest.rock(m, if i % 3 == 0 then "StoneFlat" else "Stone", p, 1 + (i * 7 % 5) * 0.14, random)
	end
	for i = 1, 11 do -- lily pads, and a flower on every third
		local a, r = i * 2.4, 1.6 + (i * 5 % 11) * 0.52
		local p = mid + V(math.cos(a) * r, 0.45, math.sin(a) * r)
		small(rod(m, "Pad", p, p + V(0, 0.06, 0), 1.2 + (i % 3) * 0.35, C(74, 112, 58):Lerp(C(110, 138, 66), (i % 4) / 4), smooth))
		if i % 3 == 0 then
			for k = 0, 5 do
				small(egg(m, "Lotus", V(0.34, 0.12, 0.72), CFrame.new(p + V(0, 0.16, 0)) * CFrame.Angles(0, k / 6 * TAU, 0) * CFrame.new(0, 0.08, -0.3) * CFrame.Angles(math.rad(30), 0, 0), if i % 2 == 0 then C(240, 232, 214) else C(238, 206, 142), smooth))
			end
			local heart = small(egg(m, "Wick", V(0.18, 0.3, 0.18), CFrame.new(p + V(0, 0.34, 0)), Build.Flame, Enum.Material.Neon))
			if i == 6 then
				Build.glow(heart, 16, 0.1, C(255, 206, 140))
			end
		end
	end
	for i = 0, 5 do
		local a = 0.4 + i * 0.36
		local p = (at * CFrame.Angles(0, a - 1.3, 0)) * V(0, 0, 10) -- on the far side, clear of the pier
		Forest.put(m, if i % 2 == 0 then "Iris" else "Fern", CFrame.new(ground(p.X, p.Z)), 3)
	end
	-- A little pier from the near side, and two chairs that lean back.
	local pier = at * CFrame.new(0, 0, -8.4)
	for i = 0, 6 do
		part(m, "Pier", V(5.4, 0.24, 1.16), pier * CFrame.new(0, 0.86, -1.8 + i * 1.2), OAK:Lerp(WALNUT, (i % 3) * 0.16), planks)
	end
	for _, x in { -2.4, 2.4 } do
		for _, z in { -2, 5.6 } do
			rod(m, "Pile", pier * V(x, -1, z), pier * V(x, 1.5, z), 0.5, WALNUT, wood)
		end
	end
	for _, s in { -1, 1 } do
		local c = on(cf, s * 11.6, -4.5, s * 52 + 180)
		for _, x in { -1.1, 1.1 } do
			small(rod(m, "Frame", c * V(x, 0.1, -2.2), c * V(x, 3.6, 1.9), 0.24, WALNUT, wood))
			small(rod(m, "Frame", c * V(x, 0.1, 1.5), c * V(x, 1.7, -0.4), 0.24, WALNUT, wood))
		end
		for i = 0, 7 do
			small(part(m, "Slat", V(2.3, 0.12, 0.5), c * CFrame.new(0, 1.1 + math.max(0, i - 3) * 0.42, -1.6 + i * 0.44) * CFrame.Angles(math.rad(if i > 3 then -44 else -6), 0, 0), if i % 2 == 0 then LINEN else SEA, cloth))
		end
		Build.seat(m, "Sit", c * CFrame.new(0, 1.35, -0.8), V(2, 0.2, 1.8))
	end
	Build.bench(m, on(cf, 0, 13.4, 0))
	crook(m, on(cf, -6, 12.4, -160))
end

local WORDS = {
	hammocks = { "Hammocks", "Lie down a while" }, picnic = { "The picnic", "Sit, eat, play a game" }, camp = { "The camp", "Two tents and a fire" },
	swings = { "The swings", "Mind the flowers" }, pond = { "Lily pond", "Quiet water" },
}

function Nooks.build(parent: Instance)
	local all = group(parent, "Nooks")
	for i, n in Land.Nooks do
		local random = Random.new(500 + i)
		local m = group(all, n.name)
		local mid = ground(n.x, n.z)
		local cf = CFrame.lookAt(mid, V(n.from[1], mid.Y, n.from[2]))
		List[n.name](m, cf, random)
		edge(m, cf, n.r - 1.5, random)
		board(m, cf, n.r, WORDS[n.name][1], WORDS[n.name][2])
		-- Two urns at the way in, light through the leaves, and fireflies.
		for k, x in { -3.9, 3.9 } do
			Fairy.urn(m, on(cf, x, -n.r + (if k == 1 then 2.6 else 4.4), k * 40), 2.1, i, 1.9)
		end
		Woodland.shaft(m, on(cf, -3, 3).Position, 8, 0.16)
		Woodland.fireflies(m, mid + V(0, 4, 0), V(n.r * 1.7, 6, n.r * 1.7), 4)
		-- Somebody small lives behind every one of them.
		local home = on(cf, -n.r + 3, 8, -60)
		for k = 0, 2 do
			Fairy.toadstool(m, home * CFrame.new(k * 1.1 - 1, 0, (k % 2) * 0.8), 1.5 - k * 0.35, if i % 2 == 0 then C(120, 52, 34) else C(46, 90, 84), i % 2 == 1)
		end
		local cap = m:FindFirstChild("Cap", true) :: BasePart?
		if cap then
			Fairy.home(cap)
		end
	end
end

return Nooks
