--!strict
-- Acorns, the three stalls, the wishing pool, the stamp book and small rewards for company. The server decides all of it.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Land = require(Shared.Land)
local Market = require(Shared.Market)
local Build = require(script.Parent.Build)
local Progress = require(script.Parent.Progress)

local Keeping = {}
local V, C = Vector3.new, Color3.fromRGB
local wood, tile = Enum.Material.Wood, Enum.Material.CeramicTiles
local random = Random.new()

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function tell(player: Player, text: string, seconds: number)
	local remote = ReplicatedStorage:FindFirstChild("Tell")
	if remote and remote:IsA("RemoteEvent") then
		remote:FireClient(player, text, seconds)
	end
end

-- What people carry --------------------------------------------------------------------------------------------------------
-- Every tool is made round an unseen handle. In the hand, the handle's up is up.
local function tool(good: Market.Good): (Tool, Part)
	local t = Instance.new("Tool")
	t.Name = good.name
	t.CanBeDropped = false
	t.ToolTip = good.note
	t:SetAttribute("Good", good.id)
	t:SetAttribute("Kind", good.kind)
	local handle = Build.part(t, "Handle", V(0.4, 0.4, 0.4), CFrame.new(), C(200, 190, 170), wood)
	handle.Transparency, handle.Anchored, handle.CanCollide, handle.Massless = 1, false, false, true
	return t, handle
end
local function join(t: Tool, handle: Part)
	for _, p in t:GetDescendants() do
		if p:IsA("BasePart") and p ~= handle then
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = handle, p
			weld.Parent = p
		end
	end
end

local CUPS = { cocoa = { C(142, 68, 44), C(74, 44, 28) }, mint = { C(86, 112, 86), C(150, 168, 96) }, latte = { C(206, 196, 176), C(178, 130, 84) } }
local function drink(good: Market.Good): Tool
	local t, handle = tool(good)
	local cup, fill = CUPS[good.id][1], CUPS[good.id][2]
	Build.rod(t, "Mug", V(0, -0.35, 0), V(0, 0.45, 0), 0.72, cup, tile)
	Build.rod(t, "Drink", V(0, 0.43, 0), V(0, 0.47, 0), 0.6, fill, Enum.Material.SmoothPlastic)
	for i = 0, 3 do
		local a, b = math.rad(-80 + i * 40), math.rad(-40 + i * 40)
		Build.rod(t, "Ear", V(0.34 + math.cos(a) * 0.24, 0.05 + math.sin(a) * 0.24, 0), V(0.34 + math.cos(b) * 0.24, 0.05 + math.sin(b) * 0.24, 0), 0.1, cup, tile)
	end
	local s = Instance.new("ParticleEmitter")
	s.Texture = "rbxasset://textures/particles/smoke_main.dds"
	s.Rate, s.Lifetime, s.Speed = 5, NumberRange.new(0.8, 1.4), NumberRange.new(0.6, 1)
	s.Size = NumberSequence.new(0.16, 0.7)
	s.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.84), NumberSequenceKeypoint.new(1, 1) })
	s.Parent = handle
	join(t, handle)
	t:SetAttribute("Left", 5)
	return t
end

local function food(good: Market.Good): Tool
	local t, handle = tool(good)
	local crust, sand = C(166, 104, 54), Enum.Material.Sandstone
	if good.id == "cookie" then
		Build.rod(t, "Cookie", V(0, 0, 0), V(0, 0.16, 0), 1, crust, sand)
		for i = 0, 5 do
			Build.ball(t, "Chip", V(math.cos(i * 2.4) * 0.12 * (1 + i % 3), 0.16, math.sin(i * 2.4) * 0.12 * (1 + i % 3)), 0.13, C(64, 38, 26), Enum.Material.SmoothPlastic)
		end
	elseif good.id == "roll" then
		for i = 0, 2 do
			Build.rod(t, "Roll", V(0, 0, 0), V(0, 0.4 + i * 0.05, 0), 1 - i * 0.32, if i == 1 then C(112, 64, 36) else C(206, 156, 96), sand)
		end
		Build.egg(t, "Glaze", V(0.8, 0.14, 0.6), CFrame.new(0, 0.48, 0), C(232, 224, 208), Enum.Material.SmoothPlastic)
	else
		Build.rod(t, "Tart", V(0, 0, 0), V(0, 0.3, 0), 1, crust, sand)
		for i = 0, 6 do
			Build.ball(t, "Berry", V(math.cos(i * 0.9) * 0.28 * math.min(i, 1), 0.36, math.sin(i * 0.9) * 0.28 * math.min(i, 1)), 0.27, if i % 2 == 0 then C(130, 26, 44) else C(70, 48, 112), Enum.Material.SmoothPlastic)
		end
	end
	join(t, handle)
	t:SetAttribute("Left", 3)
	return t
end

local function paper(parent: Instance, at: CFrame, grow: number): BasePart
	local skin = Build.part(parent, "Paper", V(1.5, 2, 1.5) * grow, at, C(255, 190, 116), Enum.Material.SmoothPlastic)
	skin.Transparency = 0.12
	Build.part(parent, "Top", V(1.2, 0.16, 1.2) * grow, at * CFrame.new(0, 1.06 * grow, 0), C(226, 150, 90), Enum.Material.SmoothPlastic)
	Build.part(parent, "Hoop", V(1.56, 0.1, 1.56) * grow, at * CFrame.new(0, -1 * grow, 0), C(120, 92, 66), wood)
	local flame = Build.egg(parent, "Flame", V(0.4, 0.7, 0.4) * grow, at * CFrame.new(0, -0.8 * grow, 0), Build.Flame, Enum.Material.Neon)
	Build.glow(flame, 18, 0.9, C(255, 180, 100))
	return skin
end

local function toy(good: Market.Good): Tool
	local t, handle = tool(good)
	if good.id == "balloon" then
		local color = ({ C(190, 78, 60), C(206, 154, 76), C(84, 120, 126), C(140, 96, 140) })[random:NextInteger(1, 4)]
		Build.rod(t, "String", V(0, 0, 0), V(0, 4.4, 0), 0.05, C(220, 210, 190), Enum.Material.Fabric)
		Build.egg(t, "Skin", V(2, 2.5, 2), CFrame.new(0, 5.6, 0), color, Enum.Material.SmoothPlastic).Reflectance = 0.06
	else
		paper(t, CFrame.new(0, 1, 0), 0.8)
	end
	join(t, handle)
	return t
end
local MAKE = { drink = drink, food = food, toy = toy } :: { [string]: (Market.Good) -> Tool }

local function used(player: Player, t: Tool)
	local character = player.Character
	local root = rootOf(player)
	if not character or not root or t.Parent ~= character then
		return
	end
	local good = t:GetAttribute("Good")
	local now = workspace:GetServerTimeNow()
	if good == "skylantern" then
		t:Destroy()
		local m = Instance.new("Model")
		m.Name = "SkyLantern"
		local skin = paper(m, CFrame.lookAlong(root.Position + root.CFrame.LookVector * 2.5 + V(0, 1.5, 0), root.CFrame.LookVector * V(1, 0, 1)), 1.2)
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
			end
		end
		m.PrimaryPart = skin :: Part
		m:SetAttribute("Began", now)
		CollectionService:AddTag(m, "SkyLantern") -- every client lets it rise
		m.Parent = workspace
		Debris:AddItem(m, 75)
		return
	end
	local left = t:GetAttribute("Left")
	if type(left) ~= "number" or now - ((player:GetAttribute("SipAt") or 0) :: number) < 1.3 then
		return
	end
	player:SetAttribute("SipAt", now) -- the clients raise the arm
	t:SetAttribute("Left", left - 1)
	if good == "latte" then
		player:SetAttribute("QuickUntil", now + Market.QuickSeconds)
	end
	if left <= 1 then
		task.delay(1.1, function()
			t:Destroy()
		end)
	end
end

local function hand(player: Player, good: Market.Good)
	local character = player.Character
	local pack = player:FindFirstChildOfClass("Backpack")
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not pack or not human then
		return
	end
	for _, place in { pack, character } :: { Instance } do
		for _, old in place:GetChildren() do -- one of a kind is enough
			if old:IsA("Tool") and old:GetAttribute("Good") == good.id then
				old:Destroy()
			end
		end
	end
	local t = MAKE[good.kind](good)
	t.Activated:Connect(function()
		used(player, t)
	end)
	t.Parent = pack
	human:EquipTool(t)
end

-- Trails -------------------------------------------------------------------------------------------------------------------
local TRAILS = { embers = { C(255, 150, 70), C(170, 50, 30) }, gold = { C(255, 214, 120), C(214, 140, 50) } }
local function dress(player: Player)
	local root = rootOf(player)
	if not root then
		return
	end
	for _, old in root:GetChildren() do
		if old.Name == "Worn" then
			old:Destroy()
		end
	end
	local wear = player:GetAttribute("Wear")
	if wear == "fireflies" or wear == "petals" then
		local p = Instance.new("ParticleEmitter")
		p.Name = "Worn"
		local petal = wear == "petals"
		p.Rate, p.Lifetime = if petal then 9 else 7, NumberRange.new(2.4, 4.4)
		p.Speed, p.SpreadAngle = NumberRange.new(0.5, 1.6), Vector2.new(180, 180)
		p.Shape, p.ShapeInOut = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeInOut.Outward
		p.Acceleration = if petal then V(-0.8, -1.5, 0.4) else V(0, 0.25, 0)
		p.Rotation, p.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
		p.Color = ColorSequence.new(if petal then C(236, 158, 164) else C(226, 236, 110))
		p.LightEmission, p.LightInfluence = if petal then 0 else 1, if petal then 1 else 0
		p.Brightness = if petal then 1 else 3
		p.Squash = NumberSequence.new(if petal then 0.8 else 0)
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, if petal then 0.3 else 0.17), NumberSequenceKeypoint.new(0.8, if petal then 0.3 else 0.15), NumberSequenceKeypoint.new(1, 0) })
		p.Parent = root
	elseif type(wear) == "string" and TRAILS[wear] then
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name, a.Position, b.Position = "Worn", "Worn", V(0, 0.9, 0.5), V(0, -1.5, 0.5)
		a.Parent, b.Parent = root, root
		local trail = Instance.new("Trail")
		trail.Name = "Worn"
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Lifetime, trail.MinLength = 0.9, 0.2
		trail.Color = ColorSequence.new(TRAILS[wear][1], TRAILS[wear][2])
		trail.Transparency = NumberSequence.new(0.35, 1)
		trail.WidthScale = NumberSequence.new(1, 0.2)
		trail.LightEmission, trail.LightInfluence = 0.7, 0
		trail.Parent = root
	end
end

-- The stalls ---------------------------------------------------------------------------------------------------------------
local calls: { [string]: BasePart } = {}
local function buy(player: Player, id: unknown)
	if type(id) ~= "string" then
		return
	end
	local good, stall = Market.find(id)
	local record, root = Progress.of(player), rootOf(player)
	local call = stall and calls[stall.id]
	if not good or not record or not root or not call or (root.Position - call.Position).Magnitude > 24 then
		return
	end
	if good.kind == "trail" then
		if record.owned[id] then
			record.wear = if record.wear == id then "" else id
			Progress.show(player)
			return
		end
		if good.price <= 0 or not Progress.acorns(player, -good.price) then
			return
		end
		record.owned[id] = true
		record.wear = id
		Progress.show(player)
	elseif Progress.acorns(player, -good.price) then
		hand(player, good)
	end
end

local pool: BasePart? = nil
local function wish(player: Player)
	local record, root, at = Progress.of(player), rootOf(player), pool
	if not record or not root or not at or (root.Position - at.Position).Magnitude > 22 or not player:GetAttribute("Known") then
		return
	end
	local today = os.time() // 86400
	if record.lastDay == today then
		local hours = math.ceil((86400 - os.time() % 86400) / 3600)
		tell(player, string.format("The water is still. It takes another wish in %d %s.", hours, if hours == 1 then "hour" else "hours"), 5)
		return
	end
	record.streak = Market.streak(record.streak, record.lastDay, today)
	record.lastDay = today
	local pays = Market.wish(record.streak)
	Progress.acorns(player, pays)
	tell(player, if record.streak > 1 then string.format("Day %d in a row. The fountain gives you %d acorns.", record.streak, pays)
		else string.format("The fountain gives you %d acorns. Come back tomorrow for more.", pays), 6)
end

-- Acorns on the ground -----------------------------------------------------------------------------------------------------
local function acorns()
	local spots = Market.spots()
	local foot = Land.height(Land.Tree.x, Land.Tree.z)
	local home = Instance.new("Folder")
	home.Name = "Acorns"
	home.Parent = workspace
	local where: { Vector3 } = {}
	for i, s in spots do
		where[i] = V(s.x, (if s.y then foot + s.y else Land.height(s.x, s.z)) + 1.9, s.z)
	end
	local model = Instance.new("Model")
	local nut = Build.egg(model, "Nut", V(0.95, 1.25, 0.95), CFrame.new(), C(226, 160, 62), Enum.Material.Metal)
	nut.Reflectance = 0.12
	Build.egg(model, "Cap", V(1.12, 0.72, 1.12), CFrame.new(0, 0.42, 0), C(118, 78, 42), wood)
	Build.rod(model, "Stem", V(0, 0.7, 0), V(0.12, 1.05, 0), 0.13, C(98, 68, 40), wood)
	Build.glow(nut, 7, 0.7, C(255, 200, 110))
	local glint = Instance.new("ParticleEmitter")
	glint.Rate, glint.Lifetime, glint.Speed = 3, NumberRange.new(0.8, 1.6), NumberRange.new(0.6, 1.4)
	glint.SpreadAngle = Vector2.new(180, 180)
	glint.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.15), NumberSequenceKeypoint.new(1, 0) })
	glint.Color, glint.LightEmission, glint.LightInfluence, glint.Brightness = ColorSequence.new(C(255, 214, 130)), 1, 0, 2
	glint.Parent = nut
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		end
	end
	model.PrimaryPart = nut :: Part
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local lying: { [number]: Model } = {} -- by spot
	local function put()
		local free = {}
		for i in where do
			if not lying[i] then
				table.insert(free, i)
			end
		end
		local i = free[random:NextInteger(1, #free)]
		local one = model:Clone()
		one.Name = "Acorn"
		one:PivotTo(CFrame.new(where[i]))
		one.Parent = home
		CollectionService:AddTag(one, "Acorn")
		lying[i] = one
	end
	for _ = 1, Market.Acorns do
		put()
	end
	while true do
		task.wait(0.12)
		for _, player in Players:GetPlayers() do
			local root = rootOf(player)
			if root and player:GetAttribute("Known") then
				for i, one in lying do
					local d = where[i] - root.Position
					if d.X * d.X + d.Z * d.Z < 14 and math.abs(d.Y) < 5.5 then
						lying[i] = nil
						one:Destroy()
						Progress.acorns(player, 1)
						task.delay(12, put)
					end
				end
			end
		end
	end
end

-- Company and places, looked at once a second --------------------------------------------------------------------------------
local function company()
	local foot = Land.height(Land.Tree.x, Land.Tree.z)
	local cheered: { [string]: number } = {}
	local sat: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		sat[player] = nil
	end)
	while true do
		task.wait(1)
		local here: { { player: Player, at: Vector3, sits: boolean, cup: boolean } } = {}
		for _, player in Players:GetPlayers() do
			local root, record = rootOf(player), Progress.of(player)
			local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if root and record and human and player:GetAttribute("Known") then
				local at = root.Position
				local cup = (player.Character :: Model):FindFirstChildOfClass("Tool")
				table.insert(here, { player = player, at = at, sits = human.Sit and not player:GetAttribute("Riding"), cup = cup ~= nil and cup:GetAttribute("Kind") == "drink" })
				for _, p in Market.Places do
					local y = if p.y then foot + p.y else Land.height(p.x, p.z)
					if not record.stamps[p.id] and (at.X - p.x) ^ 2 + (at.Z - p.z) ^ 2 < p.reach ^ 2 and at.Y > y - 3 and at.Y < y + (if p.y then 9 else 30) and not player:GetAttribute("Riding") then
						record.stamps[p.id] = true
						Progress.acorns(player, Market.StampPays)
						local count = player:GetAttribute("Stamps") :: number
						if count == #Market.Places then
							record.owned.gold = true
							record.wear = "gold"
							Progress.show(player)
							tell(player, "Your book is full. The golden trail is yours.", 7)
						else
							tell(player, string.format("%s: stamp %d of %d, and %d acorns.", p.name, count, #Market.Places, Market.StampPays), 5)
						end
					end
				end
			end
		end
		local now = os.clock()
		for i, a in here do
			local friend = false
			for k, b in here do
				if k ~= i and (a.at - b.at).Magnitude < 16 then
					friend = friend or (a.sits and b.sits)
					if k > i and a.cup and b.cup and (a.at - b.at).Magnitude < 9 then
						local pair = a.player.UserId .. "+" .. b.player.UserId
						if now - (cheered[pair] or -math.huge) > Market.CheersWait then
							cheered[pair] = now
							for _, p in { a.player, b.player } do
								p:SetAttribute("SipAt", workspace:GetServerTimeNow())
								Progress.acorns(p, Market.CheersPays)
								tell(p, string.format("Cheers! %d acorns for each of you.", Market.CheersPays), 4)
							end
						end
					end
				end
			end
			-- A minute on a seat near somebody else.
			sat[a.player] = if friend then (sat[a.player] or 0) + 1 else 0
			if sat[a.player] >= 60 then
				sat[a.player] = 0
				Progress.acorns(a.player, 1)
			end
		end
	end
end

function Keeping.run()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Buy"
	remote.OnServerEvent:Connect(buy)
	remote.Parent = ReplicatedStorage
	-- The client passes prompts on. A prompt's own event does not always reach the server when things stand between.
	local wished = Instance.new("RemoteEvent")
	wished.Name = "Wish"
	wished.OnServerEvent:Connect(wish)
	wished.Parent = ReplicatedStorage
	for _, item in (workspace:FindFirstChild("World") :: Instance):GetDescendants() do
		if item:IsA("ProximityPrompt") then
			local use = item:GetAttribute("Use")
			if use == "wish" then
				pool = item.Parent :: BasePart
			elseif type(use) == "string" and use:sub(1, 5) == "shop:" then
				calls[use:sub(6)] = item.Parent :: BasePart
			end
		end
	end
	local function join1(player: Player)
		player:GetAttributeChangedSignal("Wear"):Connect(function()
			dress(player)
		end)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			dress(player)
		end)
		dress(player)
	end
	Players.PlayerAdded:Connect(join1)
	for _, player in Players:GetPlayers() do
		join1(player)
	end
	task.spawn(acorns)
	task.spawn(company)
end

return Keeping
