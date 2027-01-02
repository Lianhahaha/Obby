--!strict
-- Running, the draught, gliding, the swing and going back to a lantern.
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

local function parts(): (Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart") :: BasePart?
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
		return -- a line carries you (Square.luau)
	end

	local seat = humanoid.SeatPart
	if seat then
		if CollectionService:HasTag(seat, "Hammock") then
			-- It rocks slowly by itself, and wider for whoever pushes along. Most of the weight is held, or it would jerk.
			local across = seat.CFrame.RightVector
			local v, lean = seat.AssemblyLinearVelocity:Dot(across), across.Y * 6
			local much = v * v + lean * lean -- how wide it rocks: about seven degrees to each side is pleasant
			local push = humanoid.MoveDirection:Dot(across) * 9 + (if much < 0.15 then math.sin(os.clock() * 2.4) * 2.3 else v * math.clamp(0.6 - much, -0.5, 0.6))
			seat:ApplyImpulse((across * push + Vector3.yAxis * workspace.Gravity * 0.84) * seat.AssemblyMass * delta)
		elseif CollectionService:HasTag(seat, "Swing") and humanoid.MoveDirection.Magnitude > 0.1 then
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
