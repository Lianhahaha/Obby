--!strict
-- Moves the sleigh on this screen, every frame, from the clock the server shares.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Flight = require(ReplicatedStorage:WaitForChild("Shared").Flight)

local Sleigh = { Fog = 0, Speed = 0 } -- Fog: how white the cloud is between two places

type Piece = { part: BasePart, car: number, offset: CFrame, hip: Vector3?, stride: number }

function Sleigh.run()
	local sleigh = workspace:WaitForChild("Sleigh")
	local pieces: { Piece } = {}
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	local sprays: { ParticleEmitter } = {}
	for index = 1, #Flight.Cars do
		local car = sleigh:WaitForChild("Car" .. index) :: Model
		local core = car:WaitForChild("Core") :: BasePart
		for _, item in car:GetDescendants() do
			if item:IsA("BasePart") then
				table.insert(pieces, {
					part = item, car = index, offset = core.CFrame:ToObjectSpace(item.CFrame),
					hip = item:GetAttribute("Hip") :: Vector3?, stride = (item:GetAttribute("Stride") or 0) :: number,
				})
				table.insert(parts, item)
			elseif item:IsA("ParticleEmitter") then
				table.insert(sprays, item)
			end
		end
	end

	local planned = 0
	local leave: Flight.Path, arrive: Flight.Path
	local gallop = 0
	local cars: { CFrame } = {}
	local settled = false

	RunService:BindToRenderStep("Sleigh", Enum.RenderPriority.Camera.Value - 10, function(delta)
		local phase = sleigh:GetAttribute("Phase")
		local flying = phase == "flying"
		Sleigh.Fog = 0
		if flying then
			local start = sleigh:GetAttribute("Start") :: number
			local first, second = sleigh:GetAttribute("FirstLeg") :: number, sleigh:GetAttribute("SecondLeg") :: number
			if start ~= planned then
				planned = start
				leave = Flight.leave(sleigh:GetAttribute("From") :: CFrame, sleigh:GetAttribute("FromHome") == true)
				arrive = Flight.arrive(sleigh:GetAttribute("To") :: CFrame)
			end
			local passed = workspace:GetServerTimeNow() - start
			local path, travelled
			if passed < first then
				local t = math.clamp(passed / first, 0, 1)
				path, travelled = leave, leave.length * t ^ 1.8
				Sleigh.Speed = 1.8 * leave.length / first * t ^ 0.8
			else
				local t = math.clamp((passed - first) / second, 0, 1)
				path, travelled = arrive, arrive.length * (1 - (1 - t) ^ 2)
				Sleigh.Speed = 2 * arrive.length / second * (1 - t)
			end
			Sleigh.Fog = math.clamp(1.5 - math.abs(passed - first) / 0.8, 0, 1)
			for index = 1, #Flight.Cars do
				cars[index] = Flight.pose(path, travelled, index)
			end
		else
			Sleigh.Speed = 0
			local dock = sleigh:GetAttribute("Dock") :: CFrame?
			if not dock then
				return
			end
			for index = 1, #Flight.Cars do
				cars[index] = Flight.parked(dock, index)
			end
		end
		for _, spray in sprays do
			spray.Enabled = flying
		end

		-- Standing still, only the reindeer move, and only a little.
		local moving = math.clamp(Sleigh.Speed / 30, 0, 1)
		gallop += delta * (1.1 + moving * 9)
		local amount = 0.035 + moving * 0.62
		if flying then
			settled = false
		end
		for i, piece in pieces do
			local base = cars[piece.car]
			if piece.car < 4 then
				-- A leap lifts the chest first, then the haunches.
				base *= CFrame.new(0, math.abs(math.sin(gallop + piece.car)) * moving * 0.5, 0) * CFrame.Angles(math.sin(gallop + piece.car + 0.9) * moving * 0.07, 0, 0)
			end
			if piece.hip then
				local swing = math.sin(gallop + piece.stride + piece.car) * amount
				frames[i] = base * CFrame.new(piece.hip) * CFrame.Angles(swing, 0, 0) * CFrame.new(-piece.hip) * piece.offset
			else
				frames[i] = base * piece.offset
			end
		end
		workspace:BulkMoveTo(parts, frames, if settled then Enum.BulkMoveMode.FireCFrameChanged else Enum.BulkMoveMode.FireAllEvents)
		settled = not flying
	end)

	-- Nobody falls out of a flying sleigh.
	-- The prompts show only while there is something to hop into.
	local player = Players.LocalPlayer
	local prompts: { ProximityPrompt } = {}
	for _, item in sleigh:GetDescendants() do
		if item:IsA("ProximityPrompt") then
			table.insert(prompts, item)
		end
	end
	RunService.Heartbeat:Connect(function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local held = player:GetAttribute("Riding") == true and humanoid.Sit
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not held)
			local open = sleigh:GetAttribute("Phase") == "waiting" and not humanoid.Sit
			for _, prompt in prompts do
				prompt.Enabled = open
			end
		end
	end)
end

return Sleigh
