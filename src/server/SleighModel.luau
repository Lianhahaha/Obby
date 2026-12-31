--!strict
-- Six reindeer, Santa's sleigh and three carts. Every car faces its own -Z with its feet at y = 0.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Build = require(script.Parent.Build)
local Flight = require(ReplicatedStorage:WaitForChild("Shared").Flight)

local SleighModel = {}

local RED, GREEN = Color3.fromRGB(132, 30, 36), Color3.fromRGB(36, 78, 60)
local GOLD = Color3.fromRGB(212, 170, 92)
local COAT, PALE, HORN = Color3.fromRGB(88, 62, 46), Color3.fromRGB(150, 130, 110), Color3.fromRGB(202, 180, 148)
local V = Vector3.new

local function reindeer(car: Model, base: CFrame, first: boolean)
	local fur = Enum.Material.Carpet
	local function egg(name: string, size: Vector3, at: Vector3, tilt: number, color: Color3): Part
		return Build.egg(car, name, size, base * CFrame.new(at) * CFrame.Angles(math.rad(tilt), 0, 0), color, fur)
	end
	local function rod(name: string, a: Vector3, b: Vector3, width: number, color: Color3, material: Enum.Material): Part
		local p = Build.rod(car, name, base * a, base * b, width, color, material)
		p.CanCollide = false
		return p
	end
	egg("Body", V(2.1, 2.3, 4.7), V(0, 4, 0.2), 0, COAT)
	egg("Chest", V(1.95, 2.5, 2.2), V(0, 4.15, -1.5), 18, COAT)
	egg("Haunch", V(2.15, 2.5, 2.3), V(0, 4.05, 1.5), -10, COAT)
	egg("Belly", V(1.7, 1.5, 3.6), V(0, 3.45, 0.1), 0, COAT:Lerp(PALE, 0.35))
	egg("Ruff", V(1.6, 2.1, 1.5), V(0, 4.7, -2.15), 32, PALE)
	egg("Neck", V(1.05, 2.7, 1.25), V(0, 5.6, -2.55), 32, COAT)
	egg("Head", V(1.05, 1.15, 1.7), V(0, 6.75, -3.4), 14, COAT)
	egg("Muzzle", V(0.72, 0.72, 1.15), V(0, 6.5, -4.25), 12, PALE)
	egg("Tail", V(0.5, 0.8, 0.5), V(0, 4.7, 2.5), -30, PALE)
	local nose = Build.ball(car, "Nose", base * V(0, 6.62, -4.8), if first then 0.46 else 0.3, if first then Color3.fromRGB(255, 58, 48) else Color3.fromRGB(28, 22, 24), if first then Enum.Material.Neon else Enum.Material.SmoothPlastic)
	nose.CanCollide = false
	if first then
		Build.glow(nose, 12, 0.7, Color3.fromRGB(255, 90, 70))
	end
	for _, side in { -1, 1 } do
		Build.ball(car, "Eye", base * V(side * 0.48, 6.95, -3.75), 0.2, Color3.fromRGB(18, 14, 16), Enum.Material.Glass).CanCollide = false
		local ear = egg("Ear", V(0.85, 0.36, 0.2), V(side * 0.82, 7.15, -2.95), 0, COAT)
		ear.CFrame *= CFrame.Angles(0, 0, math.rad(side * 24))
		-- Antlers: one long sweep, with tines standing off it.
		local a, b, c, d = V(side * 0.3, 7.25, -3), V(side * 1.05, 8.3, -2.35), V(side * 1.75, 9.5, -2.2), V(side * 1.55, 10.6, -2.8)
		rod("Antler", a, b, 0.24, HORN, Enum.Material.Sandstone)
		rod("Antler", b, c, 0.2, HORN, Enum.Material.Sandstone)
		rod("Antler", c, d, 0.15, HORN, Enum.Material.Sandstone)
		rod("Antler", b, V(side * 0.9, 8.9, -3.3), 0.14, HORN, Enum.Material.Sandstone)
		rod("Antler", c, V(side * 1.7, 10.1, -1.4), 0.13, HORN, Enum.Material.Sandstone)
		rod("Antler", a, V(side * 0.35, 7.7, -4), 0.14, HORN, Enum.Material.Sandstone)
		for _, back in { false, true } do
			local hip = V(side * 0.62, 3.7, if back then 1.7 else -1.5)
			local knee = hip + V(0, -1.75, if back then 0.35 else -0.05)
			local foot = V(hip.X, 0.3, hip.Z + (if back then 0.1 else 0))
			for _, p in {
				rod("Leg", hip, knee, if back then 0.72 else 0.58, COAT, fur),
				rod("Leg", knee, foot, 0.36, COAT, fur),
				rod("Hoof", foot + V(0, 0.12, 0), foot - V(0, 0.3, 0), 0.46, Color3.fromRGB(34, 28, 30), Enum.Material.SmoothPlastic),
			} do
				p:SetAttribute("Hip", (car.PrimaryPart :: BasePart).CFrame:PointToObjectSpace(base * hip))
				p:SetAttribute("Stride", (if back then math.pi else 0) + (if side > 0 then 0.5 else 0))
			end
		end
	end
	-- Harness and bells
	local band = egg("Band", V(2.2, 2.62, 0.5), V(0, 4.1, -0.7), 0, RED)
	band.Material = Enum.Material.Leather
	rod("Strap", V(-1.08, 4.4, -0.7), V(-1.08, 4.2, 2.6), 0.16, RED, Enum.Material.Leather)
	rod("Strap", V(1.08, 4.4, -0.7), V(1.08, 4.2, 2.6), 0.16, RED, Enum.Material.Leather)
	for i = -2, 2 do
		Build.ball(car, "Bell", base * V(i * 0.42, 3.15 + math.abs(i) * 0.25, -2.35 + math.abs(i) * 0.12), 0.32, GOLD, Enum.Material.Metal).CanCollide = false
	end
end

-- Two long curved runners under a car.
local function runners(car: Model, base: CFrame, width: number, length: number, curl: number)
	for _, side in { -1, 1 } do
		local x = side * width / 2
		local line = {
			V(x, 0.8, length / 2 + 0.6), V(x, 0.2, length / 2 - 1), V(x, 0.2, -length / 2 + 0.5),
			V(x, 0.7, -length / 2 - 1.2), V(x, 1.9, -length / 2 - 2.2), V(x, 3, -length / 2 - 1.9), V(x, 3 + curl, -length / 2 - 0.9),
		}
		for i = 1, #line - 1 do
			Build.rod(car, "Runner", base * line[i], base * line[i + 1], 0.32, GOLD, Enum.Material.Metal).CanCollide = false
			Build.ball(car, "Runner", base * line[i + 1], 0.32, GOLD, Enum.Material.Metal).CanCollide = false
		end
		for _, z in { -length * 0.32, 0, length * 0.32 } do
			Build.rod(car, "Strut", base * V(x, 0.2, z), base * V(x * 0.86, 1.9, z), 0.22, GOLD, Enum.Material.Metal).CanCollide = false
		end
	end
end

local function gift(car: Model, cf: CFrame, size: Vector3, paper: Color3, ribbon: Color3)
	Build.part(car, "Gift", size, cf, paper, Enum.Material.Fabric)
	Build.part(car, "Ribbon", size * V(1.03, 1.03, 0.16), cf, ribbon, Enum.Material.Fabric)
	Build.part(car, "Ribbon", size * V(0.16, 1.03, 1.03), cf, ribbon, Enum.Material.Fabric)
end

local function bulbs(car: Model, base: CFrame, a: Vector3, b: Vector3, count: number)
	for i = 0, count do
		local t = i / count
		local p = a:Lerp(b, t) - V(0, math.sin(t * math.pi * 3) ^ 2 * 0.35, 0)
		local bulb = Build.ball(car, "Bulb", base * p, 0.26, Build.Flame, Enum.Material.Neon)
		bulb.CanCollide = false
		bulb.CastShadow = false
	end
end

local function santaSleigh(car: Model, base: CFrame)
	runners(car, base, 5.4, 9, 0.7)
	local paint = Enum.Material.SmoothPlastic
	Build.part(car, "Floor", V(5, 0.4, 9), base * CFrame.new(0, 2, 0), RED, paint)
	for _, side in { -1, 1 } do
		-- The side sweeps up toward the back, board by board.
		for i = 0, 5 do
			local z = -3.9 + i * 1.55
			local tall = 1.5 + (i / 5) ^ 1.8 * 3
			Build.part(car, "Side", V(0.3, tall, 1.6), base * CFrame.new(side * 2.55, 2.1 + tall / 2, z) * CFrame.Angles(0, 0, math.rad(-side * 5)), RED, paint)
			Build.part(car, "Trim", V(0.42, 0.22, 1.7), base * CFrame.new(side * (2.55 + tall * 0.045), 2.15 + tall, z) * CFrame.Angles(math.rad(-i * 5), 0, 0), GOLD, Enum.Material.Metal)
		end
	end
	Build.part(car, "Front", V(5.2, 2.2, 0.35), base * CFrame.new(0, 3, -4.7) * CFrame.Angles(math.rad(18), 0, 0), RED, paint)
	Build.part(car, "Trim", V(5.4, 0.24, 0.5), base * CFrame.new(0, 4.1, -5), GOLD, Enum.Material.Metal)
	Build.part(car, "Back", V(5.3, 4.8, 0.35), base * CFrame.new(0, 4.4, 4.5) * CFrame.Angles(math.rad(8), 0, 0), RED, paint)
	Build.part(car, "Bench", V(4.6, 0.6, 2), base * CFrame.new(0, 3.2, -0.9), GREEN, Enum.Material.Fabric)
	Build.part(car, "Rest", V(4.6, 2.2, 0.5), base * CFrame.new(0, 4.5, 0.3) * CFrame.Angles(math.rad(8), 0, 0), GREEN, Enum.Material.Fabric)
	-- Santa's sack fills the back.
	Build.egg(car, "Sack", V(4, 4.2, 3.2), base * CFrame.new(0, 4.3, 2.4), Color3.fromRGB(96, 70, 52), Enum.Material.Fabric)
	gift(car, base * CFrame.new(-0.9, 6.3, 2.2) * CFrame.Angles(0.2, 0.5, 0.1), V(1.3, 1.1, 1.3), GREEN, GOLD)
	gift(car, base * CFrame.new(0.8, 6.4, 2.6) * CFrame.Angles(-0.1, 0.9, 0.2), V(1.1, 1.4, 1.1), RED, Color3.fromRGB(176, 170, 156))
	for _, x in { -1.15, 1.15 } do
		Build.seat(car, "SleighSeat", base * CFrame.new(x, 3.6, -0.9), V(2, 0.2, 1.8))
	end
	for _, side in { -1, 1 } do
		local lamp = Build.part(car, "Lamp", V(0.55, 0.9, 0.55), base * CFrame.new(side * 2.7, 4.9, -4.9), Build.Flame, Enum.Material.Neon)
		lamp.CanCollide = false
		Build.glow(lamp, 18, 0.5, Build.Warm)
	end
end

local function cart(car: Model, base: CFrame, color: Color3)
	runners(car, base, 5.6, 10, 0)
	Build.part(car, "Floor", V(5.6, 0.4, 10.4), base * CFrame.new(0, 2, 0), Build.Wood, Enum.Material.WoodPlanks)
	for _, side in { -1, 1 } do
		for i = 0, 1 do
			Build.part(car, "Rail", V(0.26, 0.7, 10.4), base * CFrame.new(side * 2.75, 2.75 + i * 0.95, 0), if i == 0 then Build.Wood else color, Enum.Material.WoodPlanks)
		end
		for _, z in { -5, 0, 5 } do
			Build.part(car, "Post", V(0.36, 2.6, 0.36), base * CFrame.new(side * 2.75, 3.2, z), Build.Iron, Enum.Material.Metal)
		end
		bulbs(car, base, V(side * 2.98, 4.35, -5), V(side * 2.98, 4.35, 5), 9)
	end
	for _, z in { -5.1, 5.1 } do
		Build.part(car, "End", V(5.5, 1.7, 0.26), base * CFrame.new(0, 3.1, z), color, Enum.Material.WoodPlanks)
	end
	for _, z in { -2.6, 1.6 } do
		Build.part(car, "Bench", V(4.9, 0.45, 1.7), base * CFrame.new(0, 3.1, z), Build.Wood, Enum.Material.WoodPlanks)
		Build.part(car, "Rest", V(4.9, 1.6, 0.3), base * CFrame.new(0, 4.2, z + 0.95) * CFrame.Angles(math.rad(8), 0, 0), color, Enum.Material.Fabric)
		for _, x in { -1.25, 1.25 } do
			Build.seat(car, "SleighSeat", base * CFrame.new(x, 3.42, z), V(2.1, 0.2, 1.6))
		end
	end
	gift(car, base * CFrame.new(-1.3, 2.9, 4) * CFrame.Angles(0, 0.3, 0), V(1.5, 1.3, 1.3), RED, GOLD)
	gift(car, base * CFrame.new(0.9, 2.8, 4.1) * CFrame.Angles(0, -0.2, 0), V(1.2, 1.1, 1.2), GREEN, Color3.fromRGB(176, 170, 156))
	local lamp = Build.part(car, "Lamp", V(0.5, 0.8, 0.5), base * CFrame.new(0, 4.5, -5.1), Build.Flame, Enum.Material.Neon)
	lamp.CanCollide = false
	Build.glow(lamp, 16, 0.45, Build.Warm)
end

function SleighModel.build(parent: Instance, dock: CFrame): Folder
	local sleigh = Instance.new("Folder")
	sleigh.Name = "Sleigh"
	local hitch: Attachment? = nil
	for index = 1, #Flight.Cars do
		local car = Build.group(sleigh, "Car" .. index)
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
			cart(car, base, if index % 2 == 1 then GREEN else RED)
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
		front.Position, back.Position = V(0, if index < 4 then 4 else 2.2, if index < 4 then -3 else -5), V(0, if index < 4 then 4 else 2.2, if index < 4 then 3 else 5)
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
	-- Lacquer and brass pick up the sky and the lights overhead.
	for _, item in sleigh:GetDescendants() do
		if item:IsA("BasePart") then
			if item.Material == Enum.Material.Metal and item.Color == GOLD then
				item.Reflectance = 0.22
			elseif item.Color == RED and item.Material == Enum.Material.SmoothPlastic then
				item.Reflectance = 0.1
			end
		end
	end
	sleigh.Parent = parent
	return sleigh
end

return SleighModel
