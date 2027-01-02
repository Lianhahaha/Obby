--!strict
-- What stands round the sleigh: a platform to board from, Santa's workshop, a fire to wait at, a ring of lights, two
-- nutcrackers at the arch. Christmas.luau lends its strings of bulbs, garlands and gifts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Build = require(script.Parent.Build)
local Cabin = require(script.Parent.Cabin)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)

local Workshop = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, ground, group = Build.part, Build.rod, Build.ball, Build.egg, Build.ground, Build.group
local wood, planks, metal, smooth, cloth = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Metal, Enum.Material.SmoothPlastic, Enum.Material.Carpet
local RED, GREEN, CREAM, GOLD = C(150, 24, 30), C(28, 82, 54), C(150, 140, 122), C(196, 150, 74)
local OAK, WALNUT, HAY = C(150, 122, 94), C(92, 72, 58), C(178, 146, 82)
local S = Land.Station

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

export type Kit = {
	hang: (parent: Instance, a: Vector3, b: Vector3, sag: number, gap: number, width: number, colors: { Color3 }) -> (),
	garland: (parent: Instance, a: Vector3, b: Vector3, thick: number, random: Random, colors: { Color3 }) -> (),
	gift: (parent: Instance, cf: CFrame, size: Vector3, paper: Color3, ribbon: Color3) -> (),
	wreath: (parent: Instance, cf: CFrame, radius: number, random: Random) -> (),
	warm: { Color3 }, many: { Color3 },
}
local PAPERS = { { RED, GOLD }, { GREEN, CREAM }, { C(30, 62, 112), GOLD }, { C(132, 122, 106), RED }, { GOLD, GREEN } }

-- Low boards beside the sleigh, a step up from the grass. Its edge is painted, as on a station.
local function platform(parent: Instance, kit: Kit)
	local m = group(parent, "Platform")
	local from, to, near, far = 100, 176, S.z - 14.2, S.z - 8
	local y = S.y + 0.34
	for i = 0, math.floor((to - from) / 2) - 1 do
		local shade = if i % 3 == 0 then OAK elseif i % 3 == 1 then C(136, 108, 84) else C(160, 130, 100)
		part(m, "Board", V(1.96, 0.3, far - near), CFrame.new(from + 1 + i * 2, y - 0.15, (near + far) / 2), shade, wood)
	end
	for _, z in { near + 0.1, far - 0.1 } do
		part(m, "Beam", V(to - from, 0.6, 0.3), CFrame.new((from + to) / 2, y - 0.38, z), WALNUT, wood)
	end
	small(part(m, "Line", V(to - from, 0.03, 0.34), CFrame.new((from + to) / 2, y + 0.01, far - 0.7), GOLD, smooth))
	-- One broad step toward the arch.
	part(m, "Step", V(13, 0.24, 1.8), CFrame.new(124, S.y + 0.06, near - 0.9), WALNUT, planks)
	if not Config.SleighOpen then
		-- Two posts and a board before the carts, while there are no rides.
		local at = CFrame.lookAt(V(133, y, far - 1.3), V(133, y, near))
		for _, x in { -2.9, 2.9 } do
			rod(m, "Post", at * V(x, 0, 0), at * V(x, 4.1, 0), 0.34, WALNUT, wood)
		end
		Build.sign(m, at * CFrame.new(0, 2.9, 0), V(6.2, 1.9, 0.26), "Coming soon", "The reindeer are resting")
	end
	-- Two benches with their backs to the field, and a chest between them.
	for _, x in { 110, 141, 165 } do
		Build.bench(m, CFrame.lookAt(V(x, y, near + 1.6), V(x, y, far)))
	end
	for i, x in { 118.5, 148.5 } do
		kit.gift(m, CFrame.new(x, y, near + 1.7) * CFrame.Angles(0, i * 0.4, 0), V(2, 1.7, 2), PAPERS[i][1], PAPERS[i][2])
		kit.gift(m, CFrame.new(x + 0.2, y + 1.85, near + 1.7) * CFrame.Angles(0, i * 0.9 + 0.5, 0), V(1.2, 1, 1.2), PAPERS[i + 2][1], PAPERS[i + 2][2])
	end
end

-- A wooden soldier, twice as tall as a person. Looks along -Z.
local function nutcracker(parent: Instance, cf: CFrame, coat: Color3)
	local m = group(parent, "Nutcracker")
	local skin, black = C(164, 118, 88), C(30, 28, 32)
	rod(m, "Base", cf * V(0, -0.4, 0), cf * V(0, 0.7, 0), 3.8, WALNUT, wood)
	small(rod(m, "Base", cf * V(0, 0.7, 0), cf * V(0, 0.85, 0), 3.4, GOLD, metal))
	for _, s in { -1, 1 } do
		rod(m, "Boot", cf * V(s * 0.6, 0.8, 0), cf * V(s * 0.6, 2.4, 0), 0.95, black, smooth).Reflectance = 0.06
		small(part(m, "Toe", V(0.9, 0.5, 1.3), cf * CFrame.new(s * 0.6, 1.05, -0.35), black, smooth))
		rod(m, "Leg", cf * V(s * 0.55, 2.4, 0), cf * V(s * 0.55, 4.6, 0), 0.9, CREAM, smooth)
		small(rod(m, "Arm", cf * V(s * 1.5, 7.3, 0), cf * V(s * 1.65, 4.9, -0.2), 0.72, coat, smooth))
		small(ball(m, "Hand", cf * V(s * 1.66, 4.7, -0.22), 0.75, skin, smooth))
		small(egg(m, "Shoulder", V(1.2, 0.5, 1.2), cf * CFrame.new(s * 1.4, 7.5, 0), GOLD, metal))
		small(ball(m, "Eye", cf * V(s * 0.34, 9.15, -0.86), 0.22, black, smooth))
		small(egg(m, "Beard", V(0.7, 0.24, 0.24), cf * CFrame.new(s * 0.34, 8.72, -0.92) * CFrame.Angles(0, 0, s * 0.35), CREAM, cloth))
	end
	rod(m, "Coat", cf * V(0, 4.4, 0), cf * V(0, 7.7, 0), 2.4, coat, smooth)
	small(rod(m, "Belt", cf * V(0, 5, 0), cf * V(0, 5.4, 0), 2.5, black, smooth))
	small(part(m, "Buckle", V(0.6, 0.5, 0.1), cf * CFrame.new(0, 5.2, -1.26), GOLD, metal))
	for i = 0, 2 do
		for _, s in { -1, 1 } do
			small(ball(m, "Button", cf * V(s * 0.42, 5.9 + i * 0.6, -1.12), 0.24, GOLD, metal))
		end
	end
	rod(m, "Head", cf * V(0, 7.8, 0), cf * V(0, 9.8, 0), 1.8, skin, smooth)
	small(egg(m, "Beard", V(1.5, 1.6, 0.6), cf * CFrame.new(0, 7.9, -0.75), CREAM, cloth))
	small(part(m, "Teeth", V(0.8, 0.26, 0.1), cf * CFrame.new(0, 8.45, -1.04), C(206, 200, 186), smooth))
	rod(m, "Hat", cf * V(0, 9.7, 0), cf * V(0, 11.7, 0), 1.9, black, smooth)
	small(rod(m, "Hat", cf * V(0, 9.75, 0), cf * V(0, 10, 0), 2.05, GOLD, metal))
	small(ball(m, "Plume", cf * V(0, 12, 0), 0.7, coat, cloth))
	small(part(m, "Badge", V(0.7, 0.7, 0.1), cf * CFrame.new(0, 10.8, -0.95) * CFrame.Angles(0, 0, math.rad(45)), GOLD, metal))
end

local function teddy(m: Instance, cf: CFrame, k: number, fur: Color3)
	small(egg(m, "Bear", V(0.8, 0.95, 0.7) * k, cf * CFrame.new(0, 0.45 * k, 0), fur, cloth))
	small(ball(m, "Bear", cf * V(0, 1.12 * k, 0), 0.66 * k, fur, cloth))
	small(ball(m, "Bear", cf * V(0, 1.05 * k, -0.3 * k), 0.26 * k, fur:Lerp(Color3.new(1, 1, 1), 0.35), cloth))
	for _, s in { -1, 1 } do
		small(ball(m, "Bear", cf * V(s * 0.26 * k, 1.42 * k, 0), 0.26 * k, fur, cloth))
		small(egg(m, "Bear", V(0.3, 0.3, 0.6) * k, cf * CFrame.new(s * 0.3 * k, 0.16 * k, -0.36 * k), fur, cloth))
		small(ball(m, "Bear", cf * V(s * 0.12 * k, 1.2 * k, -0.3 * k), 0.07 * k, C(20, 18, 18), smooth))
	end
end

-- The workshop: a bench where toys are made, a wall of them, a stove, and the list of names.
local function cabin(parent: Instance, kit: Kit, random: Random)
	local spot = Land.Workshop
	local at = ground(spot.x, spot.z)
	local cf = CFrame.lookAt(at + V(0, 0.35, 0), V(S.x + 20, at.Y + 0.35, S.z))
	local w, d, tall = 27, 19, 10.4
	local m = group(parent, "Workshop")
	part(m, "Floor", V(w + 0.6, 1.6, d + 0.6), cf * CFrame.new(0, -0.8, 0), C(118, 92, 70), planks)
	part(m, "Porch", V(w + 0.6, 1.4, 5), cf * CFrame.new(0, -0.74, -d / 2 - 2.6), OAK, planks)
	part(m, "Step", V(8, 0.5, 1.8), cf * CFrame.new(0, -0.42, -d / 2 - 5.9), WALNUT, planks)
	local plan: Cabin.Plan = {
		wide = w, deep = d, tall = tall, door = 5.6, roof = C(112, 44, 40), pitch = 44, seed = 512, chimney = 2,
		holes = {
			{ wall = "front", at = -8.4, wide = 5, low = 3, high = 7 }, { wall = "front", at = 8.4, wide = 5, low = 3, high = 7 },
			{ wall = "right", at = 0, wide = 5, low = 3, high = 7 },
		},
	}
	Cabin.build(group(m, "House"), cf, plan)
	local r = group(m, "Inside")
	Rooms.rug(r, cf * CFrame.new(0, 0, -2), 10, 7, C(112, 30, 34), CREAM)
	-- The bench along the back wall, with half-made toys on it.
	local bench = cf * CFrame.new(3.4, 0, d / 2 - 2.2)
	part(r, "Bench", V(15, 0.4, 3), bench * CFrame.new(0, 3, 0), OAK, wood)
	for _, x in { -7, 0, 7 } do
		part(r, "Leg", V(0.6, 2.9, 2.6), bench * CFrame.new(x, 1.45, 0), WALNUT, wood)
	end
	local top = bench * CFrame.new(0, 3.2, 0)
	teddy(r, top * CFrame.new(-5.8, 0, 0) * CFrame.Angles(0, 0.3, 0), 1.2, C(136, 92, 58))
	for i = 0, 2 do -- a train of three cars
		local car = top * CFrame.new(-2.9 + i * 1.5, 0, -0.5)
		small(part(r, "Train", V(1.2, 0.5, 0.8), car * CFrame.new(0, 0.42, 0), ({ RED, GREEN, C(30, 62, 112) })[i + 1], smooth))
		for _, x in { -0.35, 0.35 } do
			small(rod(r, "Wheel", car * V(x, 0.18, -0.46), car * V(x, 0.18, 0.46), 0.36, GOLD, metal))
		end
	end
	small(rod(r, "Train", top * V(-3.2, 0.6, -0.5), top * V(-3.2, 1.2, -0.5), 0.3, C(30, 28, 32), metal))
	for i = 0, 5 do -- blocks
		small(part(r, "Block", V(0.62, 0.62, 0.62), top * CFrame.new(2.2 + (i % 3) * 0.7 + (i // 3) * 0.3, 0.31 + (i // 3) * 0.62, 0.3) * CFrame.Angles(0, i * 0.3, 0), ({ RED, GOLD, GREEN, CREAM })[i % 4 + 1], wood))
	end
	kit.gift(r, top * CFrame.new(5.6, 0, 0), V(1.7, 1.3, 1.5), RED, GOLD)
	small(rod(r, "Ribbon", top * V(4, 0.3, -0.8), top * V(4.6, 0.3, -0.8), 0.6, GREEN, cloth))
	for i = -1, 1 do
		Rooms.stool(r, cf * CFrame.new(3.4 + i * 4.4, 0, d / 2 - 5), if i == 0 then GREEN else RED)
	end
	-- Two long boards over it, full of toys.
	for row = 0, 1 do
		local board = cf * CFrame.new(3.4, 5.7 + row * 2.2, d / 2 - 0.9)
		small(part(r, "Shelf", V(14, 0.22, 1.5), board, WALNUT, wood))
		for i = 0, 7 do
			local here = board * CFrame.new(-6.2 + i * 1.78, 0.11, 0) * CFrame.Angles(0, random:NextNumber(-0.3, 0.3), 0)
			local kind = (i + row * 3) % 4
			if kind == 0 then
				teddy(r, here, 0.95, ({ C(136, 92, 58), C(196, 170, 134), C(92, 66, 52) })[(i + row) % 3 + 1])
			elseif kind == 1 then
				small(ball(r, "Toy", here * V(0, 0.5, 0), 1, ({ RED, C(30, 62, 112) })[row + 1], smooth))
				small(rod(r, "Toy", here * V(-0.04, 0.5, 0), here * V(0.04, 0.5, 0), 1.03, CREAM, smooth))
			elseif kind == 2 then
				kit.gift(r, here, V(1, 0.9, 1), PAPERS[(i + row) % 5 + 1][1], PAPERS[(i + row) % 5 + 1][2])
			else -- a drum
				small(rod(r, "Drum", here * V(0, 0, 0), here * V(0, 0.8, 0), 1.1, RED, smooth))
				small(rod(r, "Drum", here * V(0, 0.76, 0), here * V(0, 0.88, 0), 1.18, GOLD, metal))
				small(rod(r, "Drum", here * V(0, 0.86, 0), here * V(0, 0.92, 0), 1, CREAM, smooth))
			end
		end
	end
	Rooms.stove(r, cf * CFrame.new(-w / 2 + 2.4, 0, 2) * CFrame.Angles(0, math.rad(-90), 0), tall + 4)
	Rooms.sofa(r, cf * CFrame.new(-8.6, 0, -5.4) * CFrame.Angles(0, math.rad(160), 0), 4.6, C(112, 36, 38), CREAM)
	-- Santa's desk with the list of names, long enough to reach the floor.
	local desk = cf * CFrame.new(9.4, 0, -2.6) * CFrame.Angles(0, math.rad(90), 0)
	part(r, "Desk", V(5.4, 0.35, 2.7), desk * CFrame.new(0, 2.9, 0), WALNUT, wood)
	for _, x in { -2.2, 2.2 } do
		part(r, "Desk", V(0.9, 2.8, 2.3), desk * CFrame.new(x, 1.4, 0), WALNUT, wood)
	end
	local list = small(part(r, "List", V(1.6, 0.04, 2.2), desk * CFrame.new(0, 3.1, -0.3), C(196, 178, 140), smooth))
	small(part(r, "List", V(1.6, 3, 0.04), desk * CFrame.new(0, 1.62, -1.4), C(196, 178, 140), smooth))
	for i = 0, 5 do
		small(part(r, "Name", V(1.1 - (i * 3 % 4) * 0.12, 0.05, 0.02), desk * CFrame.new(-0.1, 2.8 - i * 0.42, -1.43), C(92, 60, 44), smooth))
	end
	list.Name = "List"
	Rooms.candles(r, desk * CFrame.new(-1.9, 3.08, 0.4), 3)
	Rooms.mug(r, desk * V(1.6, 3.08, 0.3), RED)
	for i = 0, 5 do
		local pair = PAPERS[i % 5 + 1]
		kit.gift(r, cf * CFrame.new(10.6 - (i % 3) * 1.7, (i // 3) * 1.45, 4.6 - (i // 3) * 0.1) * CFrame.Angles(0, i * 0.5, 0), V(1.5, 1.4, 1.5), pair[1], pair[2])
	end
	for _, p in { V(-6, 0, 0), V(5, 0, 1) } do
		Rooms.hanging(r, cf * (p + V(0, tall - 0.2, 0)), 2, 26, 0.2)
	end
	-- Outside: lights along the eaves, a wreath over the door, canes of light on the porch, a letter box.
	local front = cf * CFrame.new(0, 0, -d / 2 - 1)
	kit.hang(m, front * V(-w / 2, tall - 0.4, -1), front * V(0, tall - 0.4, -1), 0.5, 1.1, 0.34, kit.many)
	kit.hang(m, front * V(0, tall - 0.4, -1), front * V(w / 2, tall - 0.4, -1), 0.5, 1.1, 0.34, kit.many)
	kit.wreath(m, front * CFrame.new(0, 9.2, -0.4), 1.2, random)
	for _, s in { -1, 1 } do
		kit.garland(m, front * V(s * 5.9, 2.5, -0.4), front * V(s * 10.9, 2.5, -0.4), 0.7, random, kit.warm)
		Rooms.plant(m, front * CFrame.new(s * 4.4, 0, -1.2), "Laurel", 3.6, RED)
		rod(m, "Post", front * V(s * 12.6, 0, -3.6), front * V(s * 12.6, 4, -3.6), 0.4, WALNUT, wood)
		Build.lamp(m, front * CFrame.new(s * 12.6, 3.9, -3.6), 0.1, Build.Warm, 26, true)
	end
	Build.bench(m, front * CFrame.new(8.4, 0, -1.4))
	Build.sign(m, front * CFrame.new(0, 12.4, -0.8), V(9, 2.4, 0.3), "Santa's workshop", "Come in, the stove is warm")
	local box = cf * CFrame.new(-8, -0.5, -d / 2 - 9)
	rod(m, "Letters", box * V(0, -0.6, 0), box * V(0, 2.6, 0), 0.5, WALNUT, wood)
	part(m, "Letters", V(1.9, 1.6, 1.5), box * CFrame.new(0, 3.3, 0), RED, wood)
	small(rod(m, "Letters", box * V(-0.95, 4.1, 0), box * V(0.95, 4.1, 0), 1.5, RED, wood))
	small(part(m, "Slot", V(1.1, 0.14, 0.06), box * CFrame.new(0, 3.6, -0.77), C(20, 18, 18), smooth))
	small(part(m, "Letter", V(0.8, 0.5, 0.03), box * CFrame.new(0.1, 3.75, -0.8) * CFrame.Angles(-0.3, 0, 0.12), C(206, 196, 172), smooth))
end

-- A ring of posts and strings round the clearing. It opens for the path, the sleigh and the buildings.
local function ring(parent: Instance, kit: Kit)
	local m = group(parent, "Ring")
	local last: Vector3? = nil
	for i = 0, 46 do
		local a = i / 46 * math.pi * 2
		local x, z = S.x + math.cos(a) * 74, S.z + math.sin(a) * 74
		local near = math.sqrt((x - Land.Workshop.x) ^ 2 + (z - Land.Workshop.z) ^ 2)
		if math.abs(z - S.z) < 27 or Land.pathDistance(x, z) < 7 or near < 24 then
			last = nil
			continue
		end
		local foot = ground(x, z)
		rod(m, "Post", foot - V(0, 1, 0), foot + V(0, 5.2, 0), 0.42, WALNUT, wood)
		small(ball(m, "Knob", foot + V(0, 5.3, 0), 0.6, GOLD, metal))
		local top = foot + V(0, 5, 0)
		if last then
			kit.hang(m, last, top, 1, 1.9, 0.34, if i % 2 == 0 then kit.warm else kit.many)
		end
		last = top
	end
end

function Workshop.fire(parent: Instance, x: number, z: number, seats: number, far: number)
	local m = group(parent, "Fireplace")
	local at = ground(x, z)
	local random = Random.new(math.floor(x))
	for i = 1, 11 do
		local a = i / 11 * math.pi * 2
		Forest.rock(m, if i % 2 == 0 then "StoneFlat" else "Stone", ground(x + math.cos(a) * 2.5, z + math.sin(a) * 2.5), random:NextNumber(0.9, 1.3), random)
	end
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2
		local out = V(math.cos(a), 0, math.sin(a))
		small(rod(m, "Wood", at + out * 1.4 + V(0, 0.2, 0), at + out * 0.2 + V(0, 1.9, 0), 0.42, Build.Bark, wood))
	end
	local ember = small(part(m, "Ember", V(1.3, 0.4, 1.3), CFrame.new(at + V(0, 0.35, 0)), C(255, 120, 50), Enum.Material.Neon))
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat = 7, 11
	fire.Color, fire.SecondaryColor = C(255, 164, 82), C(214, 70, 34)
	fire.Parent = ember
	local sparks = Instance.new("ParticleEmitter")
	sparks.Rate, sparks.Lifetime = 9, NumberRange.new(1.2, 2.8)
	sparks.Speed, sparks.SpreadAngle = NumberRange.new(4, 8), Vector2.new(16, 16)
	sparks.Acceleration, sparks.Drag = V(-2, 1.4, 1.2), 0.7
	sparks.Size, sparks.LightEmission, sparks.LightInfluence, sparks.Brightness = NumberSequence.new(0.12, 0.03), 1, 0, 3
	sparks.Color = ColorSequence.new(C(255, 190, 96), C(255, 84, 30))
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Parent = ember
	local light = Build.glow(ember, 30, 0.5, C(255, 158, 84))
	light.Name = "FireLight"
	light:AddTag("FireLight")
	for i = 1, seats do
		local a = (i - 0.5) / seats * math.pi * 2
		local spot = ground(x + math.cos(a) * far, z + math.sin(a) * far)
		local cf = CFrame.lookAt(spot, V(x, spot.Y, z))
		local log = rod(m, "Log", cf * V(-2.6, 0.85, 0), cf * V(2.6, 0.85, 0), 1.6, C(200, 184, 172), wood)
		log.MaterialVariant = "RedBark"
		for _, s in { -1.25, 1.25 } do
			Build.seat(m, "Sit", cf * CFrame.new(s, 1.75, 0), V(2, 0.2, 1.6))
		end
	end
end

function Workshop.build(parent: Instance, kit: Kit)
	local random = Random.new(2412)
	platform(parent, kit)
	cabin(parent, kit, random)
	ring(parent, kit)
	local a, b = Land.Paths[2][2], Land.Paths[2][3]
	local from, to = V(a[1], 0, a[2]), V(b[1], 0, b[2])
	local along = (to - from).Unit
	local across = V(-along.Z, 0, along.X)
	for i, s in { -1, 1 } do
		local p = to - along * 11 + across * s * 12.6
		local foot = ground(p.X, p.Z)
		nutcracker(parent, CFrame.lookAt(foot, foot - along), if i == 1 then RED else C(30, 62, 112))
	end
	Workshop.fire(parent, Land.SantaFire.x, Land.SantaFire.z, 5, 7.4)
	-- Hay and a trough for the reindeer.
	local m = group(parent, "Hay")
	for i, p in { { 188, 104, 0.3, 0 }, { 192, 105.5, -0.4, 0 }, { 190, 104.8, 0.1, 1.9 } } do
		part(m, "Hay", V(3.6, 1.9, 2.2), CFrame.new(ground(p[1], p[2]) + V(0, 0.9 + p[4], 0)) * CFrame.Angles(0, p[3], 0), HAY, Enum.Material.Grass)
		for _, s in { -0.9, 0.9 } do
			small(part(m, "Twine", V(0.1, 1.94, 2.24), CFrame.new(ground(p[1], p[2]) + V(0, 0.9 + p[4], 0)) * CFrame.Angles(0, p[3], 0) * CFrame.new(s, 0, 0), C(112, 84, 52), cloth))
		end
		if i == 1 then
			local t = CFrame.new(ground(183, 104.4))
			part(m, "Trough", V(4.6, 0.3, 1.9), t * CFrame.new(0, 0.9, 0), WALNUT, planks)
			for _, s in { -1, 1 } do
				part(m, "Trough", V(4.6, 1, 0.2), t * CFrame.new(0, 1.3, s * 0.95), WALNUT, planks)
				part(m, "Trough", V(0.2, 1, 1.9), t * CFrame.new(s * 2.3, 1.3, 0), WALNUT, planks)
				part(m, "Leg", V(0.3, 1.2, 1.7), t * CFrame.new(s * 1.8, 0.3, 0), WALNUT, wood)
			end
			for k = 0, 8 do -- carrots
				small(egg(m, "Carrot", V(0.26, 0.26, 1.1), t * CFrame.new(-1.7 + k * 0.42, 1.25 + (k % 2) * 0.15, 0) * CFrame.Angles(0, k * 1.3, 0), C(206, 98, 34), smooth))
			end
		end
	end
	-- Red roses and white hydrangeas grow along the way in.
	for i = 1, 26 do
		local s = if i % 2 == 0 then 1 else -1
		local p = to - along * (6 + i * 1.5) + across * s * (8.4 + (i % 3) * 0.8)
		Forest.put(m, if i % 4 < 2 then "Rose" else "Hydrangea", CFrame.new(ground(p.X, p.Z)) * CFrame.Angles(0, i * 1.7, 0), random:NextNumber(1.8, 2.5))
	end
end

return Workshop
