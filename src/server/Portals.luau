--!strict
-- Old stone gates with runes cut into them. Walk through the violet light and you are somewhere else.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Build = require(script.Parent.Build)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Runes = require(script.Parent.Runes)

local Near = require(script.Parent.Near)
local Portals = {}
local V = Vector3.new
local VIOLET, PALE = Color3.fromRGB(132, 40, 255), Color3.fromRGB(196, 140, 255)
local STONE = Color3.fromRGB(84, 82, 92)
local OPEN, COLD = Config.GateOpen, Color3.fromRGB(112, 104, 126) -- a gate that sleeps has no light in its runes

local nextRune = 0

local function rune(parent: Instance, face: CFrame, tall: number)
	nextRune += 1
	for _, line in Runes.carve(parent, face, tall, nextRune, if OPEN then VIOLET else COLD, OPEN) do
		if OPEN then
			line:SetAttribute("Beat", nextRune)
			CollectionService:AddTag(line, "Rune")
		end
	end
end

local function block(parent: Instance, size: Vector3, cf: CFrame, random: Random, carve: number?): Part
	local tone = STONE:Lerp(Color3.fromRGB(62, 64, 70), random:NextNumber())
	local p = Build.part(parent, "Stone", size, cf, tone, Enum.Material.Slate)
	if carve then
		rune(parent, cf * CFrame.new(0, 0, -size.Z / 2), carve)
		rune(parent, cf * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, -size.Z / 2), carve)
	end
	return p
end

local function crystal(parent: Instance, at: Vector3, tall: number, random: Random)
	for i = 1, 4 do
		local lean = CFrame.new(at) * CFrame.Angles(random:NextNumber(-0.5, 0.5), random:NextNumber(0, 6), random:NextNumber(-0.5, 0.5))
		local long = tall * (if i == 1 then 1 else random:NextNumber(0.35, 0.7))
		local shard = Build.part(parent, "Crystal", V(long * 0.24, long, long * 0.24), lean * CFrame.new(0, long * 0.42, 0), if OPEN then VIOLET:Lerp(PALE, random:NextNumber(0, 0.6)) else COLD:Lerp(STONE, random:NextNumber(0, 0.6)), Enum.Material.Glass)
		shard.Transparency, shard.Reflectance = 0.15, 0.12
		if i == 1 and OPEN then
			Build.glow(shard, 14, 1, VIOLET)
		end
	end
end

-- The gate while there is nothing behind it: two leaves of old stone, shut, with cold runes and two words.
local function asleep(m: Instance, middle: CFrame, scale: number)
	local slab = Build.egg(m, "Door", V(11.5, 17.6, 1.1) * scale, middle, STONE:Lerp(Color3.fromRGB(58, 60, 66), 0.5), Enum.Material.Slate)
	slab.CastShadow = false
	local wall = Build.part(m, "Shut", V(9, 15, 1.2) * scale, middle, STONE, Enum.Material.Slate)
	wall.Transparency, wall.CastShadow = 1, false
	for _, turn in { 0, math.pi } do
		local face = middle * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -0.56 * scale)
		for _, y in { 5, -5.2 } do -- the line between the leaves, free where the words stand
			local seam = Build.part(m, "Seam", V(0.14, 4.4, 0.16) * scale, face * CFrame.new(0, y * scale, 0.14 * scale), Color3.fromRGB(24, 22, 30), Enum.Material.Slate)
			seam.CanCollide, seam.CastShadow = false, false
		end
		for i, x in { -2.1, 2.1 } do
			Runes.carve(m, face * CFrame.new(x * scale, 3.4 * scale, 0.1 * scale), 2.2 * scale, i * 5, COLD, false)
		end
	end
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = side, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0.35
		gui.Parent = wall
		local words = Instance.new("TextLabel")
		words.BackgroundTransparency, words.Position, words.Size = 1, UDim2.fromScale(0.03, 0.44), UDim2.fromScale(0.94, 0.14)
		words.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
		words.TextScaled, words.TextColor3, words.Text = true, Color3.fromRGB(232, 222, 206), "Coming soon"
		words.Parent = gui
	end
end

-- cf: on the ground in the middle of the gate, looking out at whoever walks up to it.
function Portals.build(parent: Instance, cf: CFrame, scale: number, realm: boolean, exit: CFrame): Model
	local m = Build.group(parent, "Portal")
	local random = Random.new(if realm then 21 else 22)
	local function v(x: number, y: number, z: number): Vector3
		return V(x, y, z) * scale
	end
	-- Worn steps
	for i = 0, 1 do
		Build.part(m, "Step", v(21 - i * 3.4, 0.55, 9 - i * 2.4), cf * CFrame.new(v(0, 0.1 + i * 0.5, 0)), STONE:Lerp(Color3.new(), 0.12 * i), Enum.Material.Slate)
	end
	-- Pillars
	for _, side in { -1, 1 } do
		block(m, v(4, 1.3, 4.4), cf * CFrame.new(v(side * 6.3, 1.4, 0)), random)
		for i = 0, 3 do
			local slip = CFrame.new(v(side * 6.3 + random:NextNumber(-0.12, 0.12), 3 + i * 1.86, random:NextNumber(-0.12, 0.12))) * CFrame.Angles(0, random:NextNumber(-0.04, 0.04), random:NextNumber(-0.015, 0.015))
			block(m, v(random:NextNumber(2.8, 3.1), 1.82, random:NextNumber(3, 3.4)), cf * slip, random, 1.25 * scale)
		end
		block(m, v(3.7, 0.7, 4), cf * CFrame.new(v(side * 6.3, 9.8, 0)), random)
	end
	-- The arch, stone by stone. The top one is larger and holds a crystal.
	for i = 0, 8 do
		local a = math.rad(10 + i * 20)
		local key = i == 4
		local at = cf * CFrame.new(v(math.cos(a) * 6.3, 10 + math.sin(a) * 6.3, 0)) * CFrame.Angles(0, 0, a - math.pi / 2)
		block(m, if key then v(2.7, 3.9, 3.8) else v(2.34, 2.8, 3.1), at, random, if key then nil else 1.35 * scale)
		if key then
			for _, front in { -1, 1 } do
				local gem = Build.egg(m, "Gem", v(1.3, 1.9, 0.8), at * CFrame.new(v(0, 0.1, front * 1.9)), if OPEN then VIOLET else COLD, if OPEN then Enum.Material.Neon else Enum.Material.Glass)
				if OPEN then
					gem:SetAttribute("Beat", 0)
					CollectionService:AddTag(gem, "Rune")
				end
			end
		end
	end
	-- Moss where the rain sits
	for _ = 1, 26 do
		local side = if random:NextNumber() < 0.5 then -1 else 1
		local tuft = Build.egg(m, "Moss", v(random:NextNumber(0.8, 2.2), random:NextNumber(0.25, 0.5), random:NextNumber(0.8, 2)), cf * CFrame.new(v(side * random:NextNumber(4.9, 8.4), if random:NextNumber() < 0.6 then random:NextNumber(0.7, 0.9) else 2.05, random:NextNumber(-2.4, 2.4))), Color3.fromRGB(52, 74, 48):Lerp(Color3.fromRGB(78, 98, 58), random:NextNumber()), Enum.Material.LeafyGrass)
		tuft.CastShadow = false
	end
	-- Standing stones and crystals round it
	for _, spot in { { -13, 3.5, 7.4 }, { 13.4, 2.6, 5.2 }, { -11.5, -5.4, 3.8 }, { 12.2, -4.6, 8 } } do
		local lean = cf * CFrame.new(v(spot[1], spot[3] * 0.46, spot[2])) * CFrame.Angles(random:NextNumber(-0.09, 0.09), random:NextNumber(-0.5, 0.5), random:NextNumber(-0.12, 0.12))
		block(m, v(2.3, spot[3], 1.6), lean, random, 1.4 * scale)
		crystal(m, (cf * CFrame.new(v(spot[1] * 0.93, 0, spot[2] - 2))).Position, 1.9 * scale, random)
	end

	-- The light itself: a dark sheet, a glowing skin, and arms that turn (the client moves them).
	local middle = cf * CFrame.new(v(0, 8, 0))
	if not OPEN then
		asleep(m, middle, scale)
		return m
	end
	local function sheet(name: string, size: Vector3, color: Color3, material: Enum.Material, transparency: number)
		local p = Build.egg(m, name, size, middle, color, material)
		p.Transparency, p.CastShadow = transparency, false
	end
	sheet("Dark", v(10, 16, 0.3), Color3.fromRGB(38, 8, 84), Enum.Material.Neon, 0.12)
	sheet("Skin", v(10.2, 16.2, 0.7), VIOLET, Enum.Material.ForceField, 0)
	for i = 1, 84 do
		local arm, t = i % 4, (i // 4) / 21
		local spark = Build.egg(m, "Swirl", V(0.2 + t * 0.62, 0.2 + t * 0.3, 0.12) * scale, middle, VIOLET:Lerp(PALE, 1 - t), Enum.Material.Neon)
		spark.CastShadow = false
		spark:SetAttribute("Arm", arm / 4 * math.pi * 2 + t * 4.2)
		spark:SetAttribute("Out", 0.06 + t * 0.9)
		spark:SetAttribute("Wide", 4.7 * scale)
		spark:SetAttribute("Tall", 7.6 * scale)
		spark:SetAttribute("Middle", middle)
		CollectionService:AddTag(spark, "Swirl")
	end
	local heart = Build.part(m, "Heart", v(8, 12, 0.2), middle, VIOLET, Enum.Material.SmoothPlastic)
	heart.Transparency = 1
	heart.CanCollide, heart.CanQuery, heart.CastShadow = false, false, false
	for _, side in { -1, 1 } do
		local lamp = Build.part(m, "Light", V(0.2, 0.2, 0.2), middle * CFrame.new(v(0, -2, side * 3)), VIOLET, Enum.Material.SmoothPlastic)
		lamp.Transparency, lamp.CanCollide = 1, false
		Build.glow(lamp, 34 * scale, 2.2, Color3.fromRGB(150, 70, 255)).Shadows = side == -1
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Rate, motes.Lifetime = 26, NumberRange.new(1.6, 3.4)
	motes.Speed, motes.SpreadAngle = NumberRange.new(0.6, 2.4), Vector2.new(180, 180)
	motes.Acceleration = V(0, 1.3, 0)
	motes.Size = NumberSequence.new(0.26 * scale, 0)
	motes.Color = ColorSequence.new(PALE, VIOLET)
	motes.LightEmission, motes.Brightness = 1, 2
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(1, 1) })
	motes.Parent = heart

	heart:SetAttribute("Exit", exit)
	heart:SetAttribute("Realm", realm)
	heart:SetAttribute("Reach", scale)
	CollectionService:AddTag(heart, "PortalHeart")
	return m
end

-- The server moves people, so nobody can reach the realm in any other way.
function Portals.run()
	local busy: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		busy[player] = nil
	end)
	local function fresh(player: Player)
		player:SetAttribute("Realm", false)
		player.CharacterAdded:Connect(function()
			player:SetAttribute("Realm", false)
		end)
	end
	Players.PlayerAdded:Connect(fresh)
	for _, player in Players:GetPlayers() do
		fresh(player)
	end
	local gates = CollectionService:GetTagged("PortalHeart") :: { any }
	task.spawn(function()
		while true do
			task.wait(0.06)
			for _, player in Players:GetPlayers() do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if not character or not root or player:GetAttribute("Riding") or (busy[player] or 0) > os.clock() then
					continue
				end
				for _, heart in gates do
					local p, reach = (heart :: BasePart).CFrame:PointToObjectSpace(root.Position), heart:GetAttribute("Reach") :: number
					if math.abs(p.X) < 4.4 * reach and math.abs(p.Z) < 1.6 and p.Y > -8 * reach and p.Y < 7 * reach then
						busy[player] = os.clock() + 2
						player:SetAttribute("Realm", heart:GetAttribute("Realm"))
						Near.ask(player, (heart:GetAttribute("Exit") :: CFrame).Position)
						task.delay(0.22, function() -- the screen turns violet first
							if character.Parent then
								character:PivotTo(heart:GetAttribute("Exit") :: CFrame)
								root.AssemblyLinearVelocity = Vector3.zero
							end
						end)
						break
					end
				end
			end
		end
	end)
end

return Portals
