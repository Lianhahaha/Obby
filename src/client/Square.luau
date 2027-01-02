--!strict
-- What moves on the market square: keepers, acorns, lanterns in the sky, bell tiles, falling discs, a raised cup, and the lines down.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Market = require(Shared.Market)
local Crowd = require(script.Parent.Crowd)

local Square = {}
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera :: Camera
local V = Vector3.new

local function rootOf(p: Player): BasePart?
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Does something with every tagged thing, now and later.
local function each(tag: string, add: (Instance) -> (), remove: ((Instance) -> ())?)
	for _, item in CollectionService:GetTagged(tag) do
		task.spawn(add, item)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	if remove then
		CollectionService:GetInstanceRemovedSignal(tag):Connect(remove)
	end
end

local function bell(at: Instance, speed: number, volume: number)
	local s = Instance.new("Sound")
	s.SoundId = Config.Sounds.Lantern
	s.PlaybackSpeed, s.Volume = speed, volume
	s.RollOffMaxDistance, s.RollOffMinDistance = 90, 8
	s.PlayOnRemove = false
	s.Parent = at
	s:Play()
	task.delay(4, s.Destroy, s)
end

-- Keepers look at whoever comes near, wave once, and otherwise work ---------------------------------------------------------
type Limb = { part: BasePart, joint: Vector3, rest: CFrame }
type Keeper = { model: Model, home: CFrame, limbs: { [string]: Limb }, yaw: number, pitch: number, seed: number, met: boolean, wave: number }
local keepers: { [Instance]: Keeper } = {}
local function meet(item: Instance)
	local model = item :: Model
	local limbs: { [string]: Limb } = {}
	local home = model:GetPivot()
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "Body" then
			limbs[p.Name] = { part = p, joint = p:GetAttribute("Joint") :: Vector3, rest = home:ToObjectSpace(p.CFrame) }
		end
	end
	keepers[item] = { model = model, home = home, limbs = limbs, yaw = 0, pitch = 0, seed = #item.Name * 1.7, met = false, wave = -10 }
end
local function turn(k: Keeper, name: string, by: CFrame, parts: { BasePart }, frames: { CFrame })
	local l = k.limbs[name]
	if l then
		table.insert(parts, l.part)
		table.insert(frames, k.home * CFrame.new(l.joint) * by * CFrame.new(-l.joint) * l.rest)
	end
end
local function hello(k: Keeper)
	for _, stall in Market.Stalls do
		if stall.id == k.model:GetAttribute("Stall") then
			local words = stall.hello[math.random(1, #stall.hello)]
			pcall(function()
				TextChatService:DisplayBubble((k.limbs.Head or {} :: any).part, words)
			end)
		end
	end
end
local function keep(now: number, delta: number)
	local root = rootOf(player)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for _, k in keepers do
		if (camera.CFrame.Position - k.home.Position).Magnitude > 110 then
			continue
		end
		local want, tilt = math.sin(now * 0.31 + k.seed) * 0.35, math.sin(now * 0.23 + k.seed) * 0.08 - 0.06
		local d = root and root.Position - k.home.Position
		local near = d ~= nil and d.Magnitude < 17
		if near and root then
			local l = k.home:PointToObjectSpace(root.Position + V(0, 1.5, 0))
			want = math.clamp(math.atan2(-l.X, -l.Z), -1, 1)
			tilt = math.clamp(math.atan2(l.Y - 5, math.max(4, -l.Z)), -0.35, 0.3)
			if not k.met then
				k.met, k.wave = true, now
				hello(k)
			end
		elseif d == nil or d.Magnitude > 26 then
			k.met = false
		end
		local ease = 1 - math.exp(-delta * 4)
		k.yaw += (want - k.yaw) * ease
		k.pitch += (tilt - k.pitch) * ease
		local breath = math.sin(now * 1.6 + k.seed)
		turn(k, "Head", CFrame.new(0, breath * 0.025, 0) * CFrame.Angles(0, k.yaw, 0) * CFrame.Angles(k.pitch, 0, breath * 0.015), parts, frames)
		-- One arm works on the counter, the other waves when somebody comes.
		local work = (math.sin(now * 2.2 + k.seed) * 0.5 + 0.5) * math.clamp(math.sin(now * 0.4 + k.seed) * 3, 0, 1)
		local t = now - k.wave
		local up = if t < 2.4 then math.sin(math.clamp(t / 2.4, 0, 1) * math.pi) ^ 0.5 else 0
		turn(k, "LeftArm", CFrame.Angles(0.12 + work * 0.55, 0, breath * 0.03), parts, frames)
		turn(k, "RightArm", CFrame.Angles(up * 2.3 + work * 0.2, 0, -breath * 0.03 + up * math.sin(t * 11) * 0.22), parts, frames)
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Acorns bob and turn; lanterns climb and lean with the wind ------------------------------------------------------------------
local acorns: { [Instance]: CFrame } = {}
local lanterns: { [Instance]: CFrame } = {}
local function float(now: number)
	local eye = camera.CFrame.Position
	for item, home in acorns do
		if (home.Position - eye).Magnitude < 160 then
			(item :: Model):PivotTo(home * CFrame.new(0, math.sin(now * 2 + home.X) * 0.22, 0) * CFrame.Angles(0, now * 1.4 + home.Z, 0.2))
		end
	end
	local time = workspace:GetServerTimeNow()
	for item, home in lanterns do
		local t = math.max(0, time - (item:GetAttribute("Began") :: number))
		local rise = 5 * t + 2 * math.min(t, 6) - 0.012 * t * t
		local side = V(-0.9 * t - math.sin(t * 0.5) * 1.2, 0, 0.45 * t + math.sin(t * 0.37 + home.X) * 1.4)
		;(item :: Model):PivotTo((home + V(0, rise, 0) + side) * CFrame.Angles(math.sin(t * 0.8) * 0.06, t * 0.12, math.sin(t * 0.63) * 0.07))
	end
end

-- Bell tiles: everybody's feet count, and every client hears them itself -------------------------------------------------------
local chimes: { [BasePart]: { dark: Color3, on: { [any]: boolean } } } = {}
local function ring()
	local middle = next(chimes)
	if not middle or (camera.CFrame.Position - middle.Position).Magnitude > 110 then
		return
	end
	for _, p in Crowd.List do
		if (p.at - middle.Position).Magnitude > 34 then
			continue
		end
		for tile, c in chimes do
			local on = false
			if p.stands then
				local l = tile.CFrame:PointToObjectSpace(p.at)
				on = math.abs(l.X) < tile.Size.X / 2 and math.abs(l.Z) < tile.Size.Z / 2 and l.Y > 0 and l.Y < 7
			end
			if on and not c.on[p.who] then
				c.on[p.who] = true
				bell(tile, tile:GetAttribute("Pitch") :: number, 0.7)
				tile.Color = tile:GetAttribute("Bright") :: Color3
				tile.Material = Enum.Material.Neon
				task.delay(0.22, function()
					tile.Material = Enum.Material.SmoothPlastic
					TweenService:Create(tile, TweenInfo.new(0.7), { Color = c.dark }):Play()
				end)
			elseif not on then
				c.on[p.who] = nil
			end
		end
	end
end

-- A sip or a bite: the arm bends up to the mouth. After the animation, so it wins ----------------------------------------------
local function sip()
	local now = workspace:GetServerTimeNow()
	for _, p in Players:GetPlayers() do
		local t = now - ((p:GetAttribute("SipAt") or -9) :: number)
		local character = p.Character
		if character and t >= 0 and t < 1.2 then
			local k = math.clamp(math.min(t / 0.3, (1.2 - t) / 0.3), 0, 1)
			k = k * k * (3 - 2 * k)
			for _, pair in { { "RightLowerArm", "RightElbow" }, { "RightUpperArm", "RightShoulder" } } do
				local limb, joint = pair[1], pair[2]
				local part = character:FindFirstChild(limb)
				local j = part and part:FindFirstChild(joint) :: any
				if j then
					local goal = if joint == "RightElbow" then CFrame.Angles(math.rad(105), 0, 0) else CFrame.Angles(math.rad(58), 0, math.rad(-22))
					j.Transform = (j.Transform :: CFrame):Lerp(goal, k)
				end
			end
		end
	end
end

-- Whoever is in a hammock stretches out: legs along the cloth, one hand on the belly, the other behind the head ------------------
local LYING = {
	{ "LeftUpperLeg", "LeftHip", CFrame.Angles(math.rad(35), 0, math.rad(-3)) }, { "RightUpperLeg", "RightHip", CFrame.Angles(math.rad(42), 0, math.rad(3)) },
	{ "LeftLowerLeg", "LeftKnee", CFrame.Angles(math.rad(-10), 0, 0) }, { "RightLowerLeg", "RightKnee", CFrame.Angles(math.rad(-22), 0, 0) },
	{ "LeftUpperArm", "LeftShoulder", CFrame.Angles(math.rad(22), 0, math.rad(-6)) }, { "LeftLowerArm", "LeftElbow", CFrame.Angles(math.rad(62), 0, math.rad(36)) },
	{ "RightUpperArm", "RightShoulder", CFrame.Angles(math.rad(168), 0, math.rad(24)) }, { "RightLowerArm", "RightElbow", CFrame.Angles(math.rad(96), 0, 0) },
	{ "Head", "Neck", CFrame.Angles(math.rad(-6), 0, 0) },
}
local function lie()
	for _, seat in CollectionService:GetTagged("Hammock") do
		local human = (seat :: Seat).Occupant
		local character = human and human.Parent
		if character then
			for _, l in LYING do
				local limb = character:FindFirstChild(l[1] :: string)
				local j = limb and limb:FindFirstChild(l[2] :: string) :: any
				if j and j:IsA("Motor6D") then
					j.Transform = l[3]
				end
			end
		end
	end
end

-- The lines down --------------------------------------------------------------------------------------------------------------
local riding = false
local function ride(grip: BasePart)
	local root = rootOf(player)
	local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if riding or not root or not human or human.Health <= 0 or player:GetAttribute("Riding") then
		return
	end
	local from, to = grip:GetAttribute("From") :: Vector3, grip:GetAttribute("To") :: Vector3
	local along = (to - from).Unit
	local long = (to - from).Magnitude
	riding = true
	player:SetAttribute("Zip", true)
	human.Sit = false
	-- Hands are over the head: the taller the body, the lower it hangs.
	local hang = V(0, -(root.Size.Y / 2 + 2.6), 0)
	local flat = V(along.X, 0, along.Z).Unit
	local bar = Instance.new("Part")
	bar.Size, bar.Shape, bar.Color, bar.Material = V(2.6, 0.2, 0.2), Enum.PartType.Cylinder, Color3.fromRGB(176, 136, 74), Enum.Material.Metal
	bar.Anchored, bar.CanCollide, bar.CanQuery = true, false, false
	bar.Parent = workspace
	local wind = Instance.new("Sound")
	wind.SoundId, wind.Looped, wind.Volume = Config.Sounds.Wind, true, 0
	wind.Parent = root
	wind:Play()
	local s, speed, let = 0, 8, false
	local start = root.CFrame
	local jump = UserInputService.JumpRequest:Connect(function()
		let = s > 12
	end)
	local began = os.clock()
	while root.Parent and human.Health > 0 and s < long and not let do
		local delta = RunService.PreSimulation:Wait()
		speed = math.min(speed + 26 * delta, 62)
		if long - s < 34 then
			speed = math.max(16, speed - 95 * delta) -- the line levels out before the hay
		end
		s = math.min(long, s + speed * delta)
		local at = from + along * s
		local sway = math.sin((os.clock() - began) * 3.1) * math.rad(5)
		local goal = CFrame.lookAlong(at, flat) * CFrame.Angles(0, 0, sway) * CFrame.new(hang) * CFrame.Angles(math.rad(-6), 0, 0)
		root.CFrame = start:Lerp(goal, math.min(1, (os.clock() - began) / 0.35))
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = along * speed, Vector3.zero
		if human:GetState() ~= Enum.HumanoidStateType.Freefall then
			human:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		bar.CFrame = CFrame.lookAlong(at + V(0, 0.1, 0), flat)
		wind.Volume = math.min(0.6, speed / 90)
	end
	jump:Disconnect()
	bar:Destroy()
	wind:Destroy()
	if root.Parent then
		root.CFrame = CFrame.lookAlong(root.Position, flat)
		root.AssemblyLinearVelocity = flat * math.min(speed, if let then 40 else 12) + V(0, if let then 6 else 0, 0)
	end
	player:SetAttribute("Zip", nil)
	riding = false
end

function Square.run()
	each("Keeper", meet, function(item)
		keepers[item] = nil
	end)
	each("Acorn", function(item)
		acorns[item] = (item :: Model):GetPivot()
	end, function(item)
		local home = acorns[item]
		acorns[item] = nil
		local root = rootOf(player)
		if home and root and (root.Position - home.Position).Magnitude < 9 then
			bell(root, 1.5 + math.random() * 0.25, 0.35)
		end
	end)
	each("SkyLantern", function(item)
		lanterns[item] = (item :: Model):GetPivot()
	end, function(item)
		lanterns[item] = nil
	end)
	each("Chime", function(item)
		local tile = item :: BasePart
		chimes[tile] = { dark = tile.Color, on = {} }
	end)
	each("Disc", function(item)
		local disc = item :: BasePart
		local rest = disc.CFrame
		local fall = disc:GetAttribute("Fall") :: number
		disc.CFrame = rest + V(0, fall, 0)
		TweenService:Create(disc, TweenInfo.new(0.16 + fall * 0.09, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { CFrame = rest }):Play()
		bell(disc, 0.75, 0.25)
	end)
	-- The column under the pointer glows a little.
	each("Four", function(g)
		for _, key in g:GetChildren() do
			local click = key:FindFirstChildOfClass("ClickDetector")
			if click then
				click.MouseHoverEnter:Connect(function(who)
					if who == player then
						(key :: BasePart).Transparency = 0.8
					end
				end)
				click.MouseHoverLeave:Connect(function(who)
					if who == player then
						(key :: BasePart).Transparency = 1
					end
				end)
			end
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if prompt:GetAttribute("Use") == "zip" then
			ride(prompt.Parent :: BasePart)
		elseif prompt:GetAttribute("Use") == "wish" then
			(ReplicatedStorage:WaitForChild("Wish") :: RemoteEvent):FireServer()
		end
	end)
	RunService.PreSimulation:Connect(lie)
	RunService.PreSimulation:Connect(sip)
	RunService.RenderStepped:Connect(function(delta)
		local now = os.clock()
		keep(now, delta)
		float(now)
		ring()
	end)
end

return Square
