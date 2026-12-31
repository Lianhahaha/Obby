--!strict
-- Running, flying, the draught, gliding, the swing and going back to a lantern.
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Market = require(ReplicatedStorage:WaitForChild("Shared").Market)

local Move = {}
local player = Players.LocalPlayer
local sprinting = false
local jumpHeld = false
local flownFor = 0 -- seconds in the air, this time
local poses: { [string]: AnimationTrack } = {}
local posed: Humanoid? = nil
local wind: LinearVelocity? = nil -- carries whoever flies

local function parts(): (Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function mayFly(): boolean
	local humanoid = parts()
	return humanoid ~= nil and humanoid.Health > 0 and not humanoid.SeatPart and not player:GetAttribute("Riding") and not player:GetAttribute("Realm") and not player:GetAttribute("Zip")
end

-- In the air a body lies as if it swam: every avatar brings that movement with it.
local function pose(humanoid: Humanoid, name: string?)
	if posed ~= humanoid then
		posed, poses = humanoid, {}
		local animate = (humanoid.Parent :: Instance):FindFirstChild("Animate")
		local animator = humanoid:FindFirstChildOfClass("Animator")
		for _, kind in { "swim", "swimidle" } do
			local value = animate and animate:FindFirstChild(kind)
			local animation = value and value:FindFirstChildOfClass("Animation")
			if animation and animator then
				local track = animator:LoadAnimation(animation)
				track.Priority, track.Looped = Enum.AnimationPriority.Action, true
				poses[kind] = track
			end
		end
	end
	for kind, track in poses do
		if kind == name and not track.IsPlaying then
			track:Play(0.35, 1, 0.55)
		elseif kind ~= name and track.IsPlaying then
			track:Stop(0.35)
		end
	end
end

-- Where you look is where you go; standing still in the air is allowed too.
local function fly(humanoid: Humanoid, root: BasePart, delta: number)
	flownFor += delta
	local camera = workspace.CurrentCamera
	local look, right = camera.CFrame.LookVector, camera.CFrame.RightVector
	local flat = (look * Vector3.new(1, 0, 1)).Unit
	local walk = humanoid.MoveDirection
	local want = look * walk:Dot(flat) + right * walk:Dot(right)
	local lift = if jumpHeld then 1 else 0
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
		lift -= 1
	end
	want += Vector3.new(0, lift, 0)
	if want.Magnitude > 1 then
		want = want.Unit
	end
	want *= if sprinting then Config.FlyFast else Config.FlySpeed
	if flownFor < 0.4 then
		want += Vector3.new(0, 26, 0) -- off the ground first
	end
	local room = Config.FlyTop - root.Position.Y
	want = Vector3.new(want.X, math.min(want.Y, room * 3), want.Z)
	local hold = wind
	if not hold or hold.Parent ~= root then
		hold = Instance.new("LinearVelocity")
		hold.Name = "Flight"
		hold.Attachment0 = root:FindFirstChild("RootAttachment") :: Attachment
		hold.ForceLimitsEnabled = false
		hold.VectorVelocity = root.AssemblyLinearVelocity
		hold.Parent = root
		wind = hold
	end
	local now = (hold :: LinearVelocity).VectorVelocity;
	(hold :: LinearVelocity).VectorVelocity = now + (want - now) * math.min(1, delta * 6)
	if humanoid.FloorMaterial == Enum.Material.Air then
		if humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	elseif flownFor > 0.8 and want.Y <= 0.5 then
		player:SetAttribute("Flying", false) -- feet on the ground: walk on
	end
	pose(humanoid, if walk.Magnitude > 0.1 then "swim" else "swimidle")
end

local function step(delta: number)
	local humanoid, root = parts()
	if not humanoid or not root or humanoid.Health <= 0 then
		return
	end
	local playing = player:GetAttribute("Riding") or player:GetAttribute("Realm") -- nobody buys an advantage in the games
	local quick = not playing and ((player:GetAttribute("QuickUntil") or 0) :: number) > workspace:GetServerTimeNow() -- a honey latte
	humanoid.WalkSpeed = (if sprinting then Config.SprintSpeed else Config.WalkSpeed) * (if quick then Market.QuickTimes else 1)
	local balloon = (player.Character :: Model):FindFirstChild("Balloon") ~= nil and not playing
	humanoid.JumpHeight = if balloon then Config.JumpHeight * 1.7 else Config.JumpHeight
	if player:GetAttribute("Zip") then
		player:SetAttribute("Flying", false)
		return -- a line carries you (Square.luau)
	end

	if player:GetAttribute("Flying") then
		if mayFly() then
			return fly(humanoid, root, delta)
		end
		player:SetAttribute("Flying", false)
	end

	local seat = humanoid.SeatPart
	if seat then
		if CollectionService:HasTag(seat, "Swing") and humanoid.MoveDirection.Magnitude > 0.1 then
			seat:ApplyImpulse(humanoid.MoveDirection * seat.AssemblyMass * 26 * delta)
		end
		return
	end

	local velocity = root.AssemblyLinearVelocity
	for _, column in CollectionService:GetTagged("Updraft") do
		local c = column :: BasePart
		local away = (root.Position - c.Position) * Vector3.new(1, 0, 1)
		local top, bottom = c:GetAttribute("Top") :: number, c:GetAttribute("Bottom") :: number
		if away.Magnitude < Config.LiftRadius and root.Position.Y > bottom and root.Position.Y < top + 6 then
			-- Fast at the bottom, easing to a hover at the top.
			local want = math.clamp((top - root.Position.Y) * 3, -6, Config.LiftSpeed)
			local y = velocity.Y + (want - velocity.Y) * math.min(1, delta * 9) + workspace.Gravity * delta -- (gravity is held off, or it would eat half the lift)
			root.AssemblyLinearVelocity = Vector3.new(velocity.X, y, velocity.Z)
			if humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			end
			return
		end
	end

	if (jumpHeld or balloon) and not player:GetAttribute("Riding") and humanoid.FloorMaterial == Enum.Material.Air and velocity.Y < Config.GlideFall then
		local ahead = humanoid.MoveDirection * Config.GlideSpeed
		local ease = math.min(1, delta * 2.5)
		root.AssemblyLinearVelocity = Vector3.new(
			velocity.X + (ahead.X - velocity.X) * ease,
			Config.GlideFall,
			velocity.Z + (ahead.Z - velocity.Z) * ease
		)
	end
end

function Move.run()
	local goBack = ReplicatedStorage:WaitForChild("ReturnToLantern") :: RemoteEvent

	ContextActionService:BindAction("Run", function(_, state)
		if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			-- A thumb cannot hold this and jump as well, so one touch switches it.
			if state == Enum.UserInputState.Begin then
				sprinting = not sprinting
				ContextActionService:SetTitle("Run", if sprinting then "Walk" else "Run")
			end
		else
			sprinting = state == Enum.UserInputState.Begin
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
	ContextActionService:SetTitle("Run", "Run")
	ContextActionService:SetPosition("Run", UDim2.new(1, -150, 1, -70))

	ContextActionService:BindAction("Back", function(_, state)
		if state == Enum.UserInputState.Begin then
			goBack:FireServer()
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.R, Enum.KeyCode.ButtonY)
	ContextActionService:SetTitle("Back", "Back")
	ContextActionService:SetPosition("Back", UDim2.new(1, -150, 1, -130))

	ContextActionService:BindAction("Fly", function(_, state)
		if state == Enum.UserInputState.Begin then
			player:SetAttribute("Flying", not player:GetAttribute("Flying") and mayFly())
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.F, Enum.KeyCode.DPadUp)
	ContextActionService:SetTitle("Fly", "Fly")
	ContextActionService:SetPosition("Fly", UDim2.new(1, -210, 1, -70))
	player:GetAttributeChangedSignal("Flying"):Connect(function()
		local flying = player:GetAttribute("Flying")
		flownFor = 0
		if wind and not flying then
			wind:Destroy()
			wind = nil
		end
		ContextActionService:SetTitle("Fly", if flying then "Land" else "Fly")
		local humanoid = parts()
		if humanoid and not flying then
			pose(humanoid, nil)
		end
	end)
	player.CharacterAdded:Connect(function()
		player:SetAttribute("Flying", false)
	end)

	-- JumpRequest repeats while jump is held on every device, so it works for touch as well.
	local lastRequest = 0
	UserInputService.JumpRequest:Connect(function()
		lastRequest = os.clock()
	end)
	RunService.Heartbeat:Connect(function(delta)
		jumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space) or os.clock() - lastRequest < 0.15
		step(delta)
	end)
end

return Move
