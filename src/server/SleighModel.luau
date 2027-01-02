--!strict
-- Six reindeer, Santa's sleigh and three farm sledges. Every car faces its own -Z with its feet at y = 0.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Build = require(script.Parent.Build)
local Flight = require(ReplicatedStorage:WaitForChild("Shared").Flight)

local SleighModel = {}

local Parts = game:GetService("ServerStorage"):WaitForChild("SleighParts") -- assets/Sleigh.rbxm

local RED, GREEN = Color3.fromRGB(118, 22, 28), Color3.fromRGB(30, 70, 52)
local GOLD = Color3.fromRGB(212, 170, 92)
local HIDE, IVORY, OAK = Color3.fromRGB(74, 40, 26), Color3.fromRGB(176, 166, 146), Color3.fromRGB(104, 74, 52)
local V = Vector3.new

local function loose(p: Part): Part
	p.CanCollide = false
	return p
end

local function reindeer(car: Model, base: CFrame, first: boolean)
	local core = (car.PrimaryPart :: BasePart).CFrame
	local deer = (Parts:FindFirstChild("Deer") :: Model):Clone()
	for _, p in deer:GetChildren() do
		if p:IsA("BasePart") then
			local hip = p:GetAttribute("Hip") :: Vector3?
			p.CFrame = base * p.CFrame
			if hip then
				-- A gallop: the front pair and the back pair take turns, each leg a little after its neighbour.
				p:SetAttribute("Hip", core:PointToObjectSpace(base * hip))
				p:SetAttribute("Stride", (if hip.Z > 0 then math.pi else 0) + (if hip.X > 0 then 0.5 else 0))
			end
			p.Parent = car
		end
	end
	deer:Destroy()
	local function egg(name: string, size: Vector3, at: Vector3, tilt: number, color: Color3, material: Enum.Material): Part
		return Build.egg(car, name, size, base * CFrame.new(at) * CFrame.Angles(math.rad(tilt), 0, 0), color, material)
	end
	if first then
		local nose = loose(Build.ball(car, "Nose", base * V(0, 4.5, -4.2), 0.52, Color3.fromRGB(255, 44, 36), Enum.Material.Neon))
		Build.glow(nose, 12, 0.35, Color3.fromRGB(255, 90, 70))
	end
	-- Harness: each strap is a flat disc a finger wider than the body it goes round.
	local leather = Enum.Material.Leather
	egg("Cloth", V(2.3, 1.9, 2.1), V(0, 4.44, 0.7), 0, RED, Enum.Material.Fabric)
	egg("Hem", V(2.34, 1.96, 0.3), V(0, 4.42, -0.18), 0, GOLD, Enum.Material.Fabric)
	egg("Hem", V(2.32, 1.9, 0.3), V(0, 4.42, 1.58), 0, GOLD, Enum.Material.Fabric)
	egg("Girth", V(2.26, 2.86, 0.36), V(0, 3.91, 0.7), 0, HIDE, leather)
	for _, side in { -1, 1 } do
		loose(Build.rod(car, "Trace", base * V(side * 1.24, 4.05, -0.9), base * V(side * 1.14, 3.95, 0.7), 0.15, HIDE, leather))
		loose(Build.rod(car, "Trace", base * V(side * 1.14, 3.95, 0.7), base * V(side * 1.02, 3.85, 4.1), 0.15, HIDE, leather))
		loose(Build.ball(car, "Buckle", base * V(side * 1.16, 3.95, 0.7), 0.26, GOLD, Enum.Material.Metal))
		for i = 0, 2 do
			loose(Build.ball(car, "Bell", base * V(side * (1.1 - i * 0.12), 4.5 + i * 0.36, 0.7), 0.26, GOLD, Enum.Material.Metal))
		end
	end
	-- The bar the two traces pull on.
	loose(Build.rod(car, "Bar", base * V(-1.25, 3.85, 4.1), base * V(1.25, 3.85, 4.1), 0.2, OAK, Enum.Material.Wood))
end

-- Two bent runners: brass on wood, with a scroll at the front.
local function runners(car: Model, base: CFrame, width: number, length: number, deck: number, scroll: number)
	for _, side in { -1, 1 } do
		local x = side * width / 2
		local line = { V(x, 0.62, length / 2 + 0.5), V(x, 0.26, length / 2 - 0.5), V(x, 0.2, length / 2 - 1.6), V(x, 0.2, -length / 2 + 0.8) }
		-- Up and over in a curl that tightens as it goes.
		local at, r = V(x, 0.2, -length / 2 + 0.8), scroll
		local turn = 0
		for _ = 1, 11 do
			turn += 0.36
			at += V(0, math.sin(turn - 0.18), -math.cos(turn - 0.18)) * r * 0.36
			r *= 0.92
			table.insert(line, at)
		end
		for i = 1, #line - 1 do
			loose(Build.rod(car, "Runner", base * line[i], base * line[i + 1], 0.3, GOLD, Enum.Material.Metal))
			loose(Build.ball(car, "Runner", base * line[i + 1], 0.3, GOLD, Enum.Material.Metal))
		end
		loose(Build.part(car, "Sole", V(0.36, 0.3, length - 2.2), base * CFrame.new(x, 0.46, 0.2), OAK, Enum.Material.Wood))
		for _, z in { -length * 0.3, 0, length * 0.32 } do
			for _, lean in { -0.55, 0.55 } do
				loose(Build.rod(car, "Strut", base * V(x, 0.4, z + lean), base * V(x * 0.8, deck, z), 0.2, GOLD, Enum.Material.Metal))
			end
		end
	end
	for _, z in { -length * 0.3, 0, length * 0.32 } do
		loose(Build.part(car, "Axle", V(width * 0.86, 0.32, 0.42), base * CFrame.new(0, deck - 0.1, z), OAK, Enum.Material.Wood))
	end
end

local function gift(car: Model, cf: CFrame, size: Vector3, paper: Color3, ribbon: Color3)
	Build.part(car, "Gift", size, cf, paper, Enum.Material.Fabric)
	Build.part(car, "Ribbon", size * V(1.03, 1.03, 0.16), cf, ribbon, Enum.Material.Fabric)
	Build.part(car, "Ribbon", size * V(0.16, 1.03, 1.03), cf, ribbon, Enum.Material.Fabric)
	for _, side in { -1, 1 } do
		Build.egg(car, "Bow", V(size.X * 0.42, size.X * 0.2, size.X * 0.24), cf * CFrame.new(side * size.X * 0.19, size.Y * 0.6, 0) * CFrame.Angles(0, 0, math.rad(side * 24)), ribbon, Enum.Material.Fabric)
	end
end

local function bulbs(car: Model, base: CFrame, a: Vector3, b: Vector3, count: number)
	for i = 0, count do
		local t = i / count
		local p = a:Lerp(b, t) - V(0, math.sin(t * math.pi * 3) ^ 2 * 0.35, 0)
		local bulb = loose(Build.ball(car, "Bulb", base * p, 0.24, Build.Flame, Enum.Material.Neon))
		bulb.CastShadow = false
	end
end

-- A small storm lantern. cf is where it hangs from.
local function lantern(car: Model, cf: CFrame, range: number, brightness: number)
	loose(Build.rod(car, "Ring", cf.Position, cf * V(0, -0.35, 0), 0.08, Build.Iron, Enum.Material.Metal))
	loose(Build.egg(car, "Lid", V(0.72, 0.4, 0.72), cf * CFrame.new(0, -0.42, 0), Build.Iron, Enum.Material.Metal))
	loose(Build.part(car, "Tray", V(0.66, 0.12, 0.66), cf * CFrame.new(0, -1.3, 0), Build.Iron, Enum.Material.Metal))
	for _, x in { -0.26, 0.26 } do
		for _, z in { -0.26, 0.26 } do
			loose(Build.part(car, "Rib", V(0.07, 0.84, 0.07), cf * CFrame.new(x, -0.86, z), Build.Iron, Enum.Material.Metal))
		end
	end
	local flame = loose(Build.egg(car, "Lamp", V(0.26, 0.5, 0.26), cf * CFrame.new(0, -0.9, 0), Build.Flame, Enum.Material.Neon))
	flame.CastShadow = false
	Build.glow(flame, range, brightness, Build.Warm)
end

local function santaSleigh(car: Model, base: CFrame)
	runners(car, base, 5.2, 9.4, 1.9, 1.5)
	-- What people stand on when they climb in. The painted body is only looked at.
	local floor = Build.part(car, "Floor", V(4.6, 0.4, 7.4), base * CFrame.new(0, 2.1, -0.2), OAK, Enum.Material.Wood)
	floor.CastShadow = false
	local body = (Parts:FindFirstChild("Santa") :: MeshPart):Clone()
	body.Name = "Body"
	body.Size = V(6.5, 6.8, 11)
	body.CFrame = base * CFrame.new(0, 3.75, 0)
	body.Parent = car
	-- Santa's sack fills the bench behind the riders, tied with rope, with presents pushing out of it.
	local sack = Color3.fromRGB(108, 80, 58)
	local cloth = Enum.Material.Fabric
	Build.egg(car, "Sack", V(4.1, 3.3, 3), base * CFrame.new(0, 5.4, 1.5), sack, cloth)
	Build.egg(car, "Sack", V(2.9, 2.6, 2.4), base * CFrame.new(-0.5, 6.7, 1.7) * CFrame.Angles(0.1, 0, 0.25), sack, cloth)
	Build.egg(car, "Rope", V(1.5, 0.34, 1.4), base * CFrame.new(-0.82, 7.75, 1.8) * CFrame.Angles(0.1, 0, 0.25), GOLD, cloth)
	for i = 1, 6 do
		Build.egg(car, "Frill", V(0.5, 1.1, 0.8), base * CFrame.new(-0.9, 8, 1.8) * CFrame.Angles(0, i / 6 * math.pi * 2, 0) * CFrame.new(0, 0.1, -0.4) * CFrame.Angles(-0.5, 0, 0), sack, cloth)
	end
	gift(car, base * CFrame.new(1.5, 6.9, 1.6) * CFrame.Angles(0.15, 0.5, -0.2), V(1.2, 1.1, 1.2), GREEN, GOLD)
	gift(car, base * CFrame.new(-1.75, 5.2, 0.5) * CFrame.Angles(-0.1, 0.4, 0.1), V(1, 1, 1), IVORY, RED)
	for _, x in { -1.15, 1.15 } do
		Build.seat(car, "SleighSeat", base * CFrame.new(x, 4.45, -1.5), V(2, 0.2, 1.8))
	end
	for _, side in { -1, 1 } do
		local top = base * V(side * 2.55, 6.4, -5.9)
		loose(Build.rod(car, "Hook", base * V(side * 2.3, 5.5, -5), base * V(side * 2.5, 6.4, -5.4), 0.12, Build.Iron, Enum.Material.Metal))
		loose(Build.rod(car, "Hook", base * V(side * 2.5, 6.4, -5.4), top, 0.12, Build.Iron, Enum.Material.Metal))
		lantern(car, base.Rotation + top, 18, 0.26)
	end
end

-- An open farm sledge, board by board.
local function cart(car: Model, base: CFrame, color: Color3, seed: number)
	local random = Random.new(seed)
	local wood = Enum.Material.Wood
	local function board(name: string, size: Vector3, cf: CFrame, paint: Color3): Part
		return Build.part(car, name, size, cf, paint:Lerp(Color3.fromRGB(40, 28, 22), random:NextNumber(0, 0.28)), wood)
	end
	runners(car, base, 5.4, 10, 1.7, 1.15)
	for i = -3, 3 do
		board("Floor", V(0.77, 0.26, 10.4), base * CFrame.new(i * 0.8, 2.05 + random:NextNumber(-0.015, 0.015), 0), OAK)
	end
	for _, side in { -1, 1 } do
		-- The sides lean out a little.
		local wall = base * CFrame.new(side * 2.78, 2.15, 0) * CFrame.Angles(0, 0, math.rad(-side * 7))
		for i = 0, 2 do
			board("Side", V(0.18, 0.66, 10.5), wall * CFrame.new(0, 0.38 + i * 0.7, 0), color)
		end
		Build.rod(car, "Rail", wall * V(0, 2.3, -5.35), wall * V(0, 2.3, 5.35), 0.32, OAK, wood)
		for _, z in { -5, -1.7, 1.7, 5 } do
			loose(Build.part(car, "Strap", V(0.26, 2.2, 0.26), wall * CFrame.new(0, 1.1, z), Build.Iron, Enum.Material.Metal))
			for _, y in { 0.38, 1.08, 1.78 } do
				loose(Build.ball(car, "Bolt", wall * V(side * 0.13, y, z), 0.15, GOLD, Enum.Material.Metal))
			end
		end
		bulbs(car, wall, V(side * 0.24, 2.25, -5.1), V(side * 0.24, 2.25, 5.1), 11)
	end
	for _, z in { -5.2, 5.2 } do
		for i = 0, 2 do
			board("End", V(5.6 + i * 0.16, 0.66, 0.18), base * CFrame.new(0, 2.53 + i * 0.7, z), color)
		end
		-- An arched top board.
		Build.egg(car, "Crest", V(5.3, 1.5, 0.2), base * CFrame.new(0, 4.25, z), color, wood)
	end
	for row, z in { -2.6, 1.6 } do
		local cushion = if color == RED then GREEN else RED
		board("Bench", V(5.1, 0.2, 1.75), base * CFrame.new(0, 3.02, z), OAK)
		for _, x in { -2, 2 } do
			board("Leg", V(0.22, 0.85, 1.5), base * CFrame.new(x, 2.55, z), OAK)
		end
		local back = base * CFrame.new(0, 3.1, z + 0.98) * CFrame.Angles(math.rad(9), 0, 0)
		for i = 0, 1 do
			board("Rest", V(5.1, 0.74, 0.16), back * CFrame.new(0, 0.5 + i * 0.8, 0.14), OAK)
		end
		-- One long stuffed cushion to sit on and one to lean on, with rounded edges.
		local cloth = Enum.Material.Fabric
		Build.part(car, "Cushion", V(4.9, 0.3, 1.4), base * CFrame.new(0, 3.26, z), cushion, cloth)
		Build.part(car, "Cushion", V(4.9, 1.1, 0.26), back * CFrame.new(0, 0.95, -0.06), cushion, cloth)
		for _, edge in { -1, 1 } do
			Build.rod(car, "Cushion", base * V(-2.45, 3.26, z + edge * 0.7), base * V(2.45, 3.26, z + edge * 0.7), 0.3, cushion, cloth)
			Build.rod(car, "Cushion", back * V(-2.45, 0.95 + edge * 0.55, -0.06), back * V(2.45, 0.95 + edge * 0.55, -0.06), 0.26, cushion, cloth)
		end
		for i = -2, 2 do
			loose(Build.ball(car, "Button", back * V(i * 0.95, 0.95, -0.19), 0.13, GOLD, Enum.Material.Metal))
		end
		for _, x in { -1.25, 1.25 } do
			Build.seat(car, "SleighSeat", base * CFrame.new(x, 3.42, z), V(2.1, 0.2, 1.6))
		end
		-- A wool blanket thrown over one end of the back.
		local x = if row == 1 then 1.6 else -1.5
		for i = 0, 4 do
			local stripe = if i % 2 == 0 then IVORY else color
			loose(Build.part(car, "Blanket", V(0.3, 1.15, 0.07), back * CFrame.new(x + (i - 2) * 0.3, 1.25, 0.28), stripe, Enum.Material.Fabric))
			loose(Build.part(car, "Blanket", V(0.3, 0.07, 0.42), back * CFrame.new(x + (i - 2) * 0.3, 1.8, 0.1), stripe, Enum.Material.Fabric))
		end
	end
	gift(car, base * CFrame.new(-1.3, 2.85, 4) * CFrame.Angles(0, 0.3, 0), V(1.5, 1.3, 1.3), RED, GOLD)
	gift(car, base * CFrame.new(0.9, 2.75, 4.1) * CFrame.Angles(0, -0.2, 0), V(1.2, 1.1, 1.2), GREEN, IVORY)
	loose(Build.rod(car, "Hook", base * V(0, 4.6, -5.25), base * V(0, 6.2, -5.4), 0.14, Build.Iron, Enum.Material.Metal))
	loose(Build.rod(car, "Hook", base * V(0, 6.2, -5.4), base * V(0, 6.2, -6), 0.12, Build.Iron, Enum.Material.Metal))
	lantern(car, base * CFrame.new(0, 6.2, -5.95), 16, 0.45)
end

function SleighModel.build(parent: Instance, dock: CFrame): Folder
	local sleigh = Instance.new("Folder")
	sleigh.Name = "Sleigh"
	local hitch: Attachment? = nil
	for index = 1, #Flight.Cars do
		local car = Build.group(sleigh, "Car" .. index)
		car.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- it flies further than anybody sees
		local base = Flight.parked(dock, index)
		local core = Build.part(car, "Core", V(1, 1, 1), base, Color3.new(), Enum.Material.SmoothPlastic)
		core.Transparency = 1
		core.CanCollide, core.CanQuery, core.CanTouch, core.CastShadow = false, false, false, false
		car.PrimaryPart = core
		if index < 4 then
			reindeer(car, base * CFrame.new(-2.5, 0, 0), index == 1)
			reindeer(car, base * CFrame.new(2.5, 0, 0), false)
		elseif index == 4 then
			santaSleigh(car, base)
		else
			cart(car, base, if index % 2 == 1 then GREEN else RED, index)
		end
		if index > 4 and Config.SleighOpen then
			local ask = Instance.new("ProximityPrompt")
			ask.Name = "HopIn"
			ask.ActionText = "Hop in"
			ask.ObjectText = "Santa's sleigh"
			ask.HoldDuration = 0
			ask.MaxActivationDistance = 13
			ask.RequiresLineOfSight = false
			local spot = Instance.new("Attachment")
			spot.Position = V(0, 3.4, 0)
			spot.Parent = core
			ask.Parent = spot
		end
		-- One dark line runs from the front pair to the last cart.
		local front, back = Instance.new("Attachment"), Instance.new("Attachment")
		front.Position, back.Position = V(0, if index < 4 then 3.85 else 2, if index < 4 then -3 else -5), V(0, if index < 4 then 3.85 else 2, if index < 4 then 4.1 else 5)
		front.Parent, back.Parent = core, core
		if hitch then
			local line = Instance.new("Beam")
			line.Attachment0, line.Attachment1 = hitch, front
			line.Width0, line.Width1 = 0.16, 0.16
			line.FaceCamera = true
			line.Color = ColorSequence.new(Color3.fromRGB(60, 34, 30))
			line.Transparency = NumberSequence.new(0)
			line.Parent = core
		end
		hitch = back
		if index >= 4 then
			local tail = Instance.new("Attachment")
			tail.Position = V(0, 0.4, 5)
			tail.Parent = core
			local snow = Instance.new("ParticleEmitter")
			snow.Name = "Spray"
			snow.Enabled = false
			snow.Rate = 45
			snow.Lifetime = NumberRange.new(1.2, 2.6)
			snow.Speed = NumberRange.new(1, 4)
			snow.SpreadAngle = Vector2.new(60, 60)
			snow.Size = NumberSequence.new(0.5, 0)
			snow.LightEmission = 0.9
			snow.Color = ColorSequence.new(Color3.fromRGB(255, 226, 176), Color3.fromRGB(170, 200, 255))
			snow.Transparency = NumberSequence.new(0.2, 1)
			snow.Parent = tail
		end
	end
	-- Brass picks up the sky and the lights overhead.
	for _, item in sleigh:GetDescendants() do
		if item:IsA("BasePart") and item.Material == Enum.Material.Metal and item.Color == GOLD then
			item.Reflectance = 0.22
		end
	end
	sleigh.Parent = parent
	return sleigh
end

return SleighModel
